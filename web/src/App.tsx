import { Navigate, Route, Routes } from 'react-router-dom';
import { Layout } from './app/Layout';
import { DashboardPage } from './pages/DashboardPage';
import { WaterPage } from './pages/WaterPage';
import { MedicationPage } from './pages/MedicationPage';
import { CoPage } from './pages/CoPage';
import { OilPage } from './pages/OilPage';
import { AboutPage } from './pages/AboutPage';

export function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route path="/" element={<DashboardPage />} />
        <Route path="/water" element={<WaterPage />} />
        <Route path="/medication" element={<MedicationPage />} />
        <Route path="/co" element={<CoPage />} />
        <Route path="/oil" element={<OilPage />} />
        <Route path="/about" element={<AboutPage />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Route>
    </Routes>
  );
}
