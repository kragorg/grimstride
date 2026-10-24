{ lib, uiop, ... }:
[
  {
    name = "index";
    source = ./index.md;
    title = "Kragor Grimstride";
    css = "index.css";
    homelink = false;
  }
]
++ lib.optional (builtins.pathExists ../cal/calendar.md) {
  name = "calendar";
  source = ../cal/calendar.md;
  title = "Dungeons & Gardens: Game Calendar";
  css = "calendar.css";
  filter = uiop.calendarHtmlFilter;
  homelink = "index.html";
}
