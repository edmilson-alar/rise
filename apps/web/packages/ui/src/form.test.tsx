import { fireEvent, render, screen } from "@testing-library/react";
import { useState } from "react";
import { describe, expect, it, vi } from "vitest";

import { CodeInput, Field, groupMozPhone, Input, PhoneInput } from "./form";

describe("form controls", () => {
  it("BR_1 groups a phone as 84 123 4567 and drops a pasted +258", () => {
    expect(groupMozPhone("841234567")).toBe("84 123 4567");
    expect(groupMozPhone("+258 84 123 45 67")).toBe("84 123 4567");
    function Harness() {
      const [v, setV] = useState("");
      return <PhoneInput aria-label="Telefone" value={v} onValueChange={setV} />;
    }
    render(<Harness />);
    fireEvent.change(screen.getByLabelText("Telefone"), { target: { value: "84123" } });
    expect((screen.getByLabelText("Telefone") as HTMLInputElement).value).toBe("84 123");
  });

  it("code boxes take a pasted message and complete", () => {
    const done = vi.fn();
    function Harness() {
      const [v, setV] = useState("");
      return <CodeInput length={4} value={v} onChange={setV} onComplete={done} label="Código" />;
    }
    render(<Harness />);
    fireEvent.change(screen.getByLabelText("Código"), { target: { value: "O seu código é 4821" } });
    expect(done).toHaveBeenCalledWith("4821");
  });

  it("a field links its label, hint and error to the control", () => {
    render(
      <Field label="Email" error="Este email não é válido.">
        <Input />
      </Field>,
    );
    const input = screen.getByLabelText("Email");
    expect(input.getAttribute("aria-invalid")).toBe("true");
    expect(document.getElementById(input.getAttribute("aria-describedby")!)!.textContent).toContain("Este email não é válido.");
  });
});
