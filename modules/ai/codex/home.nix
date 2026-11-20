{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nur.repos.natsukium.playwright-cli
  ];
  programs.codex = {
    enable = true;
    skills = {
      grilling = pkgs.agent-skills.github.mattpocock.skills.grilling;
      playwright-cli = pkgs.agent-skills.github.microsoft.playwright-cli.playwright-cli;
      ponytail = pkgs.agent-skills.github.dietrichgebert.ponytail.ponytail;
    };
  };
}
