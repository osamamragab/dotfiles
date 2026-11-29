{
  den.aspects.tools = {
    homeManager = {
      programs.ripgrep = {
        enable = true;
        arguments = [
          "--vimgrep"
          "--smart-case"
          "--hidden"
          "--follow"
          "--column"
          "--line-number"
          "--no-heading"
          "--max-columns=4096"
          "--glob=!**/.git/*"
        ];
      };
    };
  };
}
