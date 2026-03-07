import readline from "node:readline/promises";
import { stdin as input, stdout as output } from "node:process";

export class Terminal {
  private rl = readline.createInterface({ input, output });

  print(line: string): void {
    output.write(`${line}\n`);
  }

  async ask(prompt: string): Promise<string> {
    return (await this.rl.question(`${prompt}\n> `)).trim();
  }

  async confirm(prompt: string, defaultYes = false): Promise<boolean> {
    const suffix = defaultYes ? "[Y/n]" : "[y/N]";
    const answer = (await this.ask(`${prompt} ${suffix}`)).toLowerCase();
    if (!answer) return defaultYes;
    return answer === "y" || answer === "yes";
  }

  close(): void {
    this.rl.close();
  }
}
