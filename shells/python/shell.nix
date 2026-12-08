{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = with pkgs; [
    # Latest stable Python
    python3
    
    # Python tools
    uv
    poetry
    pipx
  ];

  shellHook = ''
    echo "Python development environment"
    echo "Python version: $(python3 --version)"
    echo "Included tools: uv, poetry, pip, pipx"
  '';
}
