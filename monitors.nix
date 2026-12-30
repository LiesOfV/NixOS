# monitors.nix - monitor setup for GNOME (two VIE WV24FHD144)
#
# Night light fix: Mutter has trouble with two monitors sharing a serial,
# so each gets a copy of its EDID with a unique one. Also sets the layout.
# Written for these specific monitors and ports.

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

  # ---- Monitors ------------------------------------------------------
  # Both at 120Hz, HDMI on the left and primary.
  # The serials come from the patched EDIDs above.
  # GNOME calls the port HDMI-1; the kernel calls it HDMI-A-1.
  environment.etc."xdg/monitors.xml".text = ''
    <monitors version="2">
      <configuration>
        <layoutmode>logical</layoutmode>
        <logicalmonitor>
          <x>1920</x>
          <y>0</y>
          <scale>1</scale>
          <monitor>
            <monitorspec>
              <connector>DP-2</connector>
              <vendor>VIE</vendor>
              <product>WV24FHD144</product>
              <serial>0x00000001</serial>
            </monitorspec>
            <mode>
              <width>1920</width>
              <height>1080</height>
              <rate>120.000</rate>
            </mode>
          </monitor>
        </logicalmonitor>
        <logicalmonitor>
          <x>0</x>
          <y>0</y>
          <scale>1</scale>
          <primary>yes</primary>
          <monitor>
            <monitorspec>
              <connector>HDMI-1</connector>
              <vendor>VIE</vendor>
              <product>WV24FHD144</product>
              <serial>0x00000002</serial>
            </monitorspec>
            <mode>
              <width>1920</width>
              <height>1080</height>
              <rate>120.000</rate>
            </mode>
          </monitor>
        </logicalmonitor>
      </configuration>
    </monitors>
  '';
}
