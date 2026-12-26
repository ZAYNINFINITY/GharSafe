import { useEffect, useRef, useState } from 'react';
import { useLocation } from 'react-router-dom';
import { stories } from '../../app/stories';
const seen = new Set<string>();
type Id = typeof stories[number]['id'];
export function ScenarioFilm({id,onResults}: {id:Id; onResults:()=>void}) {
  const story = stories.find(item => item.id === id)!;
  const {state} = useLocation();
  const [open,setOpen] = useState<boolean>(() => state?.film ?? !seen.has(id));
  const [muted,setMuted] = useState(!state?.voice);
  const [chapter,setChapter] = useState(0);
  const video = useRef<HTMLVideoElement>(null);
  const replay = useRef<HTMLButtonElement>(null);
  const heard = useRef(Boolean(state?.voice));
  useEffect(()=>{if(open) seen.add(id)},[id,open]);
  useEffect(()=>{
    const player=video.current;
    if(!player || !open) return;
    if(!state?.film && window.matchMedia('(prefers-reduced-motion: reduce)').matches && !heard.current) return;
    player.muted=muted;
    void player.play().catch(()=>{
      if(!player.isConnected) return;
      player.muted=true;setMuted(true);heard.current=false;
      void player.play().catch(()=>{});
    });
  },[open,id]);
  function close(){
    video.current?.pause();setOpen(false);setChapter(0);
    requestAnimationFrame(()=>replay.current?.focus({preventScroll:true}));
  }
  function sound(){
    const p=video.current;if(!p)return;
    p.muted=!p.muted;setMuted(p.muted);
    if(!p.muted){if(!heard.current)p.currentTime=0;heard.current=true;void p.play().catch(()=>{});}
  }
  if(!open)return <div className="replay"><button ref={replay} onClick={()=>{setOpen(true);setMuted(false);heard.current=true;window.scrollTo(0,0)}}><img alt="" src={'/stories/'+id+'-poster.jpg'}/>▶ &nbsp; {story.title} · 36s</button></div>;
  return <figure className="screening">
    <video ref={video} controls playsInline muted={muted} poster={'/stories/'+id+'-poster.jpg'} src={'/stories/'+id+'.mp4'}
      onVolumeChange={e=>setMuted(e.currentTarget.muted)} onEnded={close}
      onTimeUpdate={e=>{const t=e.currentTarget.currentTime;setChapter(t<14?0:t<21?1:t<28?2:3)}} aria-label={story.title}>
      <track kind="captions" src={'/stories/'+id+'.vtt'} srcLang="en" label="English" default/>
    </video>
    <figcaption><span className="overline">Household story · 36s</span><h2>{story.title}</h2>
      <p>{story.question}</p>
      <div className="chapters">{['At home','The question','The model','The results'].map((label,i)=><button key={label} aria-pressed={chapter===i} onClick={()=>{const p=video.current;if(p){p.currentTime=[0,14,21,28][i];void p.play().catch(()=>{});}}}>{label}</button>)}</div>
      <div className="actions"><button onClick={sound} className="watch">{muted?'Enable narration':'Mute narration'}</button><button onClick={()=>{onResults();close()}}>View results →</button></div>
    </figcaption>
  </figure>
}
