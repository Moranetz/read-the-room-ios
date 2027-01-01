#!/bin/zsh
# Compiles the game without its screens for this Mac and plays every conversation.
set -e
cd ${0:A:h:h}
out=$(mktemp -d)
swiftc -o $out/check Tests/main.swift ReadTheRoom/Models/{Character,GameState,Scenario}.swift \
  ReadTheRoom/Engine/*.swift ReadTheRoom/Components/{Noodle,SoupBowl,Kitchen,ColorExtension}.swift
$out/check
