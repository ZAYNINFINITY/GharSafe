/// <reference types="vite/client" />
import { useEffect, useRef, useState } from 'react';

const seen = new Set<string>();
const titles = { water: 'Amina’s morning', medication: 'Bilal’s dose diary', co: 'A winter evening with Hira', oil: 'Sana’s kitchen' };
type Id = keyof typeof titles;

export function ScenarioFilm({ id }: { id: Id }) {
  const [open, setOpen] = useState(() => !seen.has(id));
  const [muted, setMuted] = useState(true);
  const video = useRef<HTMLVideoElement>(null);
  const heard = useRef(false);
  useEffect(() => { seen.add(id); }, [id]);

  function close() {
    video.current?.pause();
    setOpen(false);
  }
  function narrate() {
    const player = video.current;
    if (!player) return;
    player.muted = !player.muted;
    setMuted(player.muted);
    if (!player.muted) {
      if (!heard.current) { player.currentTime = 0; heard.current = true; }
      void player.play().catch(() => {});
    }
  }

  return open ? (
    <figure className="scenario-film reveal">
      <div className="scenario-film-heading">
        <div><h3>{titles[id]}</h3><p>36-second household story</p></div>
        <div className="story-controls">
          <button type="button" className="btn-secondary" onClick={narrate}>{muted ? 'Enable narration' : 'Mute narration'}</button>
          <button type="button" className="btn-primary" onClick={close}>View results →</button>
        </div>
      </div>
      <video ref={video} src={`${import.meta.env.BASE_URL}stories/${id}.mp4`}
        poster={`${import.meta.env.BASE_URL}stories/${id}-poster.jpg`}
        controls muted={muted} playsInline autoPlay={!window.matchMedia('(prefers-reduced-motion: reduce)').matches}
        onVolumeChange={() => setMuted(video.current?.muted ?? true)} onEnded={close}
        aria-label={titles[id]}>
        <track kind="captions" src={`${import.meta.env.BASE_URL}stories/${id}.vtt`} srcLang="en" label="English" default />
      </video>
      <figcaption>Illustrative story · separate from the actual MATLAB simulation below.</figcaption>
    </figure>
  ) : (
    <div className="story-replay"><button type="button" className="btn-secondary" onClick={() => setOpen(true)}>▶ Replay scenario introduction</button></div>
  );
}
