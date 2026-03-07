import { describe, expect, it } from "bun:test";
import { formatAudioDeviceList, parseAvfoundationAudioDevices } from "../src/io/audioDevices.js";

describe("parseAvfoundationAudioDevices", () => {
  it("parses AVFoundation audio devices from ffmpeg output", () => {
    const output = `
[AVFoundation indev @ 0x123] AVFoundation video devices:
[AVFoundation indev @ 0x123] [0] FaceTime HD Camera
[AVFoundation indev @ 0x123] AVFoundation audio devices:
[AVFoundation indev @ 0x123] [0] MacBook Pro Microphone
[AVFoundation indev @ 0x123] [1] iPhone Microphone
`;

    expect(parseAvfoundationAudioDevices(output)).toEqual([
      { index: "0", name: "MacBook Pro Microphone" },
      { index: "1", name: "iPhone Microphone" },
    ]);
  });

  it("formats device list for diagnostics", () => {
    const text = formatAudioDeviceList([
      { index: "0", name: "MacBook Pro Microphone" },
      { index: "1", name: "AirPods Microphone" },
    ]);
    expect(text).toContain("[0] MacBook Pro Microphone");
    expect(text).toContain("[1] AirPods Microphone");
  });
});
