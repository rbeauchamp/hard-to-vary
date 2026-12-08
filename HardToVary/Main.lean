module

public import HardToVary.CLI

public def main (args : List String) : IO UInt32 :=
  HardToVary.CLI.run args
