export const repo = "https://github.com/zelkru/jot";
export const download = `${repo}/releases/latest/download/jot-setup.exe`;
export const portable = `${repo}/releases/latest/download/jot.exe`;

/** The address visitors see: "/index.html" is "/", and "/focus.html" is "/focus". */
export const publicPath = (path: string) => path.replace(/(\/index)?(\.html)?\/?$/, "") || "/";
