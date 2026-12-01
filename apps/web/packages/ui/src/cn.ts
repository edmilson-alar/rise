import { clsx, type ClassValue } from "clsx";
import { extendTailwindMerge } from "tailwind-merge";

// Teach tailwind-merge the Rise font-size names so `text-label` and `text-ink` do not clash.
const merge = extendTailwindMerge({
  extend: { classGroups: { "font-size": [{ text: ["caption", "label", "body", "headline", "title", "display"] }] } },
});

export function cn(...inputs: ClassValue[]): string {
  return merge(clsx(inputs));
}
