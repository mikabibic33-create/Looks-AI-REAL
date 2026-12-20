// All content for the app. Everything is local; nothing is fetched.
export const IMG = {
  welcomeM: require('../assets/img/welcome_m.jpg'),
  welcomeW: require('../assets/img/welcome_w.jpg'),
  goalSkin: require('../assets/img/goal_skin.jpg'),
  goalPosture: require('../assets/img/goal_posture.jpg'),
  goalPhotos: require('../assets/img/goal_photos.jpg'),
  goalConfidence: require('../assets/img/goal_confidence.jpg'),
  goalFood: require('../assets/img/goal_food.jpg'),
  goalSleep: require('../assets/img/goal_sleep.jpg'),
  areaJaw: require('../assets/img/area_jaw.jpg'),
  areaSkin: require('../assets/img/area_skin.jpg'),
  areaHair: require('../assets/img/area_hair.jpg'),
  areaBrows: require('../assets/img/area_brows.jpg'),
  areaNeck: require('../assets/img/area_neck.jpg'),
  areaStyle: require('../assets/img/area_style.jpg'),
  tipWindow: require('../assets/img/tip_window.jpg'),
  tipEye: require('../assets/img/tip_eyelevel.jpg'),
  tipPlain: require('../assets/img/tip_plain.jpg'),
  tipBack: require('../assets/img/tip_backlight.jpg'),
  skinOily: require('../assets/img/skin_oily.jpg'),
  skinDry: require('../assets/img/skin_dry.jpg'),
  skinCombo: require('../assets/img/skin_combo.jpg'),
  skinNormal: require('../assets/img/skin_normal.jpg'),
  hairStraight: require('../assets/img/hair_straight.jpg'),
  hairWavy: require('../assets/img/hair_wavy.jpg'),
  hairCurly: require('../assets/img/hair_curly.jpg'),
  hairCoily: require('../assets/img/hair_coily.jpg'),
  faceOval: require('../assets/img/face_oval.jpg'),
  faceRound: require('../assets/img/face_round.jpg'),
  faceSquare: require('../assets/img/face_square.jpg'),
  faceHeart: require('../assets/img/face_heart.jpg'),
  day1: require('../assets/img/face_day1.jpg'),
  week8: require('../assets/img/face_week8.jpg'),
  lessonCleanse: require('../assets/img/lesson_cleanse.jpg'),
  standTall: require('../assets/img/standtall.jpg'),
  patDry: require('../assets/img/skin_patdry.jpg'),
  park: require('../assets/img/park.jpg'),
  checkin: require('../assets/img/checkin.jpg'),
  sunriseRoom: require('../assets/img/sunrise_room.jpg'),
  spaghetti: require('../assets/img/meal_spaghetti.jpg'),
  bedSunrise: require('../assets/img/bed_sunrise.jpg'),
  bedroomDawn: require('../assets/img/bedroom_dawn.jpg'),
  bowlHero: require('../assets/img/bowl_hero.jpg'),
  bowlAngle: require('../assets/img/bowl_angle.jpg'),
  broccoli: require('../assets/img/broccoli_pot.jpg'),
  chickenRice: require('../assets/img/chicken_rice_alt.jpg'),
  cleanse: require('../assets/img/learn_cleanse.jpg'),
  moisturise: require('../assets/img/learn_moisturise.jpg'),
  serum: require('../assets/img/learn_serum.jpg'),
  oatsHero: require('../assets/img/oats_hero.jpg'),
  oatsJar: require('../assets/img/oats_jar_chia.jpg'),
  salmon: require('../assets/img/salmon_hero.jpg'),
  neckStretch: require('../assets/img/w_neck_stretch.jpg'),
  selfieWindow: require('../assets/img/w_selfie_window.jpg'),
  phoneWindow: require('../assets/img/w_phone_window.jpg'),
  jawSide: require('../assets/img/w_jaw_side.jpg'),
  banana: require('../assets/img/banana_coffee.jpg'),
  vegPan: require('../assets/img/veg_pan.jpg'),
  handsPhone: require('../assets/img/hands_phone.jpg'),
  logo: require('../assets/logo.png'),
};

export type Pick = { id: string; title: string; sub?: string; img: any; icon?: string };

