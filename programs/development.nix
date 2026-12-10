{ pkgs, ... }:

{
  # Compilers and runtimes used for development.
  home.packages = with pkgs; [

    # Assembler
    nasm

    # C/C++ 
    binutils
    file
    gcc
    gdb
    gnumake

    # Golang
    go
  ];
}
