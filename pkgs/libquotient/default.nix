{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  cargo,
  rustc,
  rustPlatform,
  corrosion,
  openssl,
  sqlite,
  extra-cmake-modules,
  qtbase,
  qtdeclarative,
  qtkeychain,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libquotient";
  version = "0.10.0-unstable-2026-12-29";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "quotient-im";
    repo = "libQuotient";
    rev = "4e7702eb059e754402f0f3ac8cce3a5855a790d1";
    hash = "sha256-6WCZVeVeWc0GEg+857OobLi3FU12NmUIBR9mdfNN0hc=";
  };

  cargoDeps = rustPlatform.importCargoLock {
    lockFile = ./Cargo.lock;
  };

  cargoRoot = "Quotient/crypto-sdk";

  # Corrosion invokes `cargo install cxxbridge-cmd` during the build.
  # Pointing CARGO_HOME at the directory where cargoSetupHook writes
  # `.cargo/config.toml` lets Cargo resolve cxxbridge-cmd from vendored crates.
  postUnpack = ''
    export CARGO_HOME=$PWD/.cargo
  '';

  postPatch = ''
    cp ${./Cargo.lock} Quotient/crypto-sdk/Cargo.lock

    # https://github.com/quotient-im/libQuotient/issues/551
    substituteInPlace Quotient.pc.in \
      --replace-fail '$'{prefix}/@CMAKE_INSTALL_LIBDIR@ @CMAKE_INSTALL_FULL_LIBDIR@ \
      --replace-fail '$'{prefix}/@CMAKE_INSTALL_INCLUDEDIR@ @CMAKE_INSTALL_FULL_INCLUDEDIR@
  '';

  nativeBuildInputs = [
    cmake
    ninja
    cargo
    rustc
    rustPlatform.cargoSetupHook
    corrosion
    extra-cmake-modules
  ];

  # QuotientQt6Config.cmake invokes find_package(PkgConfig REQUIRED) for sqlite3
  propagatedNativeBuildInputs = [
    pkg-config
  ];

  propagatedBuildInputs = [
    qtbase
    qtdeclarative
    qtkeychain
    openssl
    sqlite
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" true)
    (lib.cmakeBool "BUILD_TESTING" false)
  ];

  dontWrapQtApps = true;

  postInstall = ''
    # causes cyclic dependency between out and dev and is not used
    rm -f $out/share/ndk-modules/Android.mk

    # Corrosion prefixes CMAKE_INSTALL_LIBDIR with PACKAGE_PREFIX_DIR even when
    # CMAKE_INSTALL_LIBDIR is already an absolute Nix store path.
    substituteInPlace $out/lib/cmake/QuotientQt6/QuotientQt6TargetsCorrosion.cmake \
      --replace-fail ${lib.escapeShellArg "\${PACKAGE_PREFIX_DIR}/"} ""
  '';

  meta = {
    description = "Qt6 library to write cross-platform clients for Matrix (0.10 Rust/vodozemac crypto, no libolm)";
    homepage = "https://quotient-im.github.io/libQuotient/";
    license = lib.licenses.lgpl21Only;
    platforms = lib.platforms.linux;
  };
})
