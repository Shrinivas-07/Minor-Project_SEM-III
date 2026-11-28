import {
  Sparkles, Cpu, Wrench, Leaf, Shield, Scale,
  TrendingUp, HeartPulse, Rocket, Palette, GraduationCap
} from 'lucide-react';

export const CATEGORY_META = {
  'All': { icon: Sparkles, label: 'All Industries' },
  'Technology & AI': { icon: Cpu, label: 'Software & AI' },
  'Engineering & Manufacturing': { icon: Wrench, label: 'Core Engineering' },
  'Engineering & Green Tech': { icon: Leaf, label: 'Green Tech & Agri' },
  'Government & Public Policy': { icon: Shield, label: 'Govt & Defence' },
  'Civil Services & Law': { icon: Scale, label: 'Law & Judiciary' },
  'Finance & Business': { icon: TrendingUp, label: 'Finance & Corp' },
  'Healthcare & Life Sciences': { icon: HeartPulse, label: 'Medical & Bio' },
  'Aviation & Aerospace': { icon: Rocket, label: 'Aviation & Space' },
  'Design & Creative': { icon: Palette, label: 'Design & Media' },
  'Education & Research': { icon: GraduationCap, label: 'Academic & R&D' },
};
