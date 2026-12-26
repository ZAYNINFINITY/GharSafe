import type { ThresholdBlock } from '../contract/branded.generated';
import { Link } from 'react-router-dom';
import { useState } from 'react';
import { stories } from '../app/stories';
import { LineChart, Line, ResponsiveContainer, XAxis, YAxis } from 'recharts';
import { DataState } from '../components/primitives/DataState';
import { useResults } from '../data/ResultsContext';
import { fmtNum } from '../components/results/format';

type CaseCard = {
  route: string;
  name: string;
  model: string;
  threshold: ThresholdBlock;
  timeUnit: string;
  stateUnit: string;
};

export function DashboardPage() {
  const { state } = useResults();
  const data = state.status === 'ready' ? state.data : null;
  const s = data?.scenarios;
  const cards: CaseCard[] = s ? [
    { route: '/water', name: 'Tank volume', model: s.water.submodels.volume.model,
      threshold: s.water.submodels.volume.threshold,
      timeUnit: s.water.submodels.volume.units.time, stateUnit: s.water.submodels.volume.units.state },
    { route: '/water?case=chlorine', name: 'Residual chlorine', model: s.water.submodels.chlorine.model,
      threshold: s.water.submodels.chlorine.threshold,
      timeUnit: s.water.submodels.chlorine.units.time, stateUnit: s.water.submodels.chlorine.units.state },
    { route: '/medication', name: 'Normal dose', model: 'dC/dt = -kC',
      threshold: s.medication.runs.normal.threshold,
      timeUnit: s.medication.units.time, stateUnit: s.medication.units.concentration },
    { route: '/medication?case=extra', name: 'Extra dose', model: 'dC/dt = -kC + dose event',
      threshold: s.medication.runs.extraDose.threshold,
      timeUnit: s.medication.units.time, stateUnit: s.medication.units.concentration },
    { route: '/co', name: 'Indoor CO', model: s.co.model,
      threshold: s.co.threshold, timeUnit: s.co.units.time, stateUnit: s.co.units.state },
    { route: '/oil', name: 'Cooking oil', model: s.oil.model,
      threshold: s.oil.threshold, timeUnit: s.oil.units.time, stateUnit: s.oil.units.state },
  ] : [];

  const [index, select] = useState(0);
  const [filter, setFilter] = useState('all');
  const story = stories[index];
  const series = s ? [s.water.submodels.volume.series, s.water.submodels.chlorine.series, s.medication.runs.normal.series, s.medication.runs.extraDose.series, s.co.series, s.oil.series] : [];
  return <div className="overview">
    <section aria-label="Household stories" className="feature">
      <div className="feature-art" key={story.id}><img alt="" src={'/stories/'+story.id+'-poster.jpg'}/></div>
      <div className="feature-content" aria-live="polite">
        <span className="overline">{story.name} &nbsp; / &nbsp; 36 sec</span>
        <h1>{story.title}</h1><p>{story.question}</p>
        <div className="actions">
          <Link className="watch" to={'/'+story.id} state={{film:true,voice:true}}><svg width="15" height="16" viewBox="0 0 16 16" aria-hidden="true"><path d="M2 1v14l13-7Z" fill="currentColor"/></svg>Watch story</Link>
          <Link to={'/'+story.id} state={{film:false}}>View results <span>→</span></Link>
        </div>
      </div>
    </section>
    <div className="story-strip" aria-label="Choose a story">{stories.map((item,i)=>
      <button key={item.id} aria-pressed={index===i} onClick={()=>select(i)}>
      <img alt="" src={'/stories/'+item.id+'-poster.jpg'}/><span><b>{item.name}</b><small>{item.title}</small></span></button>)}</div>
    <DataState state={state}/>
    {data && <section aria-label="MATLAB results">
      <div className="section-line"><div><h2>Simulation results</h2><p>MATLAB export · {new Date(data.meta.generatedAt).toLocaleString('en-GB',{day:'numeric',month:'short',year:'numeric',hour:'2-digit',minute:'2-digit',second:'2-digit'})}</p></div>
      <select aria-label="Filter scenarios" value={filter} onChange={e=>setFilter(e.target.value)}><option value="all">All scenarios</option>{stories.map(item=><option key={item.id} value={item.id}>{item.name}</option>)}</select></div>
      <div className="runs"><div className="run headings"><span>Simulation case</span><span>Exact curve</span><span>Reference level</span><span>First risk</span><span/></div>
      {cards.map(({route,name,threshold:t,timeUnit,stateUnit},i)=>{
        const group=stories.find(item=>route.startsWith('/'+item.id))!;
        if(filter!=='all' && filter!==group.id)return null;
        const samples=series[i].exact.map((value,j)=>({value,time:series[i].t[j]}));
        if(i===3){const event=s?.medication.runs.extraDose.threshold.future.event;
          if(event?.time!=null && event.after!=null){const j=samples.findIndex(row=>row.time===event.time&&row.value===event.before);
          if(j!==-1)samples.splice(j+1,0,{time:event.time,value:event.after});}}
        return <Link key={name} to={route} state={{film:false}} className={'run '+group.id}>
         <span className="case-label"><i><svg width="21" height="21" viewBox="0 0 24 24" stroke="currentColor" strokeWidth="1.75" fill="none" strokeLinecap="round" strokeLinejoin="round"><path d={group.icon}/></svg></i>{name}</span>
         <span className="mini"><ResponsiveContainer width="100%" height={33}><LineChart data={samples} margin={{top:3,right:2,left:2,bottom:3}}><XAxis hide type="number" dataKey="time" domain={['dataMin','dataMax']}/><YAxis hide domain={['auto','auto']}/><Line isAnimationActive={false} dataKey="value" dot={false} stroke="currentColor" strokeWidth={2}/></LineChart></ResponsiveContainer></span>
         <span className="ref">{t.direction} {fmtNum(t.threshold)} {stateUnit}</span>
         <span className="risk">{t.firstRisk.status==='initial'?'At start':t.firstRisk.time==null?t.firstRisk.status.replace(/_/g,' '):fmtNum(t.firstRisk.time)+' '+timeUnit}{t.firstRisk.source==='event'?' · dose event':''}</span>
         <span aria-hidden="true">↗</span></Link>
      })}</div></section>}
  </div>;
}
