const QUOTES = [
  { text: 'Success is the sum of small efforts, repeated day in and day out.', author: 'Robert Collier' },
  { text: 'The secret of getting ahead is getting started.', author: 'Mark Twain' },
  { text: 'Believe you can and you are halfway there.', author: 'Theodore Roosevelt' },
  { text: 'Every morning brings new potential, but only if you make the most of it.', author: 'Unknown' },
  { text: 'Dream big, start small, act now.', author: 'Robin Sharma' },
  { text: 'Your future is created by what you do today, not tomorrow.', author: 'Robert Kiyosaki' },
  { text: 'Discipline is the bridge between goals and accomplishment.', author: 'Jim Rohn' },
  { text: 'Great things never come from comfort zones.', author: 'Unknown' },
  { text: 'Push yourself, because no one else is going to do it for you.', author: 'Unknown' },
  { text: 'Stay focused, go after your dreams, and keep moving toward your goals.', author: 'LL Cool J' },
  { text: 'Hard work beats talent when talent does not work hard.', author: 'Tim Notke' },
  { text: 'Do something today that your future self will thank you for.', author: 'Sean Patrick Flanery' },
  { text: 'Little by little, a little becomes a lot.', author: 'Tanzanian Proverb' },
  { text: 'The only way to do great work is to love what you do.', author: 'Steve Jobs' },
  { text: 'Opportunities do not happen. You create them.', author: 'Chris Grosser' },
  { text: 'It always seems impossible until it is done.', author: 'Nelson Mandela' },
  { text: 'Don’t watch the clock; do what it does. Keep going.', author: 'Sam Levenson' },
  { text: 'Action is the foundational key to all success.', author: 'Pablo Picasso' },
  { text: 'Start where you are. Use what you have. Do what you can.', author: 'Arthur Ashe' },
  { text: 'Strive for progress, not perfection.', author: 'Unknown' },
  { text: 'A journey of a thousand miles begins with a single step.', author: 'Lao Tzu' },
  { text: 'Focus on being productive instead of busy.', author: 'Tim Ferriss' },
  { text: 'Consistency is what transforms average into excellence.', author: 'Unknown' },
  { text: 'Work hard in silence, let your success be your noise.', author: 'Frank Ocean' },
  { text: 'You do not have to be great to start, but you have to start to be great.', author: 'Zig Ziglar' },
  { text: 'The harder you work for something, the greater you will feel when you achieve it.', author: 'Unknown' },
  { text: 'Wake up with determination. Go to bed with satisfaction.', author: 'Unknown' },
  { text: 'Small daily improvements over time lead to stunning results.', author: 'Robin Sharma' },
  { text: 'Your only limit is your mind.', author: 'Unknown' },
  { text: 'Make each day your masterpiece.', author: 'John Wooden' },
  { text: 'Never stop learning, because life never stops teaching.', author: 'Unknown' },
  { text: 'Courage is one step ahead of fear.', author: 'Coleman Young' },
];

const getDayOfYear = (date = new Date()) => {
  const start = new Date(date.getFullYear(), 0, 0);
  const diff = date - start;
  const oneDay = 1000 * 60 * 60 * 24;
  return Math.floor(diff / oneDay);
};

const getQuoteOfTheDay = (date = new Date()) => {
  const dayOfYear = getDayOfYear(date);
  const index = dayOfYear % QUOTES.length;
  return {
    dayOfYear,
    ...QUOTES[index],
  };
};

module.exports = { QUOTES, getQuoteOfTheDay };
