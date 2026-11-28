// ==============================================================================
// CLEARPATH - 36-Dimension Industry-Wise Psychometric & Interest Matrix
// Covering Core Work Temperaments + 8 Industry Sectors (Current, Future & Rare)
// ==============================================================================

export const traitCategories = [
  {
    id: "core_temperament",
    name: "Core Temperament",
    fullTitle: "Core Cognitive & Work Temperament",
    description: "Fundamental thinking patterns and how you prefer to solve problems daily",
    color: "from-slate-800 to-slate-900",
    traits: [
      { key: "logic", label: "Analytical Logic & Problem Solving", icon: "Brain", description: "Deciphering complex puzzles, mathematical proofs, algorithms, and systematic deductions." },
      { key: "building", label: "Hands-on Building & Lab Craft", icon: "Hammer", description: "Constructing physical prototypes, laboratory experiments, circuits, and real-world machinery." },
      { key: "communication", label: "Persuasive Communication & Articulation", icon: "MessageSquare", description: "Public speaking, courtroom argument, executive pitching, negotiation, and clear writing." },
      { key: "leadership", label: "Team Command, Empathy & Ownership", icon: "Users", description: "Directing high-stakes teams, mentoring colleagues, and taking accountable leadership." },
    ]
  },
  {
    id: "software_ai",
    name: "Software & AI Tech",
    fullTitle: "Software, AI & Deep Digital Systems",
    description: "Software platforms, generative AI, cybersecurity, quantum & spatial computing",
    color: "from-blue-600 to-indigo-700",
    traits: [
      { key: "technology", label: "Software Architecture, Coding & Cloud", icon: "Laptop", description: "Building distributed backend systems, web apps, cloud infrastructure, and DevOps pipelines." },
      { key: "Ai", label: "Artificial Intelligence, LLMs & Data Science", icon: "Cpu", description: "Training deep neural networks, generative AI models, statistical forecasting, and Big Data." },
      { key: "cyber_quantum", label: "Cybersecurity, Blockchain & Quantum Systems", icon: "Shield", description: "Ethical hacking, zero-trust network defense, smart contracts, and quantum computing physics." },
      { key: "spatial_gaming", label: "Spatial Computing, AR/VR & 3D Game Engines", icon: "Gamepad2", description: "Architecting virtual reality worlds, Unity/Unreal physics simulation, and 3D graphics." },
    ]
  },
  {
    id: "core_engineering",
    name: "Core Engineering",
    fullTitle: "Mechanical, Electrical, Civil & Chemical Engineering",
    description: "Tangible hardware, robotics, semiconductors, megastructures, and industrial plants",
    color: "from-cyan-600 to-blue-700",
    traits: [
      { key: "mechanical_auto", label: "Mechanical, Robotics & EV Automotive", icon: "Cog", description: "Thermodynamics, autonomous robotics, CAD kinetics, industrial machines, and EV powertrains." },
      { key: "electrical_vlsi", label: "Electrical Grids, Embedded & Silicon VLSI", icon: "Zap", description: "Designing semiconductor microchips, RTL logic, HVDC power grids, and 5G telecom hardware." },
      { key: "civil_arch", label: "Civil Infrastructure, Bridges & Urban Design", icon: "Building2", description: "Structural engineering, metros, skyscrapers, sustainable cities, and geotechnical works." },
      { key: "chemical_materials", label: "Chemical Processes, Metallurgy & Nanomaterials", icon: "FlaskConical", description: "Process engineering, petrochemicals, battery chemistry, superalloys, and industrial synthesis." },
    ]
  },
  {
    id: "aerospace_maritime",
    name: "Aviation, Space & Sea",
    fullTitle: "Aviation, Spaceflight & Maritime Frontiers",
    description: "Cockpit operations, satellites, astrophysics, deep oceanography & drone logistics",
    color: "from-sky-600 to-indigo-800",
    traits: [
      { key: "Avation", label: "Commercial Aviation, Piloting & Air Traffic", icon: "Plane", description: "Airline flight deck operations, avionics safety, radar vectoring (ATC), and airspace control." },
      { key: "space_astro", label: "Rocketry, Satellite Systems & Astrophysics", icon: "Rocket", description: "Orbital mechanics, launch propulsion, ISRO/space missions, and observational cosmology." },
      { key: "marine_ocean", label: "Marine Engineering, Naval Craft & Oceanography", icon: "Anchor", description: "Ship propulsion architecture, offshore structures, submersibles, and deep-sea ocean science." },
      { key: "drones_mobility", label: "Autonomous Drones, UAVs & Global Logistics", icon: "Navigation", description: "Unmanned aerial swarm systems, smart freight routing, and intercontinental supply chains." },
    ]
  },
  {
    id: "govt_defence_law",
    name: "Govt, Defence & Law",
    fullTitle: "Civil Services, Armed Forces, Judiciary & Regulation",
    description: "IAS/IPS/IES, armed forces command, constitutional courts, RBI/SEBI & public policy",
    color: "from-amber-600 to-rose-700",
    traits: [
      { key: "government", label: "Civil Services (IAS/IPS/IFS) & Public Policy", icon: "Flag", description: "District administration, foreign diplomacy, public welfare governance, and policy execution." },
      { key: "defence_security", label: "Armed Forces (NDA/CDS) & Strategic Defence", icon: "Award", description: "Commissioned officer command in Army/Navy/Air Force, defense tech (DRDO), and security." },
      { key: "law_judiciary", label: "Judiciary, Corporate Law & Tech IP Patents", icon: "Scale", description: "Magistrate adjudication, courtroom advocacy, M&A corporate law, and cyber IP regulation." },
      { key: "public_finance_govt", label: "Central Banking (RBI/SEBI), Tax & Govt Audit", icon: "Landmark", description: "Monetary regulation, central revenue/income tax services (SSC CGL), and sovereign auditing." },
    ]
  },
  {
    id: "healthcare_bio",
    name: "Medical & Bio-Science",
    fullTitle: "Medicine, Biotech, Neuroscience & Forensic Science",
    description: "Doctors, surgeons, CRISPR genetics, pharma R&D, psychology, and forensic crime labs",
    color: "from-emerald-600 to-teal-700",
    traits: [
      { key: "medical", label: "Clinical Medicine, Surgery & Healthcare Ops", icon: "Stethoscope", description: "MBBS/MD patient diagnosis, surgical precision, emergency care, and hospital leadership." },
      { key: "biotech_genomics", label: "Biotech, CRISPR Genetics & Pharma Discovery", icon: "Dna", description: "Molecular biology, genetic therapeutics, vaccine R&D, and computational bioinformatics." },
      { key: "neuro_psych", label: "Clinical Psychology & Cognitive Neuroscience", icon: "HeartHandshake", description: "Mental health counseling, neurobiology, behavioral therapy, and brain-computer interfaces." },
      { key: "forensic_allied", label: "Forensic Science, MedTech Devices & Rehab", icon: "Microscope", description: "DNA criminalistics lab analysis, MRI/prosthetic engineering, and clinical physiotherapy." },
    ]
  },
  {
    id: "finance_business",
    name: "Finance & Strategy",
    fullTitle: "Investment Banking, Quant, CA & Corporate Strategy",
    description: "Capital markets, algorithmic trading, actuarial risk, chartered accountancy & consulting",
    color: "from-indigo-600 to-violet-700",
    traits: [
      { key: "finance", label: "Investment Banking, PE/VC & Corporate Finance", icon: "DollarSign", description: "Mergers & acquisitions, startup venture capital, asset valuation, and capital raising." },
      { key: "quant_actuarial", label: "Quantitative Trading, Actuarial & Risk Math", icon: "TrendingUp", description: "High-frequency algorithmic trading, stochastic calculus, insurance pricing, and econometrics." },
      { key: "accounting_audit", label: "Chartered Accountancy, Tax & Risk Audit", icon: "Calculator", description: "Statutory corporate auditing, GST/international taxation, forensic accounting, and CFO track." },
      { key: "product_strategy", label: "Product Management, Consulting & HR Leadership", icon: "Briefcase", description: "Scaling digital products, MBB strategy consulting, digital growth, and talent psychology." },
    ]
  },
  {
    id: "creative_media",
    name: "Design, Cinema & Arts",
    fullTitle: "UI/UX, Film, Journalism, Audio & Luxury Craft",
    description: "Digital design, filmmaking, sound mastering, investigative media, fashion & culinary arts",
    color: "from-purple-600 to-pink-600",
    traits: [
      { key: "creativity", label: "UI/UX, Industrial Product Design & Branding", icon: "Palette", description: "Human-centered digital interfaces, hardware ergonomics, typography, and visual systems." },
      { key: "film_audio", label: "Cinema Direction, VFX & Sound Engineering", icon: "Film", description: "Filmmaking, cinematography, acoustic studio production, and immersive media storytelling." },
      { key: "content", label: "Investigative Journalism, Publishing & PR", icon: "Newspaper", description: "Data journalism, broadcast media, crisis communications, and documentary investigations." },
      { key: "fashion_luxury", label: "Fashion Couture, Culinary Arts & Hospitality", icon: "Sparkles", description: "Apparel design, luxury gastronomy & Michelin culinary leadership, and hospitality curation." },
    ]
  },
  {
    id: "earth_sports_edu",
    name: "Agri, Climate & Sports",
    fullTitle: "Agriculture, Climate Energy, Sports & Education",
    description: "Precision AgTech, Indian Forest Service, clean nuclear/solar, athletics & academia",
    color: "from-green-600 to-emerald-700",
    traits: [
      { key: "agriculture_forest", label: "AgTech, Agronomy & Forest Service (IFS)", icon: "Sprout", description: "Precision drone agriculture, soil biotechnology, wildlife ecology, and forest conservation." },
      { key: "nature", label: "Renewable Energy, Clean Nuclear & Carbon ESG", icon: "Leaf", description: "Solar/hydrogen grids, nuclear fusion reactors, ESG sustainability, and net-zero climate policy." },
      { key: "sports", label: "High-Performance Sports, Athletics & Coaching", icon: "Activity", description: "Competitive sports biomechanics, kinetic conditioning, telemetry, and championship coaching." },
      { key: "teaching", label: "Academic Professorship, Research & EdTech", icon: "GraduationCap", description: "University teaching, foundational peer-reviewed research, and scalable EdTech pedagogy." },
    ]
  }
];

