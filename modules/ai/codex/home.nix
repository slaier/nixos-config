{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nur.repos.natsukium.playwright-cli
    rtk
  ];
  programs.codex = {
    enable = true;
    hooks = {
      PreToolUse = [
        {
          matcher = "Bash";
          hooks = [
            {
              type = "command";
              command = "rtk hook codex";
            }
          ];
        }
      ];
    };
    skills = {
      grilling = pkgs.agent-skills.github.mattpocock.skills.grilling;
      playwright-cli = pkgs.agent-skills.github.microsoft.playwright-cli.playwright-cli;
      ponytail = pkgs.agent-skills.github.dietrichgebert.ponytail.ponytail;
    };
  };
}