export const GOALS: Pick[] = [
  { id: 'skin', title: 'Clearer skin', img: IMG.goalSkin, icon: 'drop' },
  { id: 'posture', title: 'Better posture', img: IMG.goalPosture, icon: 'stand' },
  { id: 'photos', title: 'Look good in photos', img: IMG.goalPhotos, icon: 'cam' },
  { id: 'confidence', title: 'More confidence', img: IMG.goalConfidence, icon: 'heart' },
  { id: 'food', title: 'Eat cleaner', img: IMG.goalFood, icon: 'leaf' },
  { id: 'sleep', title: 'Sleep better', img: IMG.goalSleep, icon: 'moon' },
];

export const AREAS: Pick[] = [
  { id: 'jaw', title: 'Jaw and face', sub: 'Defined, less puffy', img: IMG.areaJaw },
  { id: 'skin', title: 'Skin', sub: 'Clear, even skin', img: IMG.areaSkin },
  { id: 'hair', title: 'Hair', sub: 'A cut that suits you', img: IMG.areaHair },
  { id: 'brows', title: 'Brows and beard', sub: 'Neat lines', img: IMG.areaBrows },
  { id: 'neck', title: 'Neck and posture', sub: 'Stand taller', img: IMG.areaNeck },
  { id: 'style', title: 'Style', sub: 'Outfits that work', img: IMG.areaStyle },
];

export const SKIN_TYPES = [
  { id: 'oily', title: 'Oily', img: IMG.skinOily },
  { id: 'dry', title: 'Dry', img: IMG.skinDry },
  { id: 'combo', title: 'Combo', img: IMG.skinCombo },
  { id: 'normal', title: 'Normal', img: IMG.skinNormal },
];
export const HAIR_TYPES = [
  { id: 'straight', title: 'Straight', img: IMG.hairStraight },
  { id: 'wavy', title: 'Wavy', img: IMG.hairWavy },
  { id: 'curly', title: 'Curly', img: IMG.hairCurly },
  { id: 'coily', title: 'Coily', img: IMG.hairCoily },
];
export const FACE_SHAPES = [
  { id: 'oval', title: 'Oval', img: IMG.faceOval },
  { id: 'round', title: 'Round', img: IMG.faceRound },
  { id: 'square', title: 'Square', img: IMG.faceSquare },
  { id: 'heart', title: 'Heart', img: IMG.faceHeart },
];

export const MUSCLES = [
  { id: 'chest', title: 'Chest', sub: 'Push-ups to bench', icon: 'bolt' },
  { id: 'shoulders', title: 'Shoulders', sub: 'Wider frame', icon: 'stand' },
  { id: 'arms', title: 'Arms', sub: 'Biceps and triceps', icon: 'bolt' },
  { id: 'back', title: 'Back', sub: 'Posture and width', icon: 'stand' },
  { id: 'core', title: 'Core', sub: 'Abs and obliques', icon: 'timer' },
  { id: 'legs', title: 'Legs and glutes', sub: 'Strength and balance', icon: 'rocket' },
  { id: 'neck', title: 'Neck', sub: 'Thicker, steadier', icon: 'bust' },
  { id: 'mobility', title: 'Mobility', sub: 'Hips and shoulders', icon: 'leaf' },
];

export const DAYS = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
// Each day is a list of tags. Tap a day to cycle through presets.
export const DAY_PRESETS: string[][] = [
  ['Work 9 to 5', 'Gym 6 PM'],
  ['Work 9 to 5'],
  ['Work 9 to 3', 'Gym 4 PM'],
  ['Free'],
  ['Free', 'Prep + check-in'],
  ['Shift work'],
];
export const DEFAULT_WEEK = [0, 1, 0, 1, 2, 3, 4];

export const DAILY_GOALS = [
  { min: 3, title: '3 min', sub: 'Quick', bars: 1 },
  { min: 5, title: '5 min', sub: 'Easy', bars: 2 },
  { min: 10, title: '10 min', sub: 'Steady', bars: 3, badge: 'Most picked' },
  { min: 15, title: '15 min', sub: 'Serious', bars: 4 },
];

export type QuestKind = 'tick' | 'standtall' | 'skin' | 'neck' | 'water' | 'lesson';
export type Quest = { id: string; title: string; sub: string; mins: number; cat: 'Body' | 'Skin' | 'Confidence'; kind: QuestKind; xp: number };

