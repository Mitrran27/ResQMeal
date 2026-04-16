// tailwind.config.ts
import type { Config } from 'tailwindcss';
const config: Config = {
  content: ['./src/**/*.{js,ts,jsx,tsx,mdx}'],
  theme: {
    extend: {
      fontFamily: { display: ['Poppins','sans-serif'], body: ['Nunito','sans-serif'] },
      colors: {
        green: { 50:'#f0fae8',100:'#d8f3be',400:'#7cc230',500:'#5ea820',600:'#468c15',700:'#336a0f' },
        orange: { 50:'#fff5eb',100:'#ffe3c2',400:'#ff8c00',500:'#e67e00',600:'#c46a00' },
        yellow: { 100:'#fff3c0',400:'#ffd100' },
        brand: { green:'#5ea820', orange:'#ff8c00', yellow:'#ffd100' },
      },
      borderRadius: { xl:'12px','2xl':'16px','3xl':'24px' },
    },
  },
  plugins: [],
};
export default config;
