# Night light fix for two identical monitors (VIE WV24FHD144).
# Each gets a copy of its EDID with a unique serial number.
# This was written with specific monitors and ports in mind.

{ pkgs, ... }:

let
  patchedEdids = pkgs.runCommand "patched-monitor-edids" { } ''
    mkdir -p $out/lib/firmware/edid
    echo "AP///////wBZJYAMAQAAABQjAQSiNB94CtelollKliQUUFQtzwDRwLMAAQGBgIFAgcABAQEBAjqAGHE4LUBYLEUADyghAAAeN0WAtHA4LUAwIDUAWMEQAAAeAAAA/QAwkB+0JAAKICAgICAgAAAA/ABXVjI0RkhEMTQ0CiAgAc8CAyyxR5ABAgMEEx/iANXjBcMBZwMMABAAGEhn2F3EAUgAAGgaAAABATCQ5rBtgKBwOC1AMCA1AA8oIQAAHqCDgKBwOC1AGCA1AA8oIQAAHmhbgKBwOC1AMCA1AA8oIQAAHgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAdA==" | base64 -d > $out/lib/firmware/edid/wv24fhd144-dp2.bin
    echo "AP///////wBZJYAMAgAAABQjAQSiNB94CtelollKliQUUFQtzwDRwLMAAQGBgIFAgcABAQEBAjqAGHE4LUBYLEUADyghAAAeN0WAtHA4LUAwIDUAWMEQAAAeAAAA/QAwkB+0JAAKICAgICAgAAAA/ABXVjI0RkhEMTQ0CiAgAc4CAyyxR5ABAgMEEx/iANXjBcMBZwMMABAAGEhn2F3EAUgAAGgaAAABATCQ5rBtgKBwOC1AMCA1AA8oIQAAHqCDgKBwOC1AGCA1AA8oIQAAHmhbgKBwOC1AMCA1AA8oIQAAHgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAdA==" | base64 -d > $out/lib/firmware/edid/wv24fhd144-hdmi-a-1.bin
  '';
in
{
  hardware.display.edid.packages = [ patchedEdids ];
  hardware.display.outputs."DP-2".edid = "wv24fhd144-dp2.bin";
  hardware.display.outputs."HDMI-A-1".edid = "wv24fhd144-hdmi-a-1.bin";
}