export const QUESTS: Quest[] = [
  { id: 'water', title: 'Drink 2 litres of water', sub: 'Tap a glass each time', mins: 1, cat: 'Body', kind: 'water', xp: 10 },
  { id: 'standtall', title: 'Stand tall', sub: '4 cues, 1 minute', mins: 1, cat: 'Body', kind: 'standtall', xp: 10 },
  { id: 'neck', title: 'Neck reset', sub: '4 moves, 2 minutes', mins: 2, cat: 'Body', kind: 'neck', xp: 10 },
  { id: 'skinam', title: 'Morning skin routine', sub: 'Cleanse, pat dry, moisturise, SPF', mins: 3, cat: 'Skin', kind: 'skin', xp: 10 },
  { id: 'spf', title: 'SPF before you go out', sub: 'Even when it is cloudy', mins: 1, cat: 'Skin', kind: 'tick', xp: 10 },
  { id: 'lesson', title: '2-min lesson', sub: 'Rinse and cleanse', mins: 2, cat: 'Skin', kind: 'lesson', xp: 10 },
  { id: 'voice', title: 'Voice warm-up', sub: '2 min, before your first call', mins: 2, cat: 'Confidence', kind: 'tick', xp: 10 },
  { id: 'brave', title: 'Brave rep', sub: 'Say hi to one new person', mins: 1, cat: 'Confidence', kind: 'tick', xp: 10 },
  { id: 'scroll', title: 'Scroll less tonight', sub: 'Phone down by 10:30', mins: 1, cat: 'Confidence', kind: 'tick', xp: 10 },
];

export const STAND_CUES = [
  { title: 'Feet under hips', body: 'Weight even on both feet. Soft knees.' },
  { title: 'Ears over shoulders', body: 'Tuck your chin a little and grow tall through the top of your head.' },
  { title: 'Shoulders down and back', body: 'Slide your shoulder blades into your back pockets.' },
  { title: 'Breathe low', body: 'Three slow breaths into your belly. Stay tall.' },
];

export const NECK_MOVES = [
  { title: 'Chin tucks', body: 'Pull your chin straight back, hold 2 seconds, release.', holds: 6 },
  { title: 'Side neck stretch', body: 'Ear toward your shoulder. Hold for 5 slow breaths, then switch sides.', holds: 6 },
  { title: 'Shoulder rolls', body: 'Big slow circles, backwards. Let your arms hang.', holds: 6 },
  { title: 'Wall angels', body: 'Back on a wall, arms up and down like a snow angel.', holds: 6 },
];
export const NECK_CUES = ['Drop your shoulder. Breathe slowly.', 'Slow is better than far.', 'Keep your jaw loose.', 'Long neck, soft face.'];

export const SKIN_STEPS = [
  { title: 'Cleanse', body: 'Lukewarm water and a gentle cleanser. Massage for 20 seconds.', secs: 30, img: IMG.cleanse, timer: 'Massage in circles' },
  { title: 'Pat dry', body: "Press a clean towel to your face. Don't rub. Leave your skin a little damp for moisturiser.", secs: 15, img: IMG.patDry, timer: 'Gentle presses' },
  { title: 'Moisturise', body: 'A pea-sized amount. Dot it on, then spread it upward.', secs: 30, img: IMG.moisturise, timer: 'Spread it upward' },
  { title: 'SPF', body: 'Two finger lengths of SPF 30 or higher. Face, ears and neck.', secs: 20, img: IMG.serum, timer: 'Ears and neck too' },
];

