{
  config,
  ...
}:
let
  gen_provider_models =
    provider: env:
    map (model: {
      model_name = "${provider}/${model}";
      litellm_params = {
        model = "${provider}/${model}";
        api_key = "os.environ/${env}";
      };
    });
in
{
  sops.secrets = {
    nvidia_api_key = { };
    qwen_api_base = { };
    qwen_api_key = { };
  };
  sops.templates."litellm.env" = {
    content = ''
      NVIDIA_NIM_API_KEY=${config.sops.placeholder.nvidia_api_key}
      QWEN_AI_PLATFORM_API_BASE=${config.sops.placeholder.qwen_api_base}
      QWEN_AI_PLATFORM_API_KEY=${config.sops.placeholder.qwen_api_key}
      HTTPS_PROXY=${config.networking.proxy.default}
    '';
  };
  services.litellm = {
    enable = true;
    port = 4000;
    environmentFile = config.sops.templates."litellm.env".path;
    settings = {
      model_list = [
        {
          model_name = "llama-cpp/Qwen/Qwen4-35B-A3B";
          litellm_params = {
            model = "openai/Qwen/Qwen4-35B-A3B";
            api_base =
              let
                cfg = config.services.llama-cpp.settings;
              in
              "http://${cfg.host}:${toString cfg.port}/v1";
          };
          model_info = {
            max_input_tokens = 131072;
            max_output_tokens = 131072;
          };
        }
        {
          model_name = "qwen_ai_platform/kimi-k3.1-pro";
          litellm_params = {
            model = "openai/kimi-k3.1-pro";
            api_base = "os.environ/QWEN_AI_PLATFORM_API_BASE";
            api_key = "os.environ/QWEN_AI_PLATFORM_API_KEY";
          };
          model_info = {
            mode = "responses";
            supported_endpoints = [ "/v1/responses" ];
            supports_reasoning = true;
            supports_max_reasoning_effort = true;
            reasoning_effort_levels = [
              "low"
              "high"
              "max"
            ];
            default_reasoning_effort = "max";
            max_input_tokens = 1048576;
          };
        }
      ]
      ++ (gen_provider_models "nvidia_nim" "NVIDIA_NIM_API_KEY" [
        "nvidia/nemotron-3.5-super-vl-120b-a12b"
        "z-ai/glm-5.3-flash"
      ]);
      litellm_settings = {
        drop_params = true;
      };
      general_settings = {
        dangerously_permit_weak_or_unset_master_key = true;
      };
    };
  };
}
