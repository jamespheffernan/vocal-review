import { runCommand } from "../util/command.js";

export interface AudioInputDevice {
  index: string;
  name: string;
}

function parseAudioDeviceLine(line: string): AudioInputDevice | null {
  const match = line.match(/\[(\d+)\]\s+(.+)$/);
  if (!match) return null;

  return {
    index: match[1],
    name: match[2].trim(),
  };
}

export function parseAvfoundationAudioDevices(rawOutput: string): AudioInputDevice[] {
  const devices: AudioInputDevice[] = [];
  let inAudioSection = false;

  for (const line of rawOutput.split(/\r?\n/)) {
    if (line.includes("AVFoundation audio devices")) {
      inAudioSection = true;
      continue;
    }

    if (line.includes("AVFoundation video devices")) {
      inAudioSection = false;
      continue;
    }

    if (!inAudioSection) continue;

    const device = parseAudioDeviceLine(line);
    if (!device) continue;
    if (devices.some((existing) => existing.index === device.index)) continue;
    devices.push(device);
  }

  return devices;
}

export function formatAudioDeviceList(devices: AudioInputDevice[]): string {
  if (!devices.length) return "none detected";
  return devices.map((device) => `[${device.index}] ${device.name}`).join(", ");
}

export async function listAvfoundationAudioDevices(timeoutMs = 8_000): Promise<AudioInputDevice[]> {
  const result = await runCommand(
    "ffmpeg",
    ["-f", "avfoundation", "-list_devices", "true", "-i", ""],
    { timeoutMs },
  );

  return parseAvfoundationAudioDevices(`${result.stdout}\n${result.stderr}`);
}
