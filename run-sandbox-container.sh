#!/bin/bash

docker run --rm -it \
  -v "$(pwd):/workspace" \
  -v "$HOME/.config/opencode:/root/.config/opencode" \
  -v "$(pwd)/.opencode:/workspace/.opencode" \
  sandbox:latest
