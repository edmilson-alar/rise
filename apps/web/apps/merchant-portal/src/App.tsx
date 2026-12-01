import { usePing } from "@rise/api";
import { AppShell, Button, Card } from "@rise/ui";

/** Sprint 1 starter page: brand frame and the staging API status. */
export function App() {
  const ping = usePing();
  return (
    <AppShell title="Rise Merchant Portal">
      <Card>
        <h2 className="mb-2 text-xl font-semibold">Bem-vindo</h2>
        <p className="mb-4 text-muted">Portal do comerciante: lojas, catálogo, relatórios e pagamentos.</p>
        {ping.isPending && <p>A ligar ao servidor…</p>}
        {ping.isError && (
          <div className="flex items-center gap-3">
            <p className="text-danger">Sem ligação ao servidor</p>
            <Button variant="secondary" onClick={() => ping.refetch()}>
              Tentar de novo
            </Button>
          </div>
        )}
        {ping.data && (
          <p className="text-success">
            Servidor: {ping.data.data.status} ({ping.data.data.service} {ping.data.data.version})
          </p>
        )}
      </Card>
    </AppShell>
  );
}
