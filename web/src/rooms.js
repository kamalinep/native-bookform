// The rooms, as they are in the app. Deluxe Ensuite, Bronze Studio and Gold Studio are real prices; the other five are samples.
const PROPERTY = 'Westfield Court Student Accommodation';
const ROOMS = (() => {
  const on = (y, m, d) => Date.UTC(y, m - 1, d), autumn = [on(2025, 10, 15), on(2026, 1, 5)];
  // photo, zoom, and the point it zooms into
  const a = ['deluxe1'], b = ['deluxe2'], c = ['bronze'], d = ['gold'], desk = ['deluxe1', 1.7, '96% 86%'], table = ['bronze', 1.6, '6% 92%'], bed = ['gold', 1.6, '70% 40%'];
  return [
    { name: 'Deluxe Ensuite', kind: 'Private room', from: 395, size: 18, shots: [a, b, desk], starts: autumn },
    { name: 'Premium Ensuite', kind: 'Private room', from: 410, size: 20, shots: [b, a], starts: autumn },
    { name: 'Bronze Studio', kind: 'Entire studio', from: 480, size: 15, shots: [c, table], starts: [on(2025, 12, 1), on(2026, 1, 12)] },
    { name: 'Gold Studio', kind: 'Private kitchen', from: 505, size: 22, shots: [d, bed], starts: [on(2026, 10, 1), on(2027, 1, 4)] },
    { name: 'Premium Studio', kind: 'Private kitchen', from: 525, size: 24, shots: [d, b], starts: autumn },
    { name: 'Platinum Studio', kind: 'Private kitchen', from: 540, size: 26, shots: [c, bed], starts: autumn },
    { name: 'Duplex Studio', kind: 'Private kitchen', from: 560, size: 28, shots: [b, d], starts: autumn },
    { name: 'Penthouse Studio', kind: 'Private kitchen', from: 590, size: 32, shots: [c, d], starts: autumn }
  ];
})();
const STATUS = '<div class="sb" aria-hidden="true"><span>9:41</span><svg width="68" height="12" viewBox="0 0 68 12" fill="none"><g fill="currentColor"><rect y="7" width="3" height="5" rx="1"/><rect x="5" y="5" width="3" height="7" rx="1"/><rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" width="3" height="12" rx="1"/></g><path d="M23 4.5a11 11 0 0 1 14 0M26 7.8a6 6 0 0 1 8 0M29.5 10.8h1" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/><rect x="43.5" y=".5" width="21" height="11" rx="3" stroke="currentColor"/><rect x="45.5" y="2.5" width="17" height="7" rx="1.5" fill="currentColor"/></svg></div>';
