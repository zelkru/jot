//! `jot --quit <exe>`: closes every jot running from that exe, so the installer can replace it.
//!
//! It works from the outside, with the same request as the window's close button, because the
//! jot being closed may be an older version. Unsaved changes are still asked about.

use std::collections::HashSet;
use std::path::{Path, PathBuf};
use std::time::{Duration, Instant};
use windows_sys::Win32::Foundation::{CloseHandle, HWND, LPARAM};
use windows_sys::Win32::System::Threading::{
    GetCurrentProcessId, OpenProcess, QueryFullProcessImageNameW, WaitForSingleObject,
    PROCESS_QUERY_LIMITED_INFORMATION, PROCESS_SYNCHRONIZE,
};
use windows_sys::Win32::UI::WindowsAndMessaging::{
    EnumWindows, GetClassNameW, GetWindow, GetWindowLongW, GetWindowThreadProcessId, IsIconic, IsWindowVisible,
    PostMessageW, SetForegroundWindow, ShowWindow, GWL_EXSTYLE, GW_OWNER, SW_RESTORE, WM_CLOSE, WS_EX_TOOLWINDOW,
};

const POLL: Duration = Duration::from_millis(100);
/// How long a jot with nothing to ask gets to close.
const CLOSE_WAIT: Duration = Duration::from_secs(10);
/// How long after a question is answered jot may take to close or to ask the next one.
const ANSWER_WAIT: Duration = Duration::from_secs(3);
/// How long someone gets to answer all the questions of one jot.
const QUESTION_WAIT: Duration = Duration::from_secs(600);

struct Window {
    handle: HWND,
    process: u32,
    is_dialog: bool,
}

/// Returns `true` when no jot runs from `exe` anymore, and `false` if one stayed open.
pub fn close_all(exe: &Path) -> bool {
    let Ok(exe) = exe.canonicalize() else {
        return true;
    };
    // Looks again after each one, in case another was opened meanwhile.
    while let Some(process) = windows().iter().find(|w| runs_from(w.process, &exe)).map(|w| w.process) {
        if !close(process) {
            return false;
        }
    }
    true
}

fn close(process: u32) -> bool {
    // SAFETY: plain Win32 calls. The process handle is checked, and closed once.
    unsafe {
        let handle = OpenProcess(PROCESS_SYNCHRONIZE, 0, process);
        if handle.is_null() {
            return false;
        }
        let closed = ask_and_wait(process, || WaitForSingleObject(handle, POLL.as_millis() as u32) == 0);
        CloseHandle(handle);
        closed
    }
}

fn ask_and_wait(process: u32, has_ended: impl Fn() -> bool) -> bool {
    for window in windows().iter().filter(|w| w.process == process && !w.is_dialog) {
        // SAFETY: a window that is gone by now only makes these calls fail.
        unsafe {
            // A minimized window may not draw, and jot handles the request when it draws.
            if IsIconic(window.handle) != 0 {
                ShowWindow(window.handle, SW_RESTORE);
            }
            PostMessageW(window.handle, WM_CLOSE, 0, 0);
        }
    }

    let start = Instant::now();
    let mut deadline = start + CLOSE_WAIT;
    let mut seen = HashSet::new();
    while !has_ended() {
        let dialogs = windows().into_iter().filter(|w| w.process == process && w.is_dialog);
        for dialog in dialogs {
            // The question must not stay hidden behind the installer.
            if seen.insert(dialog.handle as usize) {
                // SAFETY: as above.
                unsafe { SetForegroundWindow(dialog.handle) };
            }
            deadline = Instant::now() + ANSWER_WAIT;
        }
        if Instant::now() > deadline.min(start + QUESTION_WAIT) {
            return false;
        }
    }
    true
}

/// The visible windows of every other process, without the ones that belong to another window.
fn windows() -> Vec<Window> {
    unsafe extern "system" fn add(handle: HWND, list: LPARAM) -> i32 {
        // SAFETY: `list` is the vector below, which outlives the enumeration.
        unsafe {
            let mut process = 0;
            GetWindowThreadProcessId(handle, &mut process);
            let mut class = [0u16; 16];
            let len = GetClassNameW(handle, class.as_mut_ptr(), class.len() as i32).max(0) as usize;
            let is_dialog = String::from_utf16_lossy(&class[..len]) == "#32770";
            // The window library keeps a tool window for itself. Closing that one would break jot.
            let is_tool = GetWindowLongW(handle, GWL_EXSTYLE) as u32 & WS_EX_TOOLWINDOW != 0;
            let is_main = GetWindow(handle, GW_OWNER).is_null() && !is_tool;
            if IsWindowVisible(handle) != 0 && process != GetCurrentProcessId() && (is_main || is_dialog) {
                (*(list as *mut Vec<Window>)).push(Window { handle, process, is_dialog });
            }
        }
        1
    }
    let mut list: Vec<Window> = Vec::new();
    // SAFETY: the callback only runs during this call.
    unsafe { EnumWindows(Some(add), &raw mut list as LPARAM) };
    list
}

fn runs_from(process: u32, exe: &Path) -> bool {
    process_exe(process).and_then(|path| path.canonicalize().ok()).is_some_and(|path| path == exe)
}

fn process_exe(process: u32) -> Option<PathBuf> {
    // SAFETY: `len` is the size of the buffer, and the handle is checked and closed once.
    unsafe {
        let handle = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, process);
        if handle.is_null() {
            return None;
        }
        let mut path = [0u16; 1024];
        let mut len = path.len() as u32;
        let ok = QueryFullProcessImageNameW(handle, 0, path.as_mut_ptr(), &mut len);
        CloseHandle(handle);
        (ok != 0).then(|| PathBuf::from(String::from_utf16_lossy(&path[..len as usize])))
    }
}
