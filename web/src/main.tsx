import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import { App } from './App';
import { ResultsProvider } from './data/ResultsContext';
import './index.css';

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <BrowserRouter>
      <ResultsProvider>
        <App />
      </ResultsProvider>
    </BrowserRouter>
  </React.StrictMode>,
);
