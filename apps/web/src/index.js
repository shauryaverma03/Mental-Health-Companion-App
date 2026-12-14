import React from "react";
import { createRoot } from "react-dom/client";
import App, { pages } from "./App";
import "./index.css";
const slug = window.location.pathname.split("/")[1];
const page = Object.hasOwn(pages, slug) ? slug : "home";
document.title = pages[page];
createRoot(document.getElementById("root")).render(<App page={page} />);
