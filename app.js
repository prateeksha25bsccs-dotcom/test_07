/* StrengthSpotter Web App - complete client-side application */
const App = (() => {
  'use strict';

  // ===================== DATA =====================
  const STRENGTHS = [
    { id:'creativity', name:'Creativity', virtue:'Wisdom', icon:'??', desc:'You find original and useful ways to solve problems and express ideas.', use:'Use it to brainstorm new study methods or design fresh solutions at work.', tips:['Try a new approach to a routine task.','Combine two ideas to create something original.','Set aside 10 minutes for free brainstorming.'] },
    { id:'curiosity', name:'Curiosity', virtue:'Wisdom', icon:'??', desc:'You are eager to explore, ask questions, and learn how things work.', use:'Ask "why" and "how" questions in class or meetings to deepen understanding.', tips:['Ask one thoughtful question today.','Explore a topic outside your comfort zone.','Follow up on something you do not understand.'] },
    { id:'judgment', name:'Judgment', virtue:'Wisdom', icon:'??', desc:'You think things through, examine evidence, and see different perspectives.', use:'Weigh options before making study or work decisions.', tips:['List pros and cons before deciding.','Check evidence before accepting a claim.','Consider the opposite viewpoint.'] },
    { id:'love_of_learning', name:'Love of Learning', virtue:'Wisdom', icon:'??', desc:'You enjoy building knowledge and mastering new skills.', use:'Turn challenges into learning opportunities in school and at work.', tips:['Learn one new concept today.','Teach someone what you learned.','Set a small weekly learning goal.'] },
    { id:'perspective', name:'Perspective', virtue:'Wisdom', icon:'??', desc:'You see the bigger picture and offer wise, grounded advice.', use:'Help teammates step back and see what really matters.', tips:['Pause before reacting and look at the big picture.','Share advice when asked.','Reflect on what this situation means long-term.'] },
    { id:'bravery', name:'Bravery', virtue:'Courage', icon:'??', desc:'You face challenges, speak up, and act even when it feels difficult.', use:'Ask questions, share ideas, or take on a challenge you have been avoiding.', tips:['Do one thing that feels slightly uncomfortable.','Speak up for something important.','Take the first small step on a hard task.'] },
    { id:'perseverance', name:'Perseverance', virtue:'Courage', icon:'??', desc:'You keep going through obstacles and finish what you start.', use:'Break big goals into steps and stay consistent with study or work tasks.', tips:['Finish one task before starting another.','Break a big task into 3 small steps.','Remind yourself why the goal matters.'] },
    { id:'honesty', name:'Honesty', virtue:'Courage', icon:'??', desc:'You are truthful, authentic, and take responsibility for your actions.', use:'Build trust by being clear, genuine, and accountable.', tips:['Give a sincere compliment or feedback.','Admit a mistake and focus on the fix.','Align your actions with your values today.'] },
    { id:'zest', name:'Zest', virtue:'Courage', icon:'?', desc:'You bring energy, enthusiasm, and motivation to what you do.', use:'Start tasks with energy and lift the mood of people around you.', tips:['Begin your day with a positive intention.','Bring energy to one routine task.','Take a short movement break to recharge.'] },
    { id:'love', name:'Love', virtue:'Humanity', icon:'??', desc:'You value close relationships and give and receive warmth and care.', use:'Support friends, classmates, or colleagues through genuine connection.', tips:['Check in on someone you care about.','Express appreciation to a friend or teammate.','Be fully present in a conversation.'] },
    { id:'kindness', name:'Kindness', virtue:'Humanity', icon:'??', desc:'You are generous, caring, and happy to help others.', use:'Offer help, encouragement, or a small act of support.', tips:['Do one small helpful act today.','Offer encouragement to someone struggling.','Practice patience in a stressful moment.'] },
    { id:'social_intelligence', name:'Social Intelligence', virtue:'Humanity', icon:'??', desc:'You understand people’s feelings and respond with awareness and empathy.', use:'Read the room, listen well, and adapt how you communicate.', tips:['Listen without interrupting.','Notice someone\'s mood and respond kindly.','Ask how someone is really doing.'] },
    { id:'teamwork', name:'Teamwork', virtue:'Justice', icon:'??', desc:'You work well with others and contribute to group success.', use:'Collaborate, share responsibility, and support group goals.', tips:['Offer to help a teammate.','Celebrate a group win.','Do your part reliably in a shared task.'] },
    { id:'fairness', name:'Fairness', virtue:'Justice', icon:'??', desc:'You treat people equally and make decisions without bias.', use:'Make sure everyone gets a voice and decisions are balanced.', tips:['Include someone who is left out.','Make a decision based on facts, not favoritism.','Listen to all sides before judging.'] },
    { id:'leadership', name:'Leadership', virtue:'Justice', icon:'??', desc:'You guide, motivate, and organize others toward a positive goal.', use:'Take initiative in group projects and encourage others to do their best.', tips:['Clarify a goal for your group.','Encourage someone\'s contribution.','Lead by example with one positive action.'] },
    { id:'forgiveness', name:'Forgiveness', virtue:'Temperance', icon:'???', desc:'You let go of resentment and give people a chance to grow.', use:'Release grudges and focus on solutions instead of blame.', tips:['Let go of a small irritation.','Give someone the benefit of the doubt.','Forgive yourself for a minor mistake.'] },
    { id:'humility', name:'Humility', virtue:'Temperance', icon:'??', desc:'You stay modest, open to feedback, and aware you can always learn.', use:'Accept feedback gracefully and value others’ contributions.', tips:['Ask for feedback and listen openly.','Acknowledge someone else\'s good idea.','Notice one thing you can improve.'] },
    { id:'prudence', name:'Prudence', virtue:'Temperance', icon:'??', desc:'You plan carefully and think about consequences before acting.', use:'Make thoughtful choices about time, study, and work priorities.', tips:['Plan tomorrow\'s top 3 tasks.','Pause before making an impulsive choice.','Think about long-term impact.'] },
    { id:'self_regulation', name:'Self-Regulation', virtue:'Temperance', icon:'??', desc:'You manage your emotions, impulses, and habits with discipline.', use:'Stay focused, manage distractions, and follow through on commitments.', tips:['Remove one distraction for 30 minutes.','Take a breath before reacting.','Stick to one small healthy habit today.'] },
    { id:'appreciation_of_beauty', name:'Appreciation of Beauty', virtue:'Transcendence', icon:'??', desc:'You notice and appreciate beauty, excellence, and inspiring moments.', use:'Find inspiration in nature, art, good work, or everyday moments.', tips:['Pause to notice something beautiful today.','Appreciate a well-done piece of work.','Take a mindful moment outdoors.'] },
    { id:'gratitude', name:'Gratitude', virtue:'Transcendence', icon:'??', desc:'You notice and appreciate the good things in life.', use:'Boost mood and relationships by expressing thanks.', tips:['Write down 3 things you are grateful for.','Thank someone specifically.','Notice a small good moment today.'] },
    { id:'hope', name:'Hope', virtue:'Transcendence', icon:'??', desc:'You expect good things in the future and work to make them happen.', use:'Stay motivated during challenges by focusing on possibilities.', tips:['Set one hopeful goal for this week.','Remind yourself of a past success.','Reframe a setback as a learning step.'] },
    { id:'humor', name:'Humor', virtue:'Transcendence', icon:'??', desc:'You bring lightness, laughter, and playfulness to life.', use:'Reduce stress and connect with others through healthy humor.', tips:['Share a smile or light moment with someone.','Don\'t take a small mistake too seriously.','Find something to laugh about today.'] },
    { id:'spirituality', name:'Spirituality', virtue:'Transcendence', icon:'?', desc:'You find meaning and purpose through beliefs, values, or connection to something bigger.', use:'Stay grounded by connecting actions to your values and purpose.', tips:['Reflect on what gives your life meaning.','Do one action aligned with your values.','Take a quiet moment to feel grounded.'] }
  ];

  const QUIZ_QUESTIONS = [
    { q:"When facing a difficult problem, what do you usually do first?", options:[
      {t:"Come up with several creative solutions.", s:"creativity"},
      {t:"Ask questions and gather more information.", s:"curiosity"},
      {t:"Make a step-by-step plan before acting.", s:"prudence"},
      {t:"Stay hopeful and believe I can find a way.", s:"hope"}
    ]},
    { q:"In a group project, which role feels most natural to you?", options:[
      {t:"Organizing the team and keeping everyone on track.", s:"leadership"},
      {t:"Supporting teammates and making sure everyone feels included.", s:"teamwork"},
      {t:"Checking details and making fair decisions.", s:"fairness"},
      {t:"Bringing energy and motivating the group.", s:"zest"}
    ]},
    { q:"A friend is having a bad day. What are you most likely to do?", options:[
      {t:"Listen carefully and understand how they feel.", s:"social_intelligence"},
      {t:"Offer kind words and practical help.", s:"kindness"},
      {t:"Spend quality time and show you care.", s:"love"},
      {t:"Cheer them up with light humor.", s:"humor"}
    ]},
    { q:"When you make a mistake, how do you usually respond?", options:[
      {t:"Admit it honestly and take responsibility.", s:"honesty"},
      {t:"Learn from it and keep trying.", s:"perseverance"},
      {t:"Forgive myself and move forward.", s:"forgiveness"},
      {t:"Reflect on what it taught me.", s:"perspective"}
    ]},
    { q:"What gives you the most satisfaction in study or work?", options:[
      {t:"Learning something new and interesting.", s:"love_of_learning"},
      {t:"Finishing a challenging task.", s:"perseverance"},
      {t:"Creating something original.", s:"creativity"},
      {t:"Helping others succeed.", s:"kindness"}
    ]},
    { q:"When plans suddenly change, you tend to...", options:[
      {t:"Stay calm and adapt thoughtfully.", s:"self_regulation"},
      {t:"Look for the positive opportunity in the change.", s:"hope"},
      {t:"Think carefully about the best next move.", s:"judgment"},
      {t:"Take initiative to guide others through it.", s:"leadership"}
    ]},
    { q:"Which compliment would mean the most to you?", options:[
      {t:"\"You are so trustworthy and genuine.\"", s:"honesty"},
      {t:"\"You always bring great energy.\"", s:"zest"},
      {t:"\"You give the best advice.\"", s:"perspective"},
      {t:"\"You make people feel valued.\"", s:"love"}
    ]},
    { q:"When learning something new, you prefer to...", options:[
      {t:"Explore deeply and follow your curiosity.", s:"curiosity"},
      {t:"Practice until you master it.", s:"perseverance"},
      {t:"Understand the big picture and meaning.", s:"spirituality"},
      {t:"Look at evidence and think critically.", s:"judgment"}
    ]},
    { q:"How do you handle a disagreement with someone?", options:[
      {t:"Listen to their side and stay fair.", s:"fairness"},
      {t:"Try to understand their feelings.", s:"social_intelligence"},
      {t:"Stay calm and control my reaction.", s:"self_regulation"},
      {t:"Let it go and avoid holding a grudge.", s:"forgiveness"}
    ]},
    { q:"What motivates you most during a hard week?", options:[
      {t:"Believing things will get better.", s:"hope"},
      {t:"Remembering what I am grateful for.", s:"gratitude"},
      {t:"Connecting to my purpose or values.", s:"spirituality"},
      {t:"Finding moments of joy and laughter.", s:"humor"}
    ]},
    { q:"When you see someone being treated unfairly, you...", options:[
      {t:"Speak up even if it's uncomfortable.", s:"bravery"},
      {t:"Stand up for equal treatment.", s:"fairness"},
      {t:"Support the person who was hurt.", s:"kindness"},
      {t:"Bring people together to solve it.", s:"leadership"}
    ]},
    { q:"Which activity sounds most enjoyable to you?", options:[
      {t:"Visiting a beautiful place or enjoying art/music.", s:"appreciation_of_beauty"},
      {t:"Learning a fascinating new skill.", s:"love_of_learning"},
      {t:"Spending meaningful time with loved ones.", s:"love"},
      {t:"Working on a creative project.", s:"creativity"}
    ]},
    { q:"When working on a long-term goal, you usually...", options:[
      {t:"Make a realistic plan and stick to it.", s:"prudence"},
      {t:"Keep pushing even when it gets tough.", s:"perseverance"},
      {t:"Stay disciplined and avoid distractions.", s:"self_regulation"},
      {t:"Stay excited and energized about the goal.", s:"zest"}
    ]},
    { q:"People often come to you because you...", options:[
      {t:"Give thoughtful, wise perspective.", s:"perspective"},
      {t:"Are reliable and honest.", s:"honesty"},
      {t:"Understand emotions and social situations.", s:"social_intelligence"},
      {t:"Are humble and open to listening.", s:"humility"}
    ]},
    { q:"When you succeed at something, you usually...", options:[
      {t:"Feel grateful for the support you received.", s:"gratitude"},
      {t:"Share the credit with your team.", s:"teamwork"},
      {t:"Look for the next challenge to tackle.", s:"bravery"},
      {t:"Stay humble and keep learning.", s:"humility"}
    ]},
    { q:"In a stressful situation, your strength is to...", options:[
      {t:"Keep emotions under control.", s:"self_regulation"},
      {t:"Use humor to lighten the mood.", s:"humor"},
      {t:"Think carefully before reacting.", s:"prudence"},
      {t:"Find meaning and stay grounded.", s:"spirituality"}
    ]},
    { q:"Which statement feels most true about you?", options:[
      {t:"I love discovering new ideas and experiences.", s:"curiosity"},
      {t:"I notice beauty and excellence around me.", s:"appreciation_of_beauty"},
      {t:"I care deeply about treating people fairly.", s:"fairness"},
      {t:"I enjoy bringing people together.", s:"teamwork"}
    ]},
    { q:"When someone gives you feedback, you...", options:[
      {t:"Appreciate it and use it to grow.", s:"humility"},
      {t:"Consider it carefully before deciding.", s:"judgment"},
      {t:"Thank them for their honesty.", s:"gratitude"},
      {t:"Reflect on how it fits the bigger picture.", s:"perspective"}
    ]},
    { q:"What kind of person do you want to be known as?", options:[
      {t:"Someone brave who does the right thing.", s:"bravery"},
      {t:"Someone kind who makes life better for others.", s:"kindness"},
      {t:"Someone inspiring who leads with purpose.", s:"leadership"},
      {t:"Someone joyful who brings positive energy.", s:"zest"}
    ]},
    { q:"At the end of a good day, you are most likely to feel happy because you...", options:[
      {t:"Learned or discovered something meaningful.", s:"love_of_learning"},
      {t:"Connected deeply with someone.", s:"love"},
      {t:"Made progress toward an important goal.", s:"hope"},
      {t:"Noticed something beautiful or inspiring.", s:"appreciation_of_beauty"}
    ]}
  ];
  const TIPS = [
    "Name one strength you used today — awareness is the first step to growth.",
    "Small actions repeated daily build lasting character strengths.",
    "Use one of your top strengths in a new way this week.",
    "Gratitude can boost mood: notice three good things right now.",
    "Your strengths are tools — choose the right one for the situation.",
    "Progress matters more than perfection. Celebrate small wins.",
    "When stressed, pause and ask: which strength can help me here?",
    "Strengths grow when you practice them intentionally.",
    "A kind word can change someone's whole day — including yours.",
    "Hope grows when you take one small step toward a goal."
  ];

  const STORAGE_KEY = 'ss_users_v1';
  const SESSION_KEY = 'ss_session_v1';
  const CONTACT_KEY = 'ss_contacts_v1';

  // ===================== STATE =====================
  let state = {
    user: null, // current logged in user object
    page: 'welcome',
    authTab: 'login',
    strengthFilter: 'all',
    quiz: { index: 0, answers: Array(QUIZ_QUESTIONS.length).fill(null), finished: false },
    activityTab: 'study',
    selectedMood: null,
    chartCache: {}
  };

  // ===================== STORAGE HELPERS =====================
  function loadUsers() {
    try { return JSON.parse(localStorage.getItem(STORAGE_KEY)) || []; } catch { return []; }
  }
  function saveUsers(users) { localStorage.setItem(STORAGE_KEY, JSON.stringify(users)); }
  function getSessionEmail() { return localStorage.getItem(SESSION_KEY) || ''; }
  function setSession(email) { localStorage.setItem(SESSION_KEY, email); }
  function clearSession() { localStorage.removeItem(SESSION_KEY); }
  function loadContacts() { try { return JSON.parse(localStorage.getItem(CONTACT_KEY)) || []; } catch { return []; } }
  function saveContacts(list) { localStorage.setItem(CONTACT_KEY, JSON.stringify(list)); }

  function uid() { return 'id_' + Date.now().toString(36) + '_' + Math.random().toString(36).slice(2,8); }
  function todayKey() {
    const d = new Date(); return d.getFullYear() + '-' + String(d.getMonth()+1).padStart(2,'0') + '-' + String(d.getDate()).padStart(2,'0');
  }
  function niceDate(iso) {
    const d = iso ? new Date(iso) : new Date();
    return d.toLocaleDateString(undefined, { weekday:'short', year:'numeric', month:'short', day:'numeric' });
  }
  function shortDate(iso) {
    const d = iso ? new Date(iso) : new Date();
    return d.toLocaleDateString(undefined, { year:'numeric', month:'short', day:'numeric' });
  }
  function escapeHtml(str) {
    return String(str ?? '').replace(/[&<>"']/g, m => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m]));
  }
  function getStrength(id) { return STRENGTHS.find(s => s.id === id); }
  function getStrengthName(id) { return getStrength(id)?.name || id; }

  function defaultUser(name, email, password) {
    return {
      id: uid(), name: name.trim(), email: email.trim().toLowerCase(), password,
      bio: '', goal: 3, createdAt: new Date().toISOString(),
      quizResults: [], // {date, scores: {id: num}, top5: [id,...]}
      activities: {}, // dateKey: { activityId: true }
      reflections: [], // {id,date,strength,used,win,next,mood}
      activeDays: {} // dateKey: true
    };
  }

  function currentUser() { return state.user; }
  function persistUser() {
    if (!state.user) return;
    const users = loadUsers();
    const idx = users.findIndex(u => u.email === state.user.email);
    if (idx >= 0) users[idx] = state.user; else users.push(state.user);
    saveUsers(users);
  }
  function markActiveDay() {
    if (!state.user) return;
    state.user.activeDays = state.user.activeDays || {};
    state.user.activeDays[todayKey()] = true;
    persistUser();
  }

  // ===================== AUTH =====================
  function showError(id, msg) {
    const el = document.getElementById(id);
    if (!el) return;
    el.textContent = msg;
    el.classList.toggle('show', !!msg);
  }
  function showSuccess(id, msg) {
    const el = document.getElementById(id);
    if (!el) return;
    el.textContent = msg;
    el.classList.toggle('show', !!msg);
  }
  function validEmail(email) { return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email); }
  function validPassword(pw) { return pw.length >= 8 && /[A-Za-z]/.test(pw) && /\d/.test(pw); }

  function switchAuthTab(tab) {
    state.authTab = tab;
    document.getElementById('tabLogin').classList.toggle('active', tab === 'login');
    document.getElementById('tabRegister').classList.toggle('active', tab === 'register');
    document.getElementById('loginForm').classList.toggle('hidden', tab !== 'login');
    document.getElementById('registerForm').classList.toggle('hidden', tab !== 'register');
    showError('loginError',''); showError('registerError','');
  }

  function register(e) {
    e.preventDefault();
    const name = document.getElementById('regName').value.trim();
    const email = document.getElementById('regEmail').value.trim().toLowerCase();
    const pw = document.getElementById('regPassword').value;
    const confirm = document.getElementById('regConfirm').value;
    showError('registerError','');

    if (name.length < 2) return showError('registerError','Please enter your full name (at least 2 characters).');
    if (!validEmail(email)) return showError('registerError','Please enter a valid email address.');
    if (!validPassword(pw)) return showError('registerError','Password must be at least 8 characters and include a letter and a number.');
    if (pw !== confirm) return showError('registerError','Passwords do not match.');

    const users = loadUsers();
    if (users.find(u => u.email === email)) return showError('registerError','An account with this email already exists. Please sign in.');

    const user = defaultUser(name, email, pw);
    users.push(user);
    saveUsers(users);
    setSession(email);
    state.user = user;
    document.getElementById('registerForm').reset();
    markActiveDay();
    syncAuthUI();
    toast('Account created! Welcome to StrengthSpotter.', 'success');
    const dest = state.pendingPage || 'dashboard'; state.pendingPage = null;
    navigate(dest);
  }

  function login(e) {
    e.preventDefault();
    const email = document.getElementById('loginEmail').value.trim().toLowerCase();
    const pw = document.getElementById('loginPassword').value;
    showError('loginError','');
    if (!validEmail(email)) return showError('loginError','Please enter a valid email address.');
    if (!pw) return showError('loginError','Please enter your password.');

    const users = loadUsers();
    const user = users.find(u => u.email === email);
    if (!user || user.password !== pw) return showError('loginError','Incorrect email or password. Please try again.');

    state.user = user;
    setSession(email);
    document.getElementById('loginForm').reset();
    markActiveDay();
    syncAuthUI();
    toast('Welcome back, ' + user.name.split(' ')[0] + '!', 'success');
    const dest = state.pendingPage || 'dashboard'; state.pendingPage = null;
    navigate(dest);
  }

  function logout() {
    clearSession();
    state.user = null;
    syncAuthUI();
    toast('You have been logged out.');
    navigate('welcome');
    closeSidebar();
  }

  function loadSession() {
    const email = getSessionEmail();
    if (!email) return;
    const users = loadUsers();
    const user = users.find(u => u.email === email);
    if (user) { state.user = user; markActiveDay(); }
    else clearSession();
  }
  function syncAuthUI() {
    const loggedIn = !!state.user;
    document.querySelectorAll('.auth-only').forEach(el => el.classList.toggle('hidden', !loggedIn));
    document.querySelectorAll('.guest-only').forEach(el => el.classList.toggle('hidden', loggedIn));
    const name = state.user ? state.user.name : '';
    const email = state.user ? state.user.email : '';
    const initial = name ? name.trim().charAt(0).toUpperCase() : 'U';
    document.getElementById('sidebarUser').classList.toggle('hidden', !loggedIn);
    document.getElementById('sidebarUserName').textContent = name || 'User';
    document.getElementById('sidebarUserEmail').textContent = email;
    document.getElementById('sidebarAvatar').textContent = initial;
    document.getElementById('topbarAvatar').textContent = initial;
    document.getElementById('dashName').textContent = name ? name.split(' ')[0] : 'Friend';
  }

  // ===================== NAVIGATION =====================
  const PAGE_TITLES = {
    welcome:'Welcome', auth:'Sign in', dashboard:'Dashboard', quiz:'Strength Quiz', results:'My Results',
    strengths:'All Strengths', daily:'Daily Activities', progress:'Progress', reflection:'Weekly Reflection',
    profile:'Profile', about:'About', help:'Help', contact:'Contact & Feedback'
  };
  const PROTECTED = new Set(['dashboard','quiz','results','daily','progress','reflection','profile']);

  function navigate(page) {
    if (PROTECTED.has(page) && !state.user) {
      state.pendingPage = page;
      toast('Please sign in to access this page.');
      page = 'auth';
    }
    state.page = page;
    document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
    const target = document.getElementById('page-' + page);
    if (target) target.classList.add('active');
    else document.getElementById('page-welcome').classList.add('active');

    document.querySelectorAll('.nav-link[data-page]').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.page === page);
    });
    document.getElementById('topbarTitle').textContent = PAGE_TITLES[page] || 'StrengthSpotter';
    closeSidebar();
    window.scrollTo({top:0, behavior:'smooth'});
    renderPage(page);
  }

  function handleGetStarted() {
    if (state.user) navigate('quiz');
    else { state.pendingPage = 'quiz'; navigate('auth'); switchAuthTab('register'); }
  }

  function toggleMenu() {
    document.getElementById('sidebar').classList.toggle('open');
    document.getElementById('sidebarOverlay').classList.toggle('show');
  }
  function closeSidebar() {
    document.getElementById('sidebar').classList.remove('open');
    document.getElementById('sidebarOverlay').classList.remove('show');
  }
  document.addEventListener('click', (e) => {
    if (e.target.id === 'sidebarOverlay') closeSidebar();
  });

  // ===================== RENDER DISPATCH =====================
  function renderPage(page) {
    if (page === 'dashboard') renderDashboard();
    if (page === 'quiz') renderQuiz();
    if (page === 'results') renderResults();
    if (page === 'strengths') renderStrengthsLibrary();
    if (page === 'daily') renderDaily();
    if (page === 'progress') renderProgress();
    if (page === 'reflection') renderReflection();
    if (page === 'profile') renderProfile();
    if (page === 'contact') renderContact();
  }

  // ===================== QUIZ =====================
  function getQuiz() { return state.quiz; }
  function renderQuiz() {
    const quiz = getQuiz();
    const total = QUIZ_QUESTIONS.length;
    if (quiz.index >= total) quiz.index = total - 1;
    if (quiz.index < 0) quiz.index = 0;
    document.getElementById('quizTotal').textContent = total;
    document.getElementById('quizCurrent').textContent = quiz.index + 1;
    const answered = quiz.answers.filter(a => a !== null).length;
    const pct = Math.round((answered / total) * 100);
    document.getElementById('quizPercent').textContent = pct + '%';
    document.getElementById('quizProgressBar').style.width = Math.max(5, ( (quiz.index+1) / total) * 100) + '%';

    const q = QUIZ_QUESTIONS[quiz.index];
    const selected = quiz.answers[quiz.index];
    const body = document.getElementById('quizBody');
    body.innerHTML = `
      <div class="quiz-q-meta muted small" style="margin-bottom:8px;font-weight:700;color:var(--purple);">Question ${quiz.index + 1}</div>
      <h3 class="quiz-question">${escapeHtml(q.q)}</h3>
      <p class="quiz-hint">Select the option that feels most like you.</p>
      <div class="options">
        ${q.options.map((opt, i) => `
          <label class="option ${selected === i ? 'selected' : ''}">
            <input type="radio" name="quizOption" value="${i}" ${selected === i ? 'checked' : ''} onchange="App.selectQuizOption(${i})" />
            <div class="option-text">${escapeHtml(opt.t)}</div>
          </label>
        `).join('')}
      </div>`;

    document.getElementById('quizPrevBtn').disabled = quiz.index === 0;
    document.getElementById('quizPrevBtn').style.opacity = quiz.index === 0 ? '.5' : '1';
    const nextBtn = document.getElementById('quizNextBtn');
    nextBtn.textContent = quiz.index === total - 1 ? 'See my results' : 'Next';
    renderQuizMiniMap();
  }

  function renderQuizMiniMap() {
    const quiz = getQuiz();
    const map = document.getElementById('quizMiniMap');
    map.innerHTML = QUIZ_QUESTIONS.map((_, i) => {
      const cls = ['q-dot'];
      if (i === quiz.index) cls.push('current');
      if (quiz.answers[i] !== null) cls.push('answered');
      return `<button type="button" class="${cls.join(' ')}" onclick="App.quizGoTo(${i})" aria-label="Question ${i+1}">${i+1}</button>`;
    }).join('');
  }

  function selectQuizOption(optionIndex) {
    state.quiz.answers[state.quiz.index] = optionIndex;
    renderQuiz();
  }
  function quizNext() {
    const quiz = state.quiz;
    if (quiz.answers[quiz.index] === null) { toast('Please select an answer to continue.', 'error'); return; }
    if (quiz.index < QUIZ_QUESTIONS.length - 1) {
      quiz.index++;
      renderQuiz();
    } else {
      finishQuiz();
    }
  }
  function quizPrev() { if (state.quiz.index > 0) { state.quiz.index--; renderQuiz(); } }
  function quizGoTo(i) { state.quiz.index = i; renderQuiz(); }

  function finishQuiz() {
    const quiz = state.quiz;
    const unanswered = quiz.answers.findIndex(a => a === null);
    if (unanswered !== -1) {
      toast('Please answer question ' + (unanswered + 1) + ' before finishing.', 'error');
      quiz.index = unanswered; renderQuiz(); return;
    }
    const scores = {};
    STRENGTHS.forEach(s => scores[s.id] = 0);
    quiz.answers.forEach((ansIdx, qIdx) => {
      const opt = QUIZ_QUESTIONS[qIdx].options[ansIdx];
      if (opt && scores[opt.s] !== undefined) scores[opt.s] += 1;
    });
    // Add small baseline so chart isn't empty-looking; scoring is based on selections.
    const ranked = Object.entries(scores).sort((a,b) => b[1]-a[1] || a[0].localeCompare(b[0]));
    const top5 = ranked.slice(0,5).map(([id]) => id);
    const result = { date: new Date().toISOString(), scores, top5 };
    if (!state.user) { toast('Please sign in to save results.', 'error'); navigate('auth'); return; }
    state.user.quizResults = state.user.quizResults || [];
    state.user.quizResults.push(result);
    markActiveDay();
    persistUser();
    quiz.finished = true;
    toast('Quiz completed! Here are your Top 5 strengths.', 'success');
    navigate('results');
  }

  function confirmRestartQuiz() {
    const doRestart = () => {
      state.quiz = { index: 0, answers: Array(QUIZ_QUESTIONS.length).fill(null), finished: false };
      toast('Quiz restarted. Answer honestly for best results.');
      navigate('quiz');
    };
    if (state.quiz.answers.some(a => a !== null) && !state.quiz.finished) {
      showModal('Restart quiz?', 'Your current answers will be cleared. This cannot be undone.', doRestart);
    } else {
      doRestart();
    }
  }
  // ===================== RESULTS =====================
  function latestResult() {
    if (!state.user || !state.user.quizResults || state.user.quizResults.length === 0) return null;
    return state.user.quizResults[state.user.quizResults.length - 1];
  }

  function renderResults() {
    const res = latestResult();
    const empty = document.getElementById('resultsEmpty');
    const content = document.getElementById('resultsContent');
    if (!res) { empty.classList.remove('hidden'); content.classList.add('hidden'); return; }
    empty.classList.add('hidden'); content.classList.remove('hidden');
    document.getElementById('resultsSubtitle').textContent = 'Based on your latest quiz assessment (' + shortDate(res.date) + ').';

    const maxScore = Math.max(1, ...Object.values(res.scores));
    const top5Cards = document.getElementById('top5Cards');
    top5Cards.innerHTML = res.top5.map((id, idx) => {
      const s = getStrength(id); if (!s) return '';
      const score = res.scores[id] || 0;
      return `
        <div class="result-card ${idx === 0 ? 'rank-1' : ''}">
          <div class="result-rank">#${idx+1} TOP</div>
          <div class="result-icon">${s.icon}</div>
          <h3 class="result-name">${escapeHtml(s.name)}</h3>
          <div class="result-virtue">${escapeHtml(s.virtue)}</div>
          <p class="result-desc">${escapeHtml(s.desc)}</p>
          <div class="result-score">Score: ${score} / ${maxScore}</div>
        </div>`;
    }).join('');

    // insights
    const insights = document.getElementById('resultsInsights');
    const top1 = getStrength(res.top5[0]);
    const top2 = getStrength(res.top5[1]);
    const top3 = getStrength(res.top5[2]);
    insights.innerHTML = `
      <div class="insight"><strong>Your signature strength: ${escapeHtml(top1?.name || '')}</strong><p>${escapeHtml(top1?.desc || '')} Use this strength intentionally in your daily study and work.</p></div>
      <div class="insight"><strong>How to use your Top 5</strong><p>Your top strengths are ${res.top5.map(getStrengthName).map(escapeHtml).join(', ')}. Try using at least one of these each day in a small, practical action.</p></div>
      <div class="insight"><strong>Growth opportunity</strong><p>${escapeHtml(top2?.name || 'Your second strength')} and ${escapeHtml(top3?.name || 'third strength')} can support you when challenges feel difficult. Pair them with your signature strength for best results.</p></div>`;

    // suggestions
    const sugg = document.getElementById('resultsSuggestions');
    const suggestions = [];
    res.top5.slice(0,4).forEach(id => { const s = getStrength(id); if (s) suggestions.push(`${s.name}: ${s.tips[0]}`); });
    suggestions.push('Choose one strength this week and practice it in both study and work.');
    sugg.innerHTML = suggestions.map(t => `<div class="suggestion"><span class="dot"></span><span>${escapeHtml(t)}</span></div>`).join('');

    // history
    const hist = document.getElementById('quizHistory');
    const results = [...(state.user.quizResults || [])].reverse();
    hist.innerHTML = results.length ? results.map((r, i) => `
      <div class="history-item">
        <div>
          <div class="history-date">${escapeHtml(shortDate(r.date))}</div>
          <div class="history-meta">${i === 0 ? 'Latest assessment' : 'Saved assessment'}</div>
        </div>
        <div class="history-top">Top 5: ${r.top5.map(getStrengthName).map(escapeHtml).join(', ')}</div>
      </div>`).join('') : '<div class="muted">No quiz history yet.</div>';

    drawStrengthChart('resultsChart', res, 10);
  }

  // ===================== CHART (canvas, no libs) =====================
  function drawStrengthChart(canvasId, result, maxItems) {
    const canvas = document.getElementById(canvasId);
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    const W = canvas.width = canvas.clientWidth * (window.devicePixelRatio || 1);
    const H = canvas.height = 320 * (window.devicePixelRatio || 1);
    ctx.clearRect(0,0,W,H);
    if (!result) {
      ctx.fillStyle = '#8B86A3'; ctx.font = `${14*(window.devicePixelRatio||1)}px Inter, Arial`; ctx.textAlign='center';
      ctx.fillText('Take the quiz to see your chart.', W/2, H/2); return;
    }
    const entries = Object.entries(result.scores)
      .sort((a,b)=>b[1]-a[1] || a[0].localeCompare(b[0]))
      .slice(0, maxItems || 24);
    const labels = entries.map(([id]) => getStrengthName(id));
    const values = entries.map(([,v]) => v);
    const maxVal = Math.max(1, ...values);
    const pad = {l: 42*(window.devicePixelRatio||1), r: 20*(window.devicePixelRatio||1), t: 20*(window.devicePixelRatio||1), b: 70*(window.devicePixelRatio||1)};
    const innerW = W - pad.l - pad.r;
    const innerH = H - pad.t - pad.b;
    const barGap = innerW * 0.02;
    const barW = (innerW - barGap * (values.length + 1)) / values.length;

    // grid
    ctx.strokeStyle = '#ECE8F6'; ctx.lineWidth = 1;
    for (let i=0;i<=4;i++){
      const y = pad.t + innerH - (i/4)*innerH;
      ctx.beginPath(); ctx.moveTo(pad.l,y); ctx.lineTo(W-pad.r,y); ctx.stroke();
      ctx.fillStyle='#8B86A3'; ctx.font=`${11*(window.devicePixelRatio||1)}px Inter, Arial`; ctx.textAlign='right';
      ctx.fillText(String(Math.round(maxVal*i/4)), pad.l-8, y+4);
    }

    values.forEach((v,i) => {
      const x = pad.l + barGap + i*(barW+barGap);
      const h = (v/maxVal) * innerH;
      const y = pad.t + innerH - h;
      const grad = ctx.createLinearGradient(0,y,0,y+h);
      grad.addColorStop(0,'#8B5CF6'); grad.addColorStop(1,'#60A5FA');
      ctx.fillStyle = grad;
      roundRect(ctx, x, y, barW, h, 6*(window.devicePixelRatio||1));
      ctx.fill();
      // value
      ctx.fillStyle='#5B21B6'; ctx.font=`bold ${11*(window.devicePixelRatio||1)}px Inter, Arial`; ctx.textAlign='center';
      ctx.fillText(String(v), x+barW/2, y-6);
      // label
      ctx.save();
      ctx.translate(x+barW/2, pad.t+innerH+10);
      ctx.rotate(-Math.PI/5);
      ctx.fillStyle='#5B556F'; ctx.font=`${10*(window.devicePixelRatio||1)}px Inter, Arial`; ctx.textAlign='right';
      ctx.fillText(labels[i], 0, 0);
      ctx.restore();
    });
  }

  function roundRect(ctx,x,y,w,h,r){
    r=Math.min(r,w/2,h/2); ctx.beginPath(); ctx.moveTo(x+r,y); ctx.arcTo(x+w,y,x+w,y+h,r); ctx.arcTo(x+w,y+h,x,y+h,r); ctx.arcTo(x,y+h,x,y,r); ctx.arcTo(x,y,x+w,y,r); ctx.closePath();
  }

  function drawWeeklyChart(canvasId) {
    const canvas = document.getElementById(canvasId);
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    const W = canvas.width = canvas.clientWidth * (window.devicePixelRatio || 1);
    const H = canvas.height = 320 * (window.devicePixelRatio || 1);
    ctx.clearRect(0,0,W,H);
    const days = [];
    for (let i=6;i>=0;i--) {
      const d = new Date(); d.setDate(d.getDate()-i);
      const key = d.getFullYear() + '-' + String(d.getMonth()+1).padStart(2,'0') + '-' + String(d.getDate()).padStart(2,'0');
      const label = d.toLocaleDateString(undefined,{weekday:'short'});
      const count = (state.user?.activities?.[key]) ? Object.values(state.user.activities[key]).filter(Boolean).length : 0;
      days.push({label, count, key});
    }
    const maxVal = Math.max(3, ...days.map(d=>d.count));
    const pad = {l:40*(window.devicePixelRatio||1), r:20*(window.devicePixelRatio||1), t:20*(window.devicePixelRatio||1), b:40*(window.devicePixelRatio||1)};
    const innerW=W-pad.l-pad.r, innerH=H-pad.t-pad.b;
    const gap=innerW*0.06; const barW=(innerW-gap*(days.length+1))/days.length;
    ctx.strokeStyle='#ECE8F6';
    for(let i=0;i<=4;i++){const y=pad.t+innerH-(i/4)*innerH; ctx.beginPath(); ctx.moveTo(pad.l,y); ctx.lineTo(W-pad.r,y); ctx.stroke();
      ctx.fillStyle='#8B86A3'; ctx.font=`${11*(window.devicePixelRatio||1)}px Inter`; ctx.textAlign='right'; ctx.fillText(String(Math.round(maxVal*i/4)), pad.l-8, y+4); }
    days.forEach((d,i)=>{
      const x=pad.l+gap+i*(barW+gap); const h=(d.count/maxVal)*innerH; const y=pad.t+innerH-h;
      const grad=ctx.createLinearGradient(0,y,0,y+h); grad.addColorStop(0,'#60A5FA'); grad.addColorStop(1,'#7C3AED');
      ctx.fillStyle=grad; roundRect(ctx,x,y,Math.max(0,barW),Math.max(0,h),6*(window.devicePixelRatio||1)); ctx.fill();
      ctx.fillStyle='#5B21B6'; ctx.font=`bold ${11*(window.devicePixelRatio||1)}px Inter`; ctx.textAlign='center'; ctx.fillText(String(d.count), x+barW/2, y-6);
      ctx.fillStyle='#5B556F'; ctx.font=`${11*(window.devicePixelRatio||1)}px Inter`; ctx.fillText(d.label, x+barW/2, pad.t+innerH+22);
    });
  }
  // ===================== DASHBOARD =====================
  function renderDashboard() {
    if (!state.user) return;
    const res = latestResult();
    document.getElementById('dashName').textContent = state.user.name.split(' ')[0] || 'Friend';
    document.getElementById('dashTopStrength').textContent = res ? getStrengthName(res.top5[0]) : '—';
    document.getElementById('dashTopStrengthNote').textContent = res ? 'Your signature strength' : 'Take the quiz to discover';
    document.getElementById('dashQuizCount').textContent = (state.user.quizResults||[]).length;
    document.getElementById('dashActivitiesDone').textContent = totalActivitiesDone();
    document.getElementById('dashStreak').textContent = weeklyReflectionStreak();

    // top 5
    const top5El = document.getElementById('dashTop5');
    if (!res) {
      top5El.innerHTML = `<div class="empty-state small"><p>No results yet.</p><button class="btn btn-small btn-primary" onclick="App.navigate('quiz')">Take the quiz</button></div>`;
    } else {
      const max = Math.max(1, ...Object.values(res.scores));
      top5El.innerHTML = res.top5.map((id, i) => {
        const s = getStrength(id); const score = res.scores[id]||0; const pct = Math.round((score/max)*100);
        return `<div class="top5-item">
          <div class="top5-rank">${i+1}</div>
          <div class="top5-meta">
            <div class="top5-name">${escapeHtml(s.name)}</div>
            <div class="top5-virtue">${escapeHtml(s.virtue)}</div>
            <div class="top5-bar"><span style="width:${pct}%"></span></div>
          </div>
          <div class="top5-score">${score}</div>
        </div>`;
      }).join('');
    }

    renderDailyPrompt();
    renderDashActivities();
    drawStrengthChart('dashChart', res, 8);
    document.getElementById('dashChartNote').textContent = res ? 'Showing your latest strength scores.' : 'Complete the quiz to see your strengths chart.';
  }

  function totalActivitiesDone() {
    const acts = state.user?.activities || {};
    let n = 0; Object.values(acts).forEach(day => { Object.values(day).forEach(v => { if (v) n++; }); });
    return n;
  }
  function weeklyReflectionStreak() {
    return (state.user?.reflections || []).length;
  }

  // ===================== DAILY PROMPT / TIPS =====================
  function seededIndex(seedStr, mod) {
    let h = 0; for (let i=0;i<seedStr.length;i++) { h = ((h<<5)-h) + seedStr.charCodeAt(i); h |= 0; }
    return Math.abs(h) % mod;
  }
  function getDailyPrompt() {
    const res = latestResult();
    const pool = res ? res.top5.map(getStrength).filter(Boolean) : STRENGTHS.slice(0,5);
    const idx = seededIndex(todayKey() + '_prompt', pool.length);
    const s = pool[idx] || STRENGTHS[0];
    const tipIdx = seededIndex(todayKey() + '_tip', s.tips.length);
    return { strength: s, text: s.tips[tipIdx] || s.use, tip: TIPS[seededIndex(todayKey()+'_gt', TIPS.length)] };
  }
  function renderDailyPrompt() {
    const p = getDailyPrompt();
    const el1 = document.getElementById('dashPromptText');
    const el2 = document.getElementById('dashPromptStrength');
    const el3 = document.getElementById('dashTipText');
    const el4 = document.getElementById('dailyPromptTitle');
    const el5 = document.getElementById('dailyPromptText');
    if (el1) el1.textContent = `${p.strength.name}: ${p.text}`;
    if (el2) el2.textContent = p.strength.name;
    if (el3) el3.textContent = p.tip;
    if (el4) el4.textContent = `Use ${p.strength.name} today`;
    if (el5) el5.textContent = `${p.text} (${p.strength.use})`;
  }
  function refreshDailyPrompt() {
    // rotate by adding a nonce stored in memory for this session
    state.promptNonce = (state.promptNonce || 0) + 1;
    const res = latestResult();
    const pool = res ? res.top5.map(getStrength).filter(Boolean) : STRENGTHS;
    const s = pool[(seededIndex(todayKey(), pool.length) + state.promptNonce) % pool.length];
    const tip = s.tips[(state.promptNonce) % s.tips.length];
    document.getElementById('dashPromptText').textContent = `${s.name}: ${tip}`;
    document.getElementById('dashPromptStrength').textContent = s.name;
    document.getElementById('dashTipText').textContent = TIPS[(seededIndex(todayKey(), TIPS.length) + state.promptNonce) % TIPS.length];
    const t = document.getElementById('dailyPromptTitle'); if (t) t.textContent = `Use ${s.name} today`;
    const d = document.getElementById('dailyPromptText'); if (d) d.textContent = `${tip} (${s.use})`;
    toast('Prompt refreshed.');
  }
  // ===================== DAILY ACTIVITIES =====================
  function getActivities(kind) {
    const res = latestResult();
    const focus = res ? res.top5.map(getStrength).filter(Boolean) : STRENGTHS.slice(0,5);
    // build 6 activities
    const items = [];
    for (let i=0;i<6;i++) {
      const s = focus[i % focus.length];
      if (kind === 'study') {
        const studyActions = [
          `Use ${s.name} while studying: ${s.tips[0]}`,
          `Apply ${s.name} to a difficult subject: ${s.tips[1] || s.use}`,
          `Study session boost (${s.name}): ${s.tips[2] || s.tips[0]}`,
          `Learning challenge (${s.name}): Spend 15 minutes using this strength in your next study task.`,
          `Reflect on ${s.name}: How did this strength help you learn today?`,
          `Study connection (${s.name}): ${s.use}`
        ];
        items.push({ id:`study_${s.id}_${i}`, kind:'study', strength:s.name, title:`${s.name} study action`, desc:studyActions[i], time:'10–20 min' });
      } else {
        const workActions = [
          `Use ${s.name} at work: ${s.tips[0]}`,
          `Team/work challenge (${s.name}): ${s.use}`,
          `Apply ${s.name} in communication: ${s.tips[1] || s.tips[0]}`,
          `Workplace action (${s.name}): Take one small step that shows this strength in your task or team.`,
          `Professional growth (${s.name}): ${s.tips[2] || s.use}`,
          `Collaboration boost (${s.name}): Use this strength to improve a work or group interaction.`
        ];
        items.push({ id:`work_${s.id}_${i}`, kind:'work', strength:s.name, title:`${s.name} work action`, desc:workActions[i], time:'10–25 min' });
      }
    }
    return items;
  }

  function isActivityDone(id) {
    const day = todayKey();
    return !!(state.user?.activities?.[day]?.[id]);
  }
  function toggleActivity(id) {
    if (!state.user) return;
    const day = todayKey();
    state.user.activities = state.user.activities || {};
    state.user.activities[day] = state.user.activities[day] || {};
    state.user.activities[day][id] = !state.user.activities[day][id];
    markActiveDay();
    persistUser();
    renderDaily();
    renderDashboardIfActive();
  }

  function renderDaily() {
    const goal = Math.max(1, Math.min(10, Number(state.user?.goal) || 3));
    const day = todayKey();
    const doneCount = Object.values(state.user?.activities?.[day] || {}).filter(Boolean).length;
    document.getElementById('dailyGoalLabel').textContent = `${doneCount} / ${goal}`;
    renderDailyPrompt();
    renderActivityCards('study');
    renderActivityCards('work');
    switchActivityTab(state.activityTab || 'study', false);
  }
  function switchActivityTab(tab, rerender=true) {
    state.activityTab = tab;
    document.getElementById('tabStudy').classList.toggle('active', tab==='study');
    document.getElementById('tabWork').classList.toggle('active', tab==='work');
    document.getElementById('studyActivities').classList.toggle('hidden', tab!=='study');
    document.getElementById('workActivities').classList.toggle('hidden', tab!=='work');
    if (rerender) renderDaily();
  }

  function renderActivityCards(kind) {
    const container = document.getElementById(kind === 'study' ? 'studyActivities' : 'workActivities');
    const items = getActivities(kind);
    container.innerHTML = items.map(item => {
      const done = isActivityDone(item.id);
      return `
      <div class="activity-card ${done ? 'completed' : ''}">
        <div class="activity-card-top">
          <span class="activity-tag ${kind==='work'?'work':''}">${kind}</span>
          <span class="activity-time">? ${item.time}</span>
        </div>
        <h4>${escapeHtml(item.title)}</h4>
        <p>${escapeHtml(item.desc)}</p>
        <div class="activity-card-footer">
          <span class="muted small">Strength: <strong>${escapeHtml(item.strength)}</strong></span>
          <button class="check-btn ${done ? 'done' : ''}" onclick="App.toggleActivity('${item.id}')">${done ? '? Completed' : 'Mark complete'}</button>
        </div>
      </div>`;
    }).join('');
  }

  function renderDashActivities() {
    const container = document.getElementById('dashActivities');
    const items = [...getActivities('study').slice(0,2), ...getActivities('work').slice(0,2)];
    container.innerHTML = items.map(item => {
      const done = isActivityDone(item.id);
      return `<div class="activity-mini ${done?'done':''}">
        <input type="checkbox" ${done?'checked':''} onchange="App.toggleActivity('${item.id}')" aria-label="Complete ${escapeHtml(item.title)}">
        <div>
          <div class="activity-mini-title">${escapeHtml(item.title)}</div>
          <div class="activity-mini-meta">${escapeHtml(item.kind)} · ${escapeHtml(item.strength)}</div>
        </div>
      </div>`;
    }).join('');
  }
  // ===================== STRENGTHS LIBRARY =====================
  function filterStrengths(filter, btn) {
    state.strengthFilter = filter;
    document.querySelectorAll('.filter-chip').forEach(b => b.classList.toggle('active', b === btn));
    renderStrengthsLibrary();
  }
  function renderStrengthsLibrary() {
    const q = (document.getElementById('strengthSearch')?.value || '').trim().toLowerCase();
    const filter = state.strengthFilter || 'all';
    const grid = document.getElementById('strengthsGrid');
    const items = STRENGTHS.filter(s => {
      const matchFilter = filter === 'all' || s.virtue === filter;
      const hay = (s.name + ' ' + s.virtue + ' ' + s.desc + ' ' + s.use).toLowerCase();
      const matchQ = !q || hay.includes(q);
      return matchFilter && matchQ;
    });
    grid.innerHTML = items.map(s => `
      <div class="strength-card">
        <div class="strength-card-top">
          <div class="strength-icon">${s.icon}</div>
          <div class="strength-virtue">${escapeHtml(s.virtue)}</div>
        </div>
        <h3 class="strength-name">${escapeHtml(s.name)}</h3>
        <p class="strength-desc">${escapeHtml(s.desc)}</p>
        <div class="strength-use"><strong>Try it:</strong> ${escapeHtml(s.use)}</div>
      </div>
    `).join('') || `<div class="panel"><p class="muted">No strengths match your search.</p></div>`;
  }

  // ===================== PROGRESS =====================
  function renderProgress() {
    if (!state.user) return;
    const res = latestResult();
    const activities = state.user.activities || {};
    const totalActs = totalActivitiesDone();
    const activeDays = Object.keys(state.user.activeDays || {}).length;
    const reflections = (state.user.reflections || []).length;
    const quizzes = (state.user.quizResults || []).length;
    document.getElementById('progQuizzes').textContent = quizzes;
    document.getElementById('progActivities').textContent = totalActs;
    document.getElementById('progReflections').textContent = reflections;
    document.getElementById('progDays').textContent = activeDays;

    drawStrengthChart('progressChart', res, 10);
    document.getElementById('progressChartNote').textContent = res ? 'Based on your latest quiz result.' : 'Take the quiz to see your strength chart.';
    drawWeeklyChart('weeklyChart');
    renderWeeklySummary();
  }

  function getWeekRange() {
    const now = new Date();
    const day = now.getDay(); // 0 Sun
    const diffToMon = (day === 0 ? -6 : 1 - day);
    const mon = new Date(now); mon.setDate(now.getDate() + diffToMon); mon.setHours(0,0,0,0);
    const sun = new Date(mon); sun.setDate(mon.getDate()+6); sun.setHours(23,59,59,999);
    return {mon, sun};
  }
  function inThisWeek(iso) {
    const d = new Date(iso); const {mon,sun} = getWeekRange(); return d >= mon && d <= sun;
  }
  function renderWeeklySummary() {
    const {mon, sun} = getWeekRange();
    document.getElementById('weekRangeLabel').textContent = `${mon.toLocaleDateString(undefined,{month:'short',day:'numeric'})} - ${sun.toLocaleDateString(undefined,{month:'short',day:'numeric'})}`;
    const acts = state.user?.activities || {};
    let weekActs = 0;
    Object.entries(acts).forEach(([dateKey, dayActs]) => {
      const d = new Date(dateKey + 'T00:00:00');
      if (d >= mon && d <= new Date(sun.getFullYear(),sun.getMonth(),sun.getDate(),23,59,59)) {
        weekActs += Object.values(dayActs).filter(Boolean).length;
      }
    });
    const weekReflections = (state.user?.reflections || []).filter(r => inThisWeek(r.date)).length;
    const res = latestResult();
    const topName = res ? getStrengthName(res.top5[0]) : '—';
    const goal = Math.max(1, Number(state.user?.goal)||3);
    const goalDays = Object.entries(acts).filter(([dateKey, dayActs]) => {
      const d = new Date(dateKey + 'T00:00:00');
      return d >= mon && d <= sun && Object.values(dayActs).filter(Boolean).length >= goal;
    }).length;

    document.getElementById('weeklySummary').innerHTML = `
      <div class="summary-card"><div class="label">Activities this week</div><div class="value">${weekActs}</div><div class="note">Total study/work actions completed this week.</div></div>
      <div class="summary-card"><div class="label">Goal-hit days</div><div class="value">${goalDays}</div><div class="note">Days you reached your daily goal (${goal} activities).</div></div>
      <div class="summary-card"><div class="label">Weekly reflection</div><div class="value">${weekReflections}</div><div class="note">${weekReflections ? 'Great job reflecting this week.' : 'Add a reflection to lock in your learning.'}</div></div>
      <div class="summary-card"><div class="label">Focus strength</div><div class="value" style="font-size:1.25rem">${escapeHtml(topName)}</div><div class="note">Use this strength intentionally in study and work.</div></div>
      <div class="summary-card"><div class="label">Quizzes taken</div><div class="value">${(state.user?.quizResults||[]).length}</div><div class="note">Retake the quiz anytime to see growth.</div></div>
      <div class="summary-card"><div class="label">Momentum</div><div class="value" style="font-size:1.25rem">${weekActs >= goal ? 'Strong' : weekActs > 0 ? 'Building' : 'Start today'}</div><div class="note">${weekActs >= goal ? 'You are building real consistency.' : 'Complete one small activity to build momentum.'}</div></div>
    `;
  }
  function renderDashboardIfActive(){ if(state.page==='dashboard') renderDashboard(); }

  // ===================== REFLECTION =====================
  function renderReflection() {
    if (!state.user) return;
    const sel = document.getElementById('reflectionStrength');
    const res = latestResult();
    const options = STRENGTHS.map(s => `<option value="${s.id}">${escapeHtml(s.name)} (${escapeHtml(s.virtue)})</option>`).join('');
    const prev = sel.value;
    sel.innerHTML = `<option value="">Select a strength...</option>` + options;
    if (prev) sel.value = prev;
    else if (res && res.top5[0]) sel.value = res.top5[0];
    renderReflectionList();
  }
  function selectMood(mood) {
    state.selectedMood = mood;
    document.getElementById('reflectionMood').value = String(mood);
    document.querySelectorAll('.mood-btn').forEach(btn => btn.classList.toggle('selected', Number(btn.dataset.mood) === mood));
  }
  function saveReflection(e) {
    e.preventDefault();
    showError('reflectionError','');
    const strength = document.getElementById('reflectionStrength').value;
    const used = document.getElementById('reflectionUsed').value.trim();
    const win = document.getElementById('reflectionWin').value.trim();
    const next = document.getElementById('reflectionNext').value.trim();
    const mood = Number(document.getElementById('reflectionMood').value);
    if (!strength) return showError('reflectionError','Please select a strength.');
    if (used.length < 5) return showError('reflectionError','Please describe how you used the strength (at least 5 characters).');
    if (win.length < 3) return showError('reflectionError','Please share what went well.');
    if (next.length < 3) return showError('reflectionError','Please add one thing you will try next week.');
    if (!mood || mood < 1 || mood > 5) return showError('reflectionError','Please select how you feel this week (1-5).');

    const entry = { id: uid(), date: new Date().toISOString(), strength, used, win, next, mood };
    state.user.reflections = state.user.reflections || [];
    state.user.reflections.unshift(entry);
    markActiveDay();
    persistUser();
    document.getElementById('reflectionForm').reset();
    state.selectedMood = null;
    document.querySelectorAll('.mood-btn').forEach(b=>b.classList.remove('selected'));
    document.getElementById('reflectionMood').value = '';
    renderReflectionList();
    renderDashboardIfActive();
    toast('Reflection saved. Great work reflecting!', 'success');
  }
  function renderReflectionList() {
    const list = document.getElementById('reflectionList');
    const items = state.user?.reflections || [];
    if (!items.length) { list.innerHTML = '<div class="empty-state small"><p>No reflections yet. Your weekly reflections will appear here.</p></div>'; return; }
    list.innerHTML = items.map(r => `
      <div class="reflection-item">
        <div class="reflection-item-header">
          <div class="reflection-date">${escapeHtml(shortDate(r.date))}</div>
          <div class="reflection-strength">${escapeHtml(getStrengthName(r.strength))}</div>
        </div>
        <p><strong>Mood:</strong> ${'?'.repeat(r.mood)}${'?'.repeat(5-r.mood)} (${r.mood}/5)</p>
        <p><strong>How I used it:</strong> ${escapeHtml(r.used)}</p>
        <p><strong>What went well:</strong> ${escapeHtml(r.win)}</p>
        <p><strong>Next week:</strong> ${escapeHtml(r.next)}</p>
        <button class="link-btn small" onclick="App.deleteReflection('${r.id}')" style="margin-top:8px;color:#DC2626;">Delete</button>
      </div>`).join('');
  }
  function deleteReflection(id) {
    if (!state.user) return;
    showModal('Delete reflection?', 'This reflection will be permanently removed.', () => {
      state.user.reflections = (state.user.reflections || []).filter(r => r.id !== id);
      persistUser(); renderReflection(); renderProgress(); toast('Reflection deleted.');
    });
  }

  // ===================== PROFILE =====================
  function renderProfile() {
    if (!state.user) return;
    document.getElementById('profileAvatar').textContent = (state.user.name||'U').trim().charAt(0).toUpperCase();
    document.getElementById('profileNameDisplay').textContent = state.user.name;
    document.getElementById('profileEmailDisplay').textContent = state.user.email;
    document.getElementById('profileName').value = state.user.name || '';
    document.getElementById('profileEmail').value = state.user.email || '';
    document.getElementById('profileGoal').value = state.user.goal || 3;
    document.getElementById('profileBio').value = state.user.bio || '';
    showError('profileError',''); showSuccess('profileSuccess','');
  }
  function saveProfile(e) {
    e.preventDefault();
    if (!state.user) return;
    showError('profileError',''); showSuccess('profileSuccess','');
    const name = document.getElementById('profileName').value.trim();
    const email = document.getElementById('profileEmail').value.trim().toLowerCase();
    const goal = Math.max(1, Math.min(10, parseInt(document.getElementById('profileGoal').value,10) || 3));
    const bio = document.getElementById('profileBio').value.trim();
    if (name.length < 2) return showError('profileError','Please enter a valid name.');
    if (!validEmail(email)) return showError('profileError','Please enter a valid email address.');
    const users = loadUsers();
    const conflict = users.find(u => u.email === email && u.id !== state.user.id);
    if (conflict) return showError('profileError','That email is already used by another account.');

    const oldEmail = state.user.email;
    state.user.name = name;
    state.user.email = email;
    state.user.goal = goal;
    state.user.bio = bio;
    // update in users array
    const idx = users.findIndex(u => u.id === state.user.id);
    if (idx >= 0) users[idx] = state.user; else users.push(state.user);
    // remove old email duplicate if email changed
    if (oldEmail !== email) {
      const oldIdx = users.findIndex(u => u.email === oldEmail && u.id !== state.user.id);
      if (oldIdx >= 0) users.splice(oldIdx,1);
      setSession(email);
    }
    saveUsers(users);
    syncAuthUI();
    renderProfile();
    showSuccess('profileSuccess','Profile saved successfully.');
    toast('Profile updated.', 'success');
  }

  function exportData() {
    if (!state.user) return;
    const data = JSON.stringify(state.user, null, 2);
    const blob = new Blob([data], {type:'application/json'});
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = 'strengthspotter-data.json';
    document.body.appendChild(a); a.click(); a.remove();
    URL.revokeObjectURL(url);
    toast('Data exported.');
  }

  function deleteAccount() {
    if (!state.user) return;
    showModal('Delete local account?', 'This will permanently remove your account and all saved data from this browser. This cannot be undone.', () => {
      const users = loadUsers().filter(u => u.id !== state.user.id);
      saveUsers(users);
      clearSession();
      state.user = null;
      syncAuthUI();
      toast('Account deleted.');
      navigate('welcome');
    });
  }
  // ===================== CONTACT =====================
  function renderContact() {
    const u = state.user;
    if (u) {
      const n = document.getElementById('contactName'); const em = document.getElementById('contactEmail');
      if (n && !n.value) n.value = u.name || '';
      if (em && !em.value) em.value = u.email || '';
    }
    renderSavedMessages();
  }
  function submitContact(e) {
    e.preventDefault();
    showError('contactError',''); showSuccess('contactSuccess','');
    const name = document.getElementById('contactName').value.trim();
    const email = document.getElementById('contactEmail').value.trim();
    const subject = document.getElementById('contactSubject').value;
    const message = document.getElementById('contactMessage').value.trim();
    if (name.length < 2) return showError('contactError','Please enter your name.');
    if (!validEmail(email)) return showError('contactError','Please enter a valid email address.');
    if (message.length < 10) return showError('contactError','Please enter a message (at least 10 characters).');
    const list = loadContacts();
    list.unshift({ id: uid(), date: new Date().toISOString(), name, email, subject, message });
    saveContacts(list);
    document.getElementById('contactForm').reset();
    if (state.user) { document.getElementById('contactName').value = state.user.name; document.getElementById('contactEmail').value = state.user.email; }
    showSuccess('contactSuccess','Thank you! Your message was saved locally.');
    renderSavedMessages();
    toast('Message sent/saved.', 'success');
  }
  function renderSavedMessages() {
    const el = document.getElementById('savedMessages');
    const list = loadContacts().slice(0,3);
    if (!list.length) { el.innerHTML = ''; return; }
    el.innerHTML = '<div class="muted small" style="margin:6px 0 8px;font-weight:700;">Recently saved messages (local)</div>' +
      list.map(m => `<div class="saved-msg"><div class="meta">${escapeHtml(shortDate(m.date))} · ${escapeHtml(m.subject)}</div><div>${escapeHtml(m.message).slice(0,120)}${m.message.length>120?'...':''}</div></div>`).join('');
  }

  // ===================== UI UTILITIES =====================
  function toast(msg, type='') {
    const t = document.getElementById('toast');
    t.textContent = msg;
    t.className = 'toast show ' + (type||'');
    clearTimeout(t._timer);
    t._timer = setTimeout(() => { t.classList.remove('show'); }, 2800);
  }
  function showModal(title, message, onConfirm) {
    document.getElementById('modalTitle').textContent = title;
    document.getElementById('modalMessage').textContent = message;
    const modal = document.getElementById('modal');
    modal.classList.remove('hidden');
    const confirmBtn = document.getElementById('modalConfirm');
    const newBtn = confirmBtn.cloneNode(true);
    confirmBtn.parentNode.replaceChild(newBtn, confirmBtn);
    newBtn.addEventListener('click', () => { closeModal(); onConfirm && onConfirm(); });
  }
  function closeModal() { document.getElementById('modal').classList.add('hidden'); }
  function togglePassword(inputId, btn) {
    const input = document.getElementById(inputId);
    if (!input) return;
    const show = input.type === 'password';
    input.type = show ? 'text' : 'password';
    btn.textContent = show ? 'Hide' : 'Show';
  }

  // ===================== INIT =====================
  function init() {
    document.getElementById('footerYear').textContent = new Date().getFullYear();
    document.getElementById('topbarDate').textContent = niceDate();
    loadSession();
    syncAuthUI();
    // ensure quiz default
    if (!state.quiz) state.quiz = { index:0, answers:Array(QUIZ_QUESTIONS.length).fill(null), finished:false };
    // default route
    const start = state.user ? 'dashboard' : 'welcome';
    navigate(start);
    // keyboard escape closes modal/menu
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') { closeModal(); closeSidebar(); }
    });
    window.addEventListener('resize', () => {
      if (state.page === 'results') { const r = latestResult(); if (r) drawStrengthChart('resultsChart', r, 10); }
      if (state.page === 'dashboard') { drawStrengthChart('dashChart', latestResult(), 8); }
      if (state.page === 'progress') { drawStrengthChart('progressChart', latestResult(), 10); drawWeeklyChart('weeklyChart'); }
    });
  }

  // public API
  return {
    init, navigate, handleGetStarted, toggleMenu,
    switchAuthTab, register, login, logout,
    togglePassword,
    // quiz
    selectQuizOption, quizNext, quizPrev, quizGoTo, confirmRestartQuiz,
    // daily
    refreshDailyPrompt, toggleActivity, switchActivityTab,
    // strengths
    filterStrengths, renderStrengthsLibrary,
    // reflection
    selectMood, saveReflection, deleteReflection,
    // profile
    saveProfile, exportData, deleteAccount,
    // contact
    submitContact,
    // modal
    closeModal
  };
})();

document.addEventListener('DOMContentLoaded', App.init);
