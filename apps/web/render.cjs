const fs = require("node:fs");
const React = require("react");
const { renderToStaticMarkup } = require("react-dom/server");
const code = require("esbuild").buildSync({
  entryPoints: ["src/App.js"],
  loader: { ".js": "jsx" },
  bundle: true,
  packages: "external",
  platform: "node",
  write: false,
}).outputFiles[0].text;
const moduleData = {};
new Function("module", "require", code)(moduleData, require);
const { default: App, pages } = moduleData.exports;
const output = "build";
fs.mkdirSync(output, { recursive: true });
for (const file of ["otterChat.png", "nunito.woff2", "font-license.txt", "Pepoo.mp4", "appSs1.jpeg", "appSs2.jpeg", "appsS3.jpeg", "appsS4.jpeg", "appsS5.jpeg", "appsS6.jpeg"])
  fs.copyFileSync("public/" + file, output + "/" + file);
fs.copyFileSync("src/index.css", output + "/site.css");
for (const [page, title] of Object.entries(pages)) {
  const dir = page === "home" ? output : output + "/" + page;
  fs.mkdirSync(dir, { recursive: true });
  const body = renderToStaticMarkup(React.createElement(App, { page }));
  fs.writeFileSync(
    dir + "/index.html",
    `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="theme-color" content="#9ed8f6"><title>${title.replace("&", "&amp;")}${page === "home" ? "" : " | Saathi"}</title><link rel="icon" href="/otterChat.png"><link rel="stylesheet" href="/site.css"></head><body>${body}</body></html>`,
  );
}
