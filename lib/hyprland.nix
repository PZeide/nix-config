{lib, app2unit}: let
  appLaunchPrefix = "${app2unit}/bin/app2unit -s a --";
  wrapAppUnit = command: "${appLaunchPrefix} ${command}";

  exec = command: ''hl.dsp.exec_cmd(${builtins.toJSON command})'';
  bind = key: dispatcher: {
    _args = [key (lib.generators.mkLuaInline dispatcher)];
  };
in {
  inherit appLaunchPrefix wrapAppUnit exec bind;

  bindApp = key: command: bind key (exec (wrapAppUnit command));
  bindWith = opts: key: dispatcher: {
    _args = (bind key dispatcher)._args ++ [opts];
  };

  mkBezierCurve = name: first: second: {
    _args = [
      name
      {
        type = "bezier";
        points = [first second];
      }
    ];
  };

  mkAnimation = leaf: speed: bezier: style:
    {
      inherit leaf speed bezier;
      enabled = true;
    }
    // lib.optionalAttrs (style != null) {inherit style;};
}
