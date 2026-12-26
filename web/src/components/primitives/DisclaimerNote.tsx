/** Renders the exported meta.disclaimer verbatim (contract 11.8). Display only. */
export function DisclaimerNote({ text }: { text: string }) {
  return (
    <aside className="disclaimer-note" aria-label="Disclaimer">
      <strong>Disclaimer:</strong> {text}
    </aside>
  );
}
