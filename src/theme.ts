import { Platform } from 'react-native';

export const C = {
  bg: '#05090A',
  bg2: '#0B1312',
  card: 'rgba(255,255,255,0.055)',
  cardSolid: '#121A19',
  cardHi: 'rgba(255,255,255,0.09)',
  border: 'rgba(255,255,255,0.10)',
  borderHi: 'rgba(255,255,255,0.18)',
  lime: '#CEF668',
  limeDim: 'rgba(206,246,104,0.16)',
  limeText: '#0A1205',
  teal: '#3DD9C1',
  tealDim: 'rgba(61,217,193,0.16)',
  amber: '#F7B955',
  coral: '#F2726B',
  violet: '#A78BFA',
  sky: '#6CB8FF',
  text: '#FFFFFF',
  text2: 'rgba(255,255,255,0.66)',
  text3: 'rgba(255,255,255,0.45)',
  danger: '#F2726B',
};

// Top glow of every screen: olive green into teal, fading to black.
export const GLOW = ['#2E4A1D', '#163A33', '#05090A'] as const;

export const R = { sm: 12, md: 18, lg: 22, xl: 28, pill: 999 };

export const font = {
  h1: { fontSize: 32, fontWeight: '800' as const, letterSpacing: -0.8, color: C.text },
  h2: { fontSize: 24, fontWeight: '800' as const, letterSpacing: -0.5, color: C.text },
  h3: { fontSize: 18, fontWeight: '700' as const, letterSpacing: -0.2, color: C.text },
  body: { fontSize: 16, fontWeight: '400' as const, color: C.text2, lineHeight: 22 },
  small: { fontSize: 13, fontWeight: '500' as const, color: C.text3 },
  label: { fontSize: 12, fontWeight: '700' as const, letterSpacing: 1.1, color: C.lime },
  over: { fontSize: 12, fontWeight: '700' as const, letterSpacing: 1.1, color: C.text3 },
};

export const native = Platform.OS !== 'web';
