# GharSafe household films

These four fictional, 36-second miniature documentaries use a consistent original
2D illustration style and one English narrator. They set up the household
problem before revealing the numerical model. The visuals, dots, and preview
curves are illustrative: they are not measurements, MATLAB exports, or safety
advice. Real results are presented separately by the dashboard.

| Film | Narrative | Model handoff |
| --- | --- | --- |
| Water | Amina fills her bottle before school; cooking and washing draw from the same reserve; residual chlorine changes unseen. | Volume balance and chlorine decay |
| Medication | Bilal records his prescribed morning dose, watches time pass and considers a hypothetical additional dose. | Elimination and modeled dose jump; not dosing guidance |
| CO | Hira's family gathers on a winter evening; the heater runs; conceptual dots reveal invisible CO. | Generation, removal, integrated exposure |
| Oil | Sana cooks lunch and reuses the same oil at dinner; repeated reheating motivates the question of quality. | Illustrative decay index and accumulated value |

Story scenes: 0–7, 7–14, 14–21 seconds. Model: 21–28 s. Dashboard handoff: 28–36 s.
The WebVTT tracks contain the intended narration, timed to these scenes.
`render.py` reconstructs the silent illustration intermediates in `story-render/`;
set `GHARSAFE_STORY_OUT` to choose a different output directory. Final narrated
MP4s and posters are checked into `public/stories/`. Private source voice files
and generation state are not part of the repository. The dashboard plays each
story muted on first visit (browser policy); Enable narration restarts it once
with sound. Captions, replay and direct access to simulation results are provided.
