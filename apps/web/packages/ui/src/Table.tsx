import type { ComponentProps } from "react";

import { cn } from "./cn";

/** Dense table: header on sunken, 1 px row lines, no card around it (visual-language §5). */
export function Table({ className, ...props }: ComponentProps<"table">) {
  return (
    <div className="overflow-x-auto border-y border-line">
      <table className={cn("w-full border-collapse text-label", className)} {...props} />
    </div>
  );
}

export function THead(props: ComponentProps<"thead">) {
  return <thead className="bg-sunken" {...props} />;
}

export function TBody(props: ComponentProps<"tbody">) {
  return <tbody {...props} />;
}

export function TR({ className, ...props }: ComponentProps<"tr">) {
  return <tr className={cn("border-b border-line-soft last:border-b-0", className)} {...props} />;
}

export function TH({ className, ...props }: ComponentProps<"th">) {
  return (
    <th
      scope="col"
      className={cn("h-9 px-3 text-left text-caption font-semibold whitespace-nowrap text-muted", className)}
      {...props}
    />
  );
}

export function TD({ className, ...props }: ComponentProps<"td">) {
  return <td className={cn("h-11 px-3 align-middle text-ink", className)} {...props} />;
}