export type Lesson = { id: string; title: string; topic: string; mins: number; img: any; steps: { title: string; body: string; secs: number }[] };
export const LESSONS: Lesson[] = [
  { id: 'cleanse', title: 'Rinse and cleanse', topic: 'Skin', mins: 2, img: IMG.lessonCleanse, steps: [
    { title: 'Rinse and cleanse', body: "Lukewarm water and a gentle cleanser. Pat dry, don't rub.", secs: 25 },
    { title: 'How much cleanser', body: 'A pea-sized amount is enough. More only dries you out.', secs: 20 },
    { title: 'Morning or night', body: 'Night matters most. In the morning, water is often enough.', secs: 20 },
  ] },
  { id: 'breakfast', title: 'Breakfast that keeps you full', topic: 'Food', mins: 2, img: IMG.oatsHero, steps: [
    { title: 'Protein first', body: 'Aim for 25 to 30 g at breakfast. Eggs, Greek yogurt or overnight oats with milk.', secs: 25 },
    { title: 'Make it the night before', body: 'Oats, milk, chia and berries in a jar. Two minutes, done.', secs: 20 },
    { title: 'Keep it boring', body: 'The same good breakfast every day is a win, not a failure.', secs: 20 },
  ] },
  { id: 'posture', title: 'Stand tall without trying', topic: 'Posture', mins: 2, img: IMG.standTall, steps: [
    { title: 'Stack yourself', body: 'Ears over shoulders, shoulders over hips. Think tall, not stiff.', secs: 20 },
    { title: 'Screens up', body: 'Raise your phone to eye level instead of dropping your head.', secs: 20 },
    { title: 'Reset every hour', body: 'One slow breath and a chin tuck. That is the whole habit.', secs: 20 },
  ] },
  { id: 'sleep', title: 'Lights out by 11', topic: 'Sleep', mins: 2, img: IMG.bedSunrise, steps: [
    { title: 'Same time every night', body: 'Your body likes a rhythm more than extra hours.', secs: 20 },
    { title: 'Phone out of reach', body: 'Charge it across the room. Your alarm still rings.', secs: 20 },
    { title: 'Cool and dark', body: 'A cool room and no light helps you fall asleep faster.', secs: 20 },
  ] },
  { id: 'spf', title: 'SPF every day', topic: 'Skin', mins: 2, img: IMG.serum, steps: [
    { title: 'Why daily', body: 'Most skin ageing comes from the sun, even on cloudy days.', secs: 20 },
    { title: 'How much', body: 'Two finger lengths for face and neck.', secs: 20 },
    { title: 'Last step', body: 'SPF goes on after moisturiser, every morning.', secs: 20 },
  ] },
];

export const ROUTINES: Record<string, { morning: { t: string; s: string; ev?: string }[]; night: { t: string; s: string; ev?: string }[] }> = {
  oily: {
    morning: [{ t: 'Gel cleanser', s: 'Lukewarm water' }, { t: 'Niacinamide serum', s: 'Optional', ev: 'Some evidence' }, { t: 'Oil-free moisturiser', s: 'Light gel' }, { t: 'SPF 30+', s: 'Matte finish', ev: 'Good evidence' }],
    night: [{ t: 'Gel cleanser', s: 'Twice if you wore SPF' }, { t: 'Salicylic acid', s: '2 to 3 nights a week', ev: 'Good evidence' }, { t: 'Light moisturiser', s: 'Gel is fine' }],
  },
  dry: {
    morning: [{ t: 'Cream cleanser', s: 'Or just water' }, { t: 'Hyaluronic serum', s: 'On damp skin', ev: 'Some evidence' }, { t: 'Rich moisturiser', s: 'Ceramides help' }, { t: 'SPF 30+', s: 'Every day', ev: 'Good evidence' }],
    night: [{ t: 'Cream cleanser', s: 'Lukewarm water' }, { t: 'Retinol', s: '2 nights a week to start', ev: 'Good evidence' }, { t: 'Thick moisturiser', s: 'Seal it in' }],
  },
  combo: {
    morning: [{ t: 'Gentle cleanser', s: 'Lukewarm water' }, { t: 'Niacinamide serum', s: 'Optional', ev: 'Some evidence' }, { t: 'Light moisturiser', s: 'Gel is fine' }, { t: 'SPF 30+', s: 'Every day', ev: 'Good evidence' }],
    night: [{ t: 'Gentle cleanser', s: 'Twice if you wore SPF' }, { t: 'Retinol', s: '3 nights a week', ev: 'Good evidence' }, { t: 'Moisturiser', s: 'Richer on dry patches' }],
  },
  sensitive: {
    morning: [{ t: 'Water rinse', s: 'No scrubbing' }, { t: 'Fragrance-free moisturiser', s: 'Short ingredient list' }, { t: 'Mineral SPF 30+', s: 'Zinc oxide', ev: 'Good evidence' }],
    night: [{ t: 'Gentle cleanser', s: 'Fragrance-free' }, { t: 'Azelaic acid', s: 'For redness', ev: 'Some evidence' }, { t: 'Barrier cream', s: 'Ceramides' }],
  },
};

