# Override kdePackages.libquotient to 0.10 (Rust/vodozemac crypto) so NeoChat
# builds without the deprecated/insecure libolm dependency.
_final: prev: {
  kdePackages = prev.kdePackages.overrideScope (kfinal: _kprev: {
    libquotient = kfinal.callPackage ./. { };
  });
}
