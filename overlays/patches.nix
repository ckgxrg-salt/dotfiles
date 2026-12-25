_: prev: {
  pywalfox-native = prev.pywalfox-native.overrideAttrs (_: {
    dontCheckPythonMetadata = true;
  });

  fira-math = prev.fira-math.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace scripts/build.py \
        --replace-fail 'designspace.axes[axis_index].map = None' \
                       'designspace.axes[axis_index].map = []'
    '';
  });
}
