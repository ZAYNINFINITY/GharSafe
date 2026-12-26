type Props = { eyebrow: string; title: string; intro: string; note?: string };

export function PageHeader({ eyebrow, title, intro, note }: Props) {
  return (
    <div className="page-header reveal">
      <div className="page-header-inner">
        <div>
          <p className="eyebrow">{eyebrow}</p>
          <h1>{title}</h1>
          <p>{intro}</p>
        </div>
        <div className="page-header-note" aria-label="Context note">
          <strong>GharSafe / MTH-307L</strong>
          <span>{note ?? 'MATLAB computes. This interface presents.'}</span>
        </div>
      </div>
    </div>
  );
}
