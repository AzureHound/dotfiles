let
  colors = {
    base = "#24273a";
    surface = "#1e2030";
    surfaceRaised = "#181926";
    overlay = "#363a4f";
    border = "#494d64";
    borderStrong = "#5b6078";
    text = "#cad3f5";
    textMuted = "#b8c0e0";
    textSubtle = "#a5adcb";
    textOnAccent = "#181926";

    rosewater = "#f4dbd6";
    flamingo = "#f0c6c6";
    pink = "#f5bde6";
    mauve = "#c6a0f6";
    red = "#ed8796";
    maroon = "#ee99a0";
    peach = "#f5a97f";
    yellow = "#eed49f";
    green = "#a6da95";
    teal = "#8bd5ca";
    sky = "#91d7e3";
    sapphire = "#7dc4e4";
    blue = "#8aadf4";
    lavender = "#b7bdf8";

    accent = "#f5bde6";
  };

  rgb = {
    base = "36 39 58";
    surface = "30 32 48";
    surfaceRaised = "24 25 38";
    overlay = "54 58 79";
    border = "73 77 100";
    borderStrong = "91 96 120";
    text = "202 211 245";
    textMuted = "184 192 224";
    textSubtle = "165 173 203";
    textOnAccent = "24 25 38";

    rosewater = "244 219 214";
    flamingo = "240 198 198";
    pink = "245 189 230";
    mauve = "198 160 246";
    red = "237 135 150";
    maroon = "238 153 160";
    peach = "245 169 127";
    yellow = "238 212 159";
    green = "166 218 149";
    teal = "139 213 202";
    sky = "145 215 227";
    sapphire = "125 196 228";
    blue = "138 173 244";
    lavender = "183 189 248";

    accent = "245 189 230";
  };

  hsl = {
    base = "232 23% 18%";
    surface = "233 23% 15%";
    surfaceRaised = "235 23% 12%";
    overlay = "230 19% 26%";
    border = "231 16% 34%";
    borderStrong = "230 14% 41%";
    text = "227 68% 88%";
    textMuted = "228 39% 80%";
    textSubtle = "227 27% 72%";
    textOnAccent = "235 23% 12%";

    rosewater = "10 58% 90%";
    flamingo = "0 58% 86%";
    pink = "316 74% 85%";
    mauve = "267 83% 80%";
    red = "351 74% 73%";
    maroon = "355 71% 77%";
    peach = "21 86% 73%";
    yellow = "40 70% 78%";
    green = "105 48% 72%";
    teal = "171 47% 69%";
    sky = "189 59% 73%";
    sapphire = "199 66% 69%";
    blue = "220 83% 75%";
    lavender = "234 82% 85%";

    accent = "316 74% 85%";
  };
in

colors
// {
  inherit colors rgb hsl;
}