export const PLAN_WEEKS = [
  { title: 'Sleep and water', sub: 'Lights out by 11 · 2 litres a day', img: IMG.bedroomDawn },
  { title: 'Skin routine', sub: 'Morning and night, 2 minutes each', img: IMG.cleanse },
  { title: 'Protein at every meal', sub: 'Easy bowls, oats and salmon', img: IMG.salmon },
  { title: 'Posture and neck', sub: '2-minute stretches, twice a day', img: IMG.neckStretch },
  { title: 'Confidence reps', sub: 'Small brave things, one a day', img: IMG.selfieWindow },
  { title: 'Lock it in', sub: 'Keep what worked, drop what did not', img: IMG.bowlHero },
];

export const FIRST_WINS = [
  { cat: 'Sleep', title: 'Lights out by 11', sub: 'Good sleep shows on your skin.', img: IMG.bedSunrise },
  { cat: 'Skin', title: '2-min skin routine', sub: 'Cleanse, moisturise, SPF.', img: IMG.cleanse },
  { cat: 'Food', title: 'A protein breakfast', sub: 'Overnight oats, made ahead.', img: IMG.oatsJar },
];

export const AREA_PLAN: Record<string, { t: string; s: string }[]> = {
  jaw: [{ t: 'Chin tucks', s: '2 min a day' }, { t: 'Less salt after 6 PM', s: 'Every day' }, { t: 'Gua sha', s: '3 min, 3 days' }],
  skin: [{ t: 'Morning: cleanse, SPF', s: '2 min' }, { t: 'Night: retinol', s: 'Mon, Wed, Fri' }],
  hair: [{ t: 'Barber: crop + low fade', s: 'Week 2' }, { t: 'Styling lesson', s: '4 min' }],
  brows: [{ t: 'Brush up, trim the strays', s: '2 min, once a week' }, { t: 'Beard line-up', s: 'Sundays' }],
  neck: [{ t: 'Neck reset', s: '2 min, twice a day' }, { t: 'Stand tall', s: '1 min a day' }],
  style: [{ t: 'Fit check: 3 outfits', s: 'Week 3' }, { t: 'Clear out what does not fit', s: '10 min' }],
};

export const WORK_ON = [
  { id: 'brows', t: 'Brows', s: 'Brush up and trim the strays', tag: 'Week 1', icon: 'eye' },
  { id: 'skin', t: 'Skin', s: 'Redness on the cheeks', tag: 'In Today', icon: 'drop' },
  { id: 'hair', t: 'Hair', s: 'A cut that suits your face shape', tag: 'Week 2', icon: 'scissors' },
  { id: 'jaw', t: 'Puffiness', s: 'Less salt at night, more water', tag: 'In Today', icon: 'glass' },
  { id: 'neck', t: 'Posture', s: 'Head forward when you look down', tag: 'In Today', icon: 'stand' },
  { id: 'style', t: 'Style', s: 'Fits that suit your frame', tag: 'Week 3', icon: 'spark' },
];

export const QUOTES = [
  'Small things, done daily, beat big plans done once.',
  "You don't need a new life. Just a better morning.",
  'Show up for two minutes. That is the whole trick.',
  'Rest, water, protein. Then everything else.',
];

