{ config, pkgs, ... }:
{
  home.packages = with pkgs; [
    bubblewrap
    herdr
    nur.repos.natsukium.playwright-cli
    rtk
  ];
  sops.secrets.exa_api_key = { };
  sops.secrets.github_mcp_pat = { };
  sops.secrets.spark_api_key = { };
  sops.templates."codex.env" = {
    content = ''
      EXA_API_KEY=${config.sops.placeholder.exa_api_key}
      GITHUB_PAT_TOKEN=${config.sops.placeholder.github_mcp_pat}
      SPARK_API_KEY=${config.sops.placeholder.spark_api_key}
    '';
    path = "${config.xdg.configHome}/codex/.env";
  };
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
      SessionStart = [
        {
          hooks = [
            {
              type = "command";
              command = "bash ${pkgs.herdr}/share/herdr/integrations/codex/herdr-agent-state.sh session";
            }
          ];
        }
      ];
    };
    skills = {
      grilling = pkgs.agent-skills.github.mattpocock.skills.grilling;
      playwright-cli = pkgs.agent-skills.github.microsoft.playwright-cli.playwright-cli;
      ponytail = pkgs.agent-skills.github.dietrichgebert.ponytail.ponytail;
      ponytail-review = pkgs.agent-skills.github.dietrichgebert.ponytail.ponytail-review;
    };
    settings = {
      model = "spark-x2.6";
      model_provider = "spark";
      forced_login_method = "api";
      model_reasoning_effort = "low";
      plan_mode_reasoning_effort = "low";
      model_providers.spark = {
        name = "Spark X2.5";
        base_url = "https://maas-api.cn-huabei-1.xf-yun.com/v1";
        model_catalog_url = "https://maas-api.cn-huabei-1.xf-yun.com/v1/models";
        wire_api = "responses";
        env_key = "SPARK_API_KEY";
        env_key_instructions = "Set APIKEY to the iFlytek platform API key";
      };
      mcp_servers = {
        exa = {
          url = "https://mcp.exa.ai/mcp";
          bearer_token_env_var = "EXA_API_KEY";
        };
        github = {
          url = "https://api.githubcopilot.com/mcp/";
          bearer_token_env_var = "GITHUB_PAT_TOKEN";
          enabled_tools = [
            "get_commit"
            "get_file_contents"
            "get_latest_release"
            "get_release_by_tag"
            "get_tag"
            "issue_read"
            "list_branches"
            "list_commits"
            "list_issues"
            "list_pull_requests"
            "list_releases"
            "list_tags"
            "pull_request_read"
            "search_code"
            "search_commits"
            "search_issues"
            "search_pull_requests"
            "search_repositories"
            "search_users"
          ];
        };
      };
      default_permissions = "project-edit";
      features = {
        api_key_model_discovery = true;
        network_proxy = true;
      };
      permissions.project-edit = {
        extends = ":workspace";
        filesystem = {
          "${config.xdg.cacheHome}/nix" = "write";
          "${config.xdg.stateHome}/nix" = "write";
        };
        network = {
          enabled = true;
          allow_upstream_proxy = true;
          domains."*" = "allow";
          dangerously_allow_all_unix_sockets = true;
        };
      };
      tui = {
        screen_reader_detection_done = true;
        status_line = [
          "model-with-reasoning"
          "current-dir"
          "thread-name"
          "context-used"
          "used-tokens"
        ];
        status_line_use_colors = true;
      };
      check_for_update_on_startup = false;
    };
    mutableSettings = true;
  };
}
