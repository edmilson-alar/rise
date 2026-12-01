import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";

import { Button } from "./Button";

describe("Button", () => {
  it("renders its label and reacts to clicks", () => {
    const onClick = vi.fn();
    render(<Button onClick={onClick}>Guardar</Button>);
    fireEvent.click(screen.getByRole("button", { name: "Guardar" }));
    expect(onClick).toHaveBeenCalledOnce();
  });

  it("uses the brand colour for primary actions", () => {
    render(<Button>Aceitar</Button>);
    expect(screen.getByRole("button").className).toContain("bg-brand");
  });

  it("shows progress and ignores clicks while loading", () => {
    const onClick = vi.fn();
    render(
      <Button loading loadingText="A enviar…" onClick={onClick}>
        Enviar
      </Button>,
    );
    const button = screen.getByRole("button", { name: "A enviar…" });
    expect(button.getAttribute("aria-busy")).toBe("true");
    fireEvent.click(button);
    expect(onClick).not.toHaveBeenCalled();
  });
});
