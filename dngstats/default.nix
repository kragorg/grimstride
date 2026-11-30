{ lib, uiop }:
let
  css = "dng.css";
  prefix = "dngstats";

  combat = uiop.readPages { inherit css; } ./combat;
  heroes = uiop.readPages { inherit css; } ./heroes;
  world = uiop.readPages { inherit css; } ./world;
  time = uiop.readPages { inherit css; } ./time;

  indexPage = uiop.mkIndexPage {
    inherit prefix;
    template = ./index-template.md;
    sections = [
      {
        heading = "Combat";
        pages = combat;
      }
      {
        heading = "Heroes";
        pages = heroes;
      }
      {
        heading = "World";
        pages = world;
      }
      {
        heading = "Time";
        pages = time;
      }
    ];
    extraAttrs = {
      css = "index.css";
    };
  };

in
[ indexPage ] ++ combat ++ heroes ++ world ++ time
