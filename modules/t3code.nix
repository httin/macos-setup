{ pkgs, ... }:

let
  # T3 Code reads this machine-wide policy at startup. `telemetry = false`
  # stops product usage events and relay tracing from the desktop app, the
  # server, and the `t3` CLI, and the user cannot turn them back on.
  # T3 Code does not start if the policy does not match its schema: check it
  # with `t3 policy check` after a t3code update that changes the policy format.
  # https://github.com/pingdotgg/t3code/blob/main/docs/user/managed-policy.md
  policy = pkgs.writeText "t3code-policy.json" (
    builtins.toJSON {
      schemaVersion = 1;
      organization = "macos-setup";
      limits.telemetry = false;
    }
  );
in
{
  environment.systemPackages = with pkgs.llm-agents; [
    t3code # `t3` CLI and server
    t3code-desktop # T3 Code desktop app
  ];

  # Only an admin may write the policy file, so it must be owned by root.
  system.activationScripts.postActivation.text = ''
    echo "setting up T3 Code managed policy..." >&2
    install -d -m 0755 -o root -g wheel "/Library/Application Support/T3Code"
    install -m 0644 -o root -g wheel ${policy} "/Library/Application Support/T3Code/policy.json"
  '';
}