// Simple local food table for "Type what you ate" and meal checks.
export type Food = { key: string[]; name: string; unit: string; protein: number; cal: number; veg?: number };
export const FOODS: Food[] = [
  { key: ['egg', 'eggs'], name: 'egg', unit: 'each', protein: 6, cal: 78 },
  { key: ['toast', 'bread'], name: 'slice toast', unit: 'slice', protein: 3, cal: 90 },
  { key: ['butter'], name: 'butter', unit: 'tsp', protein: 0, cal: 35 },
  { key: ['latte'], name: 'latte, small', unit: 'cup', protein: 6, cal: 120 },
  { key: ['coffee'], name: 'coffee', unit: 'cup', protein: 0, cal: 5 },
  { key: ['oats', 'oatmeal', 'porridge'], name: 'oats with milk', unit: 'bowl', protein: 14, cal: 330 },
  { key: ['yogurt', 'yoghurt'], name: 'Greek yogurt', unit: 'cup', protein: 17, cal: 150 },
  { key: ['banana'], name: 'banana', unit: 'each', protein: 1, cal: 105 },
  { key: ['apple'], name: 'apple', unit: 'each', protein: 0, cal: 95 },
  { key: ['berries', 'blueberries'], name: 'berries', unit: 'cup', protein: 1, cal: 85 },
  { key: ['chicken'], name: 'chicken breast', unit: 'palm', protein: 31, cal: 165 },
  { key: ['salmon', 'fish'], name: 'salmon', unit: 'fillet', protein: 25, cal: 280 },
  { key: ['beef', 'steak', 'mince'], name: 'beef', unit: 'palm', protein: 26, cal: 250 },
  { key: ['tofu'], name: 'tofu', unit: 'cup', protein: 20, cal: 180 },
  { key: ['rice'], name: 'rice', unit: 'cup', protein: 4, cal: 205 },
  { key: ['pasta', 'spaghetti', 'noodles'], name: 'pasta', unit: 'cup', protein: 8, cal: 220 },
  { key: ['salad', 'greens'], name: 'salad', unit: 'bowl', protein: 2, cal: 60, veg: 1 },
  { key: ['broccoli', 'veg', 'vegetables', 'veggies'], name: 'vegetables', unit: 'cup', protein: 3, cal: 55, veg: 1 },
  { key: ['avocado'], name: 'avocado', unit: 'half', protein: 2, cal: 120, veg: 1 },
  { key: ['cheese', 'parmesan'], name: 'cheese', unit: 'slice', protein: 7, cal: 110 },
  { key: ['milk'], name: 'milk', unit: 'cup', protein: 8, cal: 120 },
  { key: ['protein shake', 'shake', 'whey'], name: 'protein shake', unit: 'scoop', protein: 24, cal: 130 },
  { key: ['burger'], name: 'burger', unit: 'each', protein: 25, cal: 550 },
  { key: ['pizza'], name: 'pizza', unit: 'slice', protein: 12, cal: 285 },
  { key: ['burrito'], name: 'burrito bowl', unit: 'bowl', protein: 32, cal: 650, veg: 1 },
  { key: ['sandwich'], name: 'sandwich', unit: 'each', protein: 18, cal: 400 },
  { key: ['soup'], name: 'soup', unit: 'bowl', protein: 8, cal: 200, veg: 1 },
  { key: ['nuts', 'almonds'], name: 'nuts', unit: 'handful', protein: 6, cal: 170 },
  { key: ['beans', 'lentils'], name: 'beans', unit: 'cup', protein: 15, cal: 230, veg: 1 },
];

// Dishes to pick after snapping a meal photo (no photo recognition on the phone).
export const DISHES = [
  { name: 'Spaghetti bolognese', items: [{ n: 'Spaghetti', a: 1.5, u: 'cups', p: 12, c: 330 }, { n: 'Beef and tomato sauce', a: 0.75, u: 'cup', p: 20, c: 300 }, { n: 'Parmesan', a: 1, u: 'tbsp', p: 2, c: 22 }], veg: 1 },
  { name: 'Chicken rice bowl', items: [{ n: 'Chicken', a: 1, u: 'palm', p: 31, c: 165 }, { n: 'Rice', a: 1, u: 'cup', p: 4, c: 205 }, { n: 'Vegetables', a: 1, u: 'cup', p: 3, c: 55 }], veg: 1 },
  { name: 'Salmon and rice', items: [{ n: 'Salmon', a: 1, u: 'fillet', p: 25, c: 280 }, { n: 'Rice', a: 1, u: 'cup', p: 4, c: 205 }, { n: 'Broccoli', a: 1, u: 'cup', p: 3, c: 55 }], veg: 1 },
  { name: 'Overnight oats', items: [{ n: 'Oats with milk', a: 1, u: 'bowl', p: 14, c: 330 }, { n: 'Berries', a: 0.5, u: 'cup', p: 0.5, c: 42 }], veg: 0 },
  { name: 'Burger and fries', items: [{ n: 'Burger', a: 1, u: 'each', p: 25, c: 550 }, { n: 'Fries', a: 1, u: 'portion', p: 4, c: 365 }], veg: 0 },
  { name: 'Big salad', items: [{ n: 'Greens and veg', a: 2, u: 'cups', p: 4, c: 110 }, { n: 'Chicken', a: 1, u: 'palm', p: 31, c: 165 }, { n: 'Dressing', a: 1, u: 'tbsp', p: 0, c: 70 }], veg: 2 },
];

/** Photos are stored as file URIs, or as "sample:..." for the bundled sample pictures. */
export const photoSrc = (uri?: string): any => (!uri ? IMG.day1 : uri.startsWith('sample:') ? (uri === 'sample:spaghetti' ? IMG.spaghetti : IMG.day1) : { uri });
