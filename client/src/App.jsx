import React from 'react';
import { BrowserRouter, Routes, Route, Navigate, useLocation } from 'react-router-dom';
import { MotionConfig, motion, useScroll, useSpring } from 'framer-motion';
import { AuthProvider, useAuth } from './context/AuthContext';
import { AssessmentProvider } from './context/AssessmentContext';

import ErrorBoundary from './components/common/ErrorBoundary';
import ScrollToTop from './components/common/ScrollToTop';
import Navbar from './components/common/Navbar';
import Footer from './components/common/Footer';
import VideoModal from './components/inApp/VideoModal';
import RoadmapModal from './components/inApp/RoadmapModal';
import AiMentorDrawer from './components/inApp/AiMentorDrawer';
import StudentCursor from './components/landingPreview/StudentCursor';

import LandingPage from './pages/LandingPage';
import AssessmentPage from './pages/AssessmentPage';
import CareersPage from './pages/CareersPage';
import CareerDetailPage from './pages/CareerDetailPage';
import ResourcesPage from './pages/ResourcesPage';
import MentorPage from './pages/MentorPage';
import DashboardPage from './pages/DashboardPage';
import LoginPage from './pages/LoginPage';
import RegisterPage from './pages/RegisterPage';
import DesignPreviewPage from './pages/DesignPreviewPage';

function ProtectedRoute({ children }) {
  const { user } = useAuth();
  const location = useLocation();

  if (!user) {
    return <Navigate to="/login" state={{ from: location }} replace />;
  }
  return children;
}

function PublicOnlyRoute({ children }) {
  const { user } = useAuth();
  const location = useLocation();
  const isForgotMode = location.pathname === '/login' && new URLSearchParams(location.search).get('mode') === 'forgot';

  if (user && !isForgotMode) {
    const from = location.state?.from?.pathname || '/';
    return <Navigate to={from} replace />;
  }
  return children;
}

function AppShell() {
  const location = useLocation();
  const { user } = useAuth();
  const isDesignPreview = location.pathname === '/design-preview';
  const isAuthPage = location.pathname === '/login' || location.pathname === '/register';
  const hideChrome = isDesignPreview || !user || isAuthPage;
  const { scrollYProgress } = useScroll();
  const scaleX = useSpring(scrollYProgress, { stiffness: 220, damping: 28, restDelta: 0.001 });

  return (
    <div className="flex flex-col min-h-screen bg-[#070918] text-slate-100">
      {/* Global Context-Aware Magnetic Cursor */}
      <StudentCursor enabled={!isDesignPreview} />

      {/* Scroll-Driven Field Spectrum Progress Ribbon */}
      {!hideChrome && (
        <motion.div
          style={{ scaleX, transformOrigin: '0%' }}
          className="fixed top-0 left-0 right-0 h-[3px] z-50 bg-gradient-to-r from-blue-500 via-violet-500 via-rose-500 to-amber-400 pointer-events-none"
        />
      )}

      {/* Sticky Navigation */}
      {!hideChrome && <Navbar />}

      {/* Main Application Routes */}
      <main className="flex-1">
        <ErrorBoundary>
          <Routes>
            <Route path="/" element={<ProtectedRoute><LandingPage /></ProtectedRoute>} />
            <Route path="/design-preview" element={<DesignPreviewPage />} />
            <Route path="/assessment" element={<ProtectedRoute><AssessmentPage /></ProtectedRoute>} />
            <Route path="/quiz" element={<Navigate to="/assessment" replace />} />
            <Route path="/careers" element={<ProtectedRoute><CareersPage /></ProtectedRoute>} />
            <Route path="/career/:id" element={<ProtectedRoute><CareerDetailPage /></ProtectedRoute>} />
            <Route path="/resources" element={<ProtectedRoute><ResourcesPage /></ProtectedRoute>} />
            <Route path="/mentor" element={<ProtectedRoute><MentorPage /></ProtectedRoute>} />
            <Route path="/dashboard" element={<ProtectedRoute><DashboardPage /></ProtectedRoute>} />
            <Route path="/profile" element={<Navigate to="/dashboard" replace />} />
            <Route path="/login" element={<PublicOnlyRoute><LoginPage /></PublicOnlyRoute>} />
            <Route path="/register" element={<PublicOnlyRoute><RegisterPage /></PublicOnlyRoute>} />
            <Route path="*" element={<Navigate to={user ? '/' : '/login'} replace />} />
          </Routes>
        </ErrorBoundary>
      </main>

      {/* In-App Modals & Slide-overs */}
      {!hideChrome && (
        <>
          <VideoModal />
          <RoadmapModal />
          <AiMentorDrawer />
        </>
      )}

      {/* Comprehensive Footer */}
      {!hideChrome && <Footer />}
    </div>
  );
}

export default function App() {
  return (
    <MotionConfig reducedMotion="user">
      <AuthProvider>
        <AssessmentProvider>
          <BrowserRouter>
            <ScrollToTop />
            <AppShell />
          </BrowserRouter>
        </AssessmentProvider>
      </AuthProvider>
    </MotionConfig>
  );
}
