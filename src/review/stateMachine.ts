import { OmniProject } from "../types.js";

export class ReviewStateMachine {
  private currentIndex = 0;
  private reviewedIds = new Set<string>();
  private skippedIds = new Set<string>();

  constructor(private readonly projects: OmniProject[]) {
    if (!projects.length) {
      throw new Error("No projects available for review");
    }
  }

  get total(): number {
    return this.projects.length;
  }

  get reviewedCount(): number {
    return this.reviewedIds.size;
  }

  get skippedCount(): number {
    return this.skippedIds.size;
  }

  get index(): number {
    return this.currentIndex;
  }

  current(): OmniProject | null {
    return this.projects[this.currentIndex] ?? null;
  }

  markReviewed(projectId: string): void {
    this.reviewedIds.add(projectId);
  }

  markSkipped(projectId: string): void {
    this.skippedIds.add(projectId);
  }

  next(): OmniProject | null {
    this.currentIndex += 1;
    return this.current();
  }
}
