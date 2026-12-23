{
  config,
  ...
}:
{
  sops.secrets.nvidia_api_key = { };
  sops.templates."litellm.env" = {
    content = ''
      NVIDIA_NIM_API_KEY=${config.sops.placeholder.nvidia_api_key}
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
          model_name = "nvidia-nim/*";
          litellm_params = {
            model = "nvidia_nim/*";
            api_key = "os.environ/NVIDIA_NIM_API_KEY";
          };
        }
      ];
      litellm_settings = {
        drop_params = true;
      };
      general_settings = {
        dangerously_permit_weak_or_unset_master_key = true;
      };
    };
  };
}