export const allTraits = traitCategories.flatMap((c) => c.traits);

// Balanced neutral baseline (3/10) so no field artificially dominates unless selected high
export const NEUTRAL_BASELINE_SCORES = allTraits.reduce((acc, t) => {
  acc[t.key] = 3;
  return acc;
}, {});

function buildPreset(overrides) {
  return {
    ...NEUTRAL_BASELINE_SCORES,
    ...overrides,
  };
}

export const archetypePresets = [
  {
    name: "AI & Software Innovator",
    sector: "Private Tech",
    tagline: "AI engineering, cloud architecture, cybersecurity & tech product",
    scores: buildPreset({
      technology: 10, Ai: 10, logic: 9, cyber_quantum: 8, spatial_gaming: 7,
      building: 8, product_strategy: 7, communication: 6
    })
  },
  {
    name: "Core Hardware & Robotics Engineer",
    sector: "Engineering & Manufacturing",
    tagline: "Mechanical, EV automotive, silicon VLSI, robotics & PSU engineering",
    scores: buildPreset({
      mechanical_auto: 10, electrical_vlsi: 10, building: 10, logic: 9,
      civil_arch: 7, chemical_materials: 7, technology: 7, nature: 6
    })
  },
  {
    name: "Civil Services, IAS & Regulatory",
    sector: "Government & Public Service",
    tagline: "UPSC IAS/IPS, State PCS, RBI Grade B, SSC CGL & IES administration",
    scores: buildPreset({
      government: 10, public_finance_govt: 9, law_judiciary: 8, leadership: 9,
      communication: 9, logic: 8, defence_security: 7, agriculture_forest: 6
    })
  },
  {
    name: "Armed Forces & Strategic Defence",
    sector: "Government & Defence",
    tagline: "NDA/CDS officer command, ISRO/DRDO research & tactical leadership",
    scores: buildPreset({
      defence_security: 10, leadership: 10, government: 9, sports: 9,
      Avation: 8, space_astro: 8, mechanical_auto: 7, logic: 8
    })
  },
  {
    name: "Aerospace, Pilot & Ocean Explorer",
    sector: "Aviation, Space & Sea",
    tagline: "Commercial pilot, satellite engineer, astrophysicist & marine tech",
    scores: buildPreset({
      Avation: 10, space_astro: 10, drones_mobility: 9, marine_ocean: 8,
      mechanical_auto: 8, logic: 9, building: 8, leadership: 7
    })
  },
  {
    name: "Doctor, Biotech & Neuro-Scientist",
    sector: "Healthcare & Bio",
    tagline: "MBBS/MD surgeon, CRISPR genetics, pharma R&D, forensics & neuro",
    scores: buildPreset({
      medical: 10, biotech_genomics: 10, neuro_psych: 9, forensic_allied: 8,
      logic: 9, leadership: 7, communication: 8, building: 6
    })
  },
  {
    name: "Quant, Investment Banker & CA",
    sector: "Private Finance",
    tagline: "Quantitative trading, M&A banking, actuarial risk, CA & VC",
    scores: buildPreset({
      finance: 10, quant_actuarial: 10, accounting_audit: 9, logic: 10,
      product_strategy: 8, public_finance_govt: 7, communication: 7, leadership: 7
    })
  },
  {
    name: "Corporate Law & Judiciary Magistrate",
    sector: "Legal & Justice",
    tagline: "Judicial magistrate, corporate M&A attorney & cyber IP law",
    scores: buildPreset({
      law_judiciary: 10, communication: 10, logic: 9, government: 8,
      public_finance_govt: 7, leadership: 8, content: 7
    })
  },
  {
    name: "Creative Director, UX & Culinary",
    sector: "Design, Media & Arts",
    tagline: "UI/UX design, film direction, investigative media, fashion & culinary",
    scores: buildPreset({
      creativity: 10, film_audio: 9, content: 9, fashion_luxury: 9,
      spatial_gaming: 8, communication: 9, product_strategy: 7
    })
  },
  {
    name: "AgTech, Clean Nuclear & Pro Sports",
    sector: "Climate, Agri & Sports",
    tagline: "Precision farming, IFS forest officer, clean energy & sports science",
    scores: buildPreset({
      agriculture_forest: 10, nature: 10, sports: 9, teaching: 8,
      chemical_materials: 7, civil_arch: 7, building: 8, leadership: 8
    })
  }
];
