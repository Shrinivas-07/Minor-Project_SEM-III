/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        brand: {
          50: '#eff6ff',
          100: '#dbeafe',
          200: '#bfdbfe',
          300: '#93c5fd',
          400: '#60a5fa',
          500: '#2563eb',
          600: '#1d4ed8', // Crisp Cobalt
          700: '#1e40af',
          800: '#1e3a8a',
          900: '#172554',
          950: '#0f172a',
        },
        accent: {
          500: '#0284c7',
          600: '#0369a1',
        },
        success: {
          500: '#059669',
          600: '#047857',
        },
        // "Mix of Both" Student Startup Palette (Warm Cream + Space Indigo + Candy Brights)
        cream: {
          50: '#FFFDF9',
          100: '#FFF8EC',
          200: '#FEF0D6',
        },
        cosmic: {
          950: '#100D30',
          900: '#16123F',
          800: '#211C5E',
          700: '#2E287A',
          600: '#4338CA',
        },
        candy: {
          amber: '#FFB800',
          mint: '#10B981',
          coral: '#FF5C8A',
          violet: '#8B5CF6',
          cyan: '#06B6D4',
        },
        canvas: {
          paper: '#FAF8F3',
          sand: '#F3EFE6',
        },
        ink: {
          indigo: '#17153B',
          slate: '#334155',
        }
      },
      fontFamily: {
        sans: ['Inter', 'Plus Jakarta Sans', 'system-ui', '-apple-system', 'sans-serif'],
        display: ['Plus Jakarta Sans', 'Inter', 'system-ui', 'sans-serif'],
        playful: ['Fredoka', 'Plus Jakarta Sans', 'system-ui', 'sans-serif'],
        mono: ['JetBrains Mono', 'ui-monospace', 'SFMono-Regular', 'monospace'],
      },
      boxShadow: {
        '2xs': '0 1px 2px rgba(15, 23, 42, 0.04)',
        'xs': '0 1px 2px 0 rgba(0, 0, 0, 0.05)',
        'soft': '0 1px 3px rgba(15, 23, 42, 0.04), 0 8px 24px -4px rgba(15, 23, 42, 0.06)',
        'card': '0 1px 2px rgba(15, 23, 42, 0.04), 0 4px 12px rgba(15, 23, 42, 0.03)',
      }
    },
  },
  plugins: [],
}
