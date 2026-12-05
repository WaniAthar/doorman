/// Hand-written calibration cards: (app, title, body).
/// Several apps appear twice, once with something likely wanted and once with
/// noise, so the persona has to learn the reason, not the app. Pairs are spread
/// out so they never sit next to each other.
const onboardingSamples = [
  ('Swiggy', 'Hurry! Offer ends soon', 'Biryani for ₹200, was ₹220'),
  ('Amazon', 'Your package was delivered', 'Left at the front door'),
  ('Instagram', 'rahul_k liked your photo', ''),
  (
    'Slack',
    'Ankit mentioned you in #release',
    'Can you approve the build before 6?',
  ),
  ('Myntra', 'The big fashion sale is LIVE', 'Up to 80% off on 10,000+ brands'),
  ('Uber', 'Your driver is arriving', 'White Swift, 2 min away'),
  (
    'LinkedIn',
    'You appeared in 12 searches this week',
    'See who is looking at your profile',
  ),
  (
    'YouTube',
    'New upload from a channel you follow',
    '10 tips for faster Flutter builds',
  ),
  ('Swiggy', 'Your order is on the way', 'Ravi is 5 min away with your order'),
  ('Ludo King', 'Your free spin is ready', 'Spin now to win coins'),
  (
    'Flipkart',
    'Price drop on a saved item',
    'Headphones now ₹1,299, was ₹2,999',
  ),
  ('Instagram', 'priya.s sent you a message', 'Are you coming tonight?'),
  (
    'Inshorts',
    'Heavy rain alert for Bengaluru',
    'Orange alert until 9 pm, expect waterlogging',
  ),
  ('Amazon', 'Deal of the Day', 'Up to 60% off on kitchen appliances'),
  (
    'LinkedIn',
    'New message from a recruiter',
    'Hi, are you open to a Flutter role in Bengaluru?',
  ),
  ('Google Calendar', 'Standup in 10 minutes', 'Daily sync · Meet link inside'),
];
