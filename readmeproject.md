## 📁 Repository Structure

```
ClearPath/
├── .github/
│   └── workflows/
│       └── ci.yml                       # GitHub Actions CI pipeline
│
├── client/                              # React 18 + Vite Frontend
│   ├── public/                          # Static assets directory
│   ├── src/
│   │   ├── components/
│   │   │   ├── common/
│   │   │   │   ├── ClearPathLogo.jsx    # Brand logo & icon mark
│   │   │   │   ├── ErrorBoundary.jsx    # Resilient UI error boundary
│   │   │   │   ├── Footer.jsx           # Application footer
│   │   │   │   ├── FormattedMessage.jsx # Markdown/formatted AI response renderer
│   │   │   │   ├── Navbar.jsx           # Sticky navigation bar with Advisor trigger
│   │   │   │   └── ScrollToTop.jsx      # Route-change scroll restoration
│   │   │   └── inApp/
│   │   │       ├── AiMentorDrawer.jsx   # Global AI Career Advisor slide-over drawer
│   │   │       ├── FieldResourcesHub.jsx# In-app YouTube video, courses & guides modal
│   │   │       ├── RoadmapModal.jsx     # Interactive 4-phase syllabus modal
│   │   │       └── VideoModal.jsx       # Video resource modal wrapper
│   │   ├── context/
│   │   │   ├── AssessmentContext.jsx    # Assessment scores, Top-10 matching, saved bookmarks & modals
│   │   │   └── AuthContext.jsx          # Supabase & OTP session authentication state
│   │   ├── data/
│   │   │   ├── careersData.js           # 82 verified industry-wide career pathways
│   │   │   ├── degreesData.js           # Degree tracks & entrance exam benchmarks
│   │   │   ├── resourcesData.js         # Featured roadmaps & tutorial resources
│   │   │   └── traitsData.js            # 36 aptitude dimensions across 9 industry sectors
│   │   ├── pages/
│   │   │   ├── LandingPage.jsx          # Interactive aptitude preview & overview landing page
│   │   │   ├── AssessmentPage.jsx       # 36-trait 9-sector matrix & Top-10 career results
│   │   │   ├── CareersPage.jsx          # 82-career industry directory, filters & compare
│   │   │   ├── CareerDetailPage.jsx     # Career dossier, roadmap checklist, courses & video studio
│   │   │   ├── ResourcesPage.jsx        # Industry-wise videos, roadmaps, courses & guides hub
│   │   │   ├── MentorPage.jsx           # Dedicated full-page AI Career Advisor
│   │   │   ├── DashboardPage.jsx        # User profile, saved bookmarks & assessment history
│   │   │   ├── LoginPage.jsx            # Email/OTP & demo login authentication
│   │   │   └── RegisterPage.jsx         # User registration with email OTP verification
│   │   ├── services/
│   │   │   ├── api.js                   # Express REST API client
│   │   │   └── supabase.js              # Supabase browser client initializer
│   │   ├── utils/
│   │   │   ├── categoryMeta.js          # Industry icons & display labels
│   │   │   ├── mentorPrompts.js         # Career-specific dynamic chatbot prompt generator
│   │   │   ├── pointerGlow.js           # Zero-lag chromatic border pointer tracking helper
│   │   │   └── youtube.js               # Verified single-video ID & URL resolution helpers
│   │   ├── App.jsx                      # Main router & application layout shell
│   │   ├── index.css                    # Tailwind directives & GPU chromatic border utilities
│   │   └── main.jsx                     # React application entry point
│   ├── .env.example                     # Frontend environment variable template
│   ├── index.html                       # HTML template with Google Fonts
│   ├── postcss.config.js                # PostCSS configuration
│   ├── tailwind.config.js               # Design tokens, brand colors & shadows
│   ├── vercel.json                      # Vercel SPA rewrites configuration
│   ├── vite.config.js                   # Dev server & proxy configuration
│   └── package.json                     # Frontend dependencies & scripts
│
├── database/
│   ├── seed_data.sql                    # Pre-populated careers & resource catalog seed
│   └── supabase_schema.sql              # Supabase PostgreSQL schema with Row Level Security (RLS)
│
├── server/                              # Node.js / Express REST Backend
│   ├── src/
│   │   ├── config/
│   │   │   ├── env.js                   # Centralized environment config loader
│   │   │   ├── gemini.js                # Google Gemini AI client setup
│   │   │   └── supabase.js              # Supabase server/admin client setup
│   │   ├── controllers/
│   │   │   ├── aiController.js          # AI Career Advisor chat handlers
│   │   │   ├── assessmentController.js  # Aptitude scoring & assessment history handlers
│   │   │   ├── authController.js        # Registration, OTP & login handlers
│   │   │   ├── careerController.js      # Career catalog & category query handlers
│   │   │   ├── resourceController.js    # Learning resources retrieval handler
│   │   │   └── userController.js        # Profile & saved career bookmarks handlers
│   │   ├── data/
│   │   │   └── defaultCareers.js        # Fallback/master 82-career database
│   │   ├── middlewares/
│   │   │   ├── authMiddleware.js        # JWT & Supabase token verification middleware
│   │   │   ├── errorMiddleware.js       # Global Express error & 404 middleware
│   │   │   └── loggerMiddleware.js      # HTTP request logging middleware
│   │   ├── routes/
│   │   │   ├── aiRoutes.js              # /api/ai endpoints
│   │   │   ├── assessmentRoutes.js      # /api/assessments endpoints
│   │   │   ├── authRoutes.js            # /api/auth endpoints
│   │   │   ├── careerRoutes.js          # /api/careers endpoints
│   │   │   ├── resourceRoutes.js        # /api/resources endpoints
│   │   │   └── userRoutes.js            # /api/users endpoints
│   │   ├── services/
│   │   │   ├── aiService.js             # Gemini advisory prompt engineering & offline fallback
│   │   │   ├── assessmentService.js     # Contrastive domain-gated career scoring logic
│   │   │   ├── authService.js           # Account creation & verification orchestration
│   │   │   ├── careerService.js         # Career lookup, search & Supabase sync
│   │   │   ├── emailService.js          # Brevo transactional OTP email delivery
│   │   │   ├── otpService.js            # OTP generation, hashing & expiration checks
│   │   │   └── userService.js           # User profile & bookmark persistence logic
│   │   ├── utils/
│   │   │   ├── responseHandler.js       # Standardized JSON API response formatter
│   │   │   └── validators.js            # Career normalization, UUID & email validators
│   │   └── app.js                       # Express app initialization, CORS & health routes
│   ├── .env.example                     # Backend environment variable template
│   ├── render.yaml                      # Render cloud deployment blueprint
│   ├── server.js                        # HTTP server entry point with graceful shutdown
│   └── package.json                     # Backend dependencies & scripts
│
├── .gitignore                           # Git exclusion rules (.env, .venv, node_modules, dist)
├── package.json                         # Monorepo root scripts
├── readmeproject.md                     # Standalone repository structure reference
└── README.md                            # Main project documentation
```
