// Lib's document types: what each kind of document contains, in which order, and how it is worded.
// Used by scripts/train_lib_writer.mjs (which trains the model from these plus the Radii docs) and bundled into flowbin/libwrite-model.json.
//
// Section kinds:  p = a paragraph (one variant is picked),  ul / ol = bullet or numbered list,  check = checklist,
//                 table = { head, rows },  note = a callout ({ kind, title, v }),  quote = a block quote.
// w = how much of the document it belongs to: 1 always, 2 in medium and long, 3 only in long documents.
// use: 'points' = the user's own points fill this list when they gave any,  'steps' = same but numbered.
// Text tokens: {topic} {Topic} {audience} {goal} {n}, [[Something to fill in]] (a yellow placeholder chip), {{G:Done}} (a colored Gel Bubble chip, #G#Done#),
// {{+B:Phase 1}} (an Aero chip, ++B+Phase 1++) and `code`. Colored chips only ever carry meaning: status, priority, risk, labels. Tables are always {flat}.
// Lib never invents facts, numbers, names or quotes: anything it cannot know is a placeholder for you to fill in.

const P = (h, v, w = 1) => ({ h, k: 'p', w, v: Array.isArray(v) ? v : [v] });
const UL = (h, v, w = 2, use) => ({ h, k: 'ul', w, v, use });
const OL = (h, v, w = 2, use) => ({ h, k: 'ol', w, v, use });
const CK = (h, v, w = 2, use) => ({ h, k: 'check', w, v, use });
const TB = (h, head, rows, w = 2) => ({ h, k: 'table', w, head, rows });
const RW = (h, lines, w = 2) => ({ h, k: 'raw', w, lines });
const DAYS = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const NT = (h, kind, title, v, w = 2) => ({ h, k: 'note', w, kind, title, v: Array.isArray(v) ? v : [v] });

export const TYPES = [
  {
    id: 'readme', name: 'README', icon: 'file', title: '{Topic}', sub: 'The short guide to {topic}',
    ex: ['write a readme for', 'readme file for my project', 'github readme', 'project readme', 'readme for my repo', 'readme for the app', 'documentation front page for my library', 'readme with install and usage'],
    sections: [
      P(null, ['**{Topic}** is [[a one-line description of what it does]]. It is for {audience}.', '**{Topic}** helps {audience} [[do one clear thing]]. This page explains what it is, how to start and where to get help.']),
      UL('Features', ['[[The first thing it can do]]', '[[The second thing it can do]]', '[[Something that makes it different]]'], 1, 'points'),
      OL('Getting started', ['[[Download or install {topic}]]', '[[Open it and create your first item]]', '[[Check that it works]]'], 1, 'steps'),
      P('Usage', ['Describe the most common way to use {topic} here, then show one small example, for instance `your command here`.', 'Show the simplest example first, such as `your command here`. People copy that one.'], 2),
      NT(null, 'tip', 'Keep this page short', 'Put the details in separate pages and link to them from here. Readers decide in the first minute.', 2),
      P('Contributing', 'Contributions are welcome. [[Explain how to report a problem or suggest a change]].', 3),
      P('License', '[[Say which license {topic} uses and link to the full text]].', 2),
    ],
  },
  {
    id: 'meeting', name: 'Meeting notes', icon: 'users', title: '{Topic}', sub: 'Meeting notes',
    ex: ['write meeting notes for', 'meeting agenda for', 'agenda for our weekly meeting', 'minutes of the meeting about', 'notes for the team meeting', 'standup notes', 'prepare an agenda for the board meeting', 'meeting minutes template'],
    sections: [
      TB('Details', ['Item', 'Details'], [['**Date**', '[[Date]]'], ['**Time**', '[[Time]]'], ['**Place**', '[[Place or link]]'], ['**Attendees**', '[[Names]]'], ['**Notes taken by**', '[[Name]]']], 1),
      P('Goal', 'This meeting is about {topic}. Its goal: [[state the purpose in one sentence]].', 1),
      OL('Agenda', ['Welcome and goal of the meeting', '[[First topic]]', '[[Second topic]]', 'Decisions and action items', 'Next meeting'], 1, 'points'),
      P('Discussion', 'Write what was said under each agenda point. Keep it to the facts people may need later.', 2),
      UL('Decisions', ['[[Decision 1]]', '[[Decision 2]]'], 1),
      CK('Action items', ['[[Who]]: [[what]] by [[date]]', '[[Who]]: [[what]] by [[date]]', '[[Who]]: [[what]] by [[date]]'], 1),
      P('Next meeting', '[[Date and time]]. Suggested topics: [[topics]].', 2),
    ],
  },
  {
    id: 'plan', pa: 'sections', name: 'Project plan', icon: 'target', title: '{Topic}: project plan', sub: 'Plan for {audience}',
    ex: ['write a project plan for', 'plan for launching', 'make a plan for', 'project plan', 'roadmap for', 'action plan for', 'plan to build', 'plan the launch of', 'strategy plan for'],
    sections: [
      P('Summary', ['This plan describes how we will {goal}. It covers the goals, the work to do, who does it and what could go wrong.', 'This document sets out the plan for {topic}: what we want to achieve, the steps to get there and how we will know it worked.']),
      UL('Goals', ['[[The main goal, in one sentence]]', '[[A second goal]]', '[[What success looks like]]'], 1, 'points'),
      TB('Scope', ['In scope', 'Out of scope'], [['[[What we will do]]', '[[What we will not do]]'], ['[[What we will do]]', '[[What we will not do]]']], 2),
      TB('Milestones', ['Milestone', 'Owner', 'Due'], [['[[Milestone 1]]', '[[Name]]', '[[Date]]'], ['[[Milestone 2]]', '[[Name]]', '[[Date]]'], ['[[Milestone 3]]', '[[Name]]', '[[Date]]']], 1),
      CK('Tasks', ['[[First task]]', '[[Second task]]', '[[Third task]]'], 1, 'points'),
      TB('Risks', ['Risk', 'How likely', 'What we will do'], [['[[A risk]]', '{{G:Low}} {{O:Medium}} {{R:High}}', '[[How to reduce it]]'], ['[[A risk]]', '{{G:Low}} {{O:Medium}} {{R:High}}', '[[How to reduce it]]']], 2),
      P('Team and roles', 'List who is involved and what each person is responsible for: [[names and roles]].', 3),
      NT(null, 'tip', 'Keep it a living document', 'Update the milestones and tasks when things change. A plan that nobody updates stops being useful quickly.', 2),
      UL('How we will measure success', ['[[A measure you can check]]', '[[Another measure you can check]]'], 3),
    ],
  },
  {
    id: 'proposal', pa: 'sections', name: 'Proposal', icon: 'send', title: '{Topic}: proposal', sub: 'Prepared for {audience}',
    ex: ['write a proposal for', 'project proposal', 'business proposal', 'grant proposal for', 'proposal to the council about', 'pitch for', 'propose a new', 'funding proposal for', 'proposal document'],
    sections: [
      P('Summary', ['We propose to {goal}. This proposal explains the need, our approach, what you will receive and what it will take.', 'This proposal asks {audience} to support {topic}. It sets out the problem, the proposed solution, the timeline and the cost.']),
      P('The problem', 'Describe the problem or opportunity in two or three sentences: [[who is affected and how]].', 1),
      P('Our proposal', 'We propose [[the solution in one sentence]]. It works by [[how it works]].', 1),
      UL('Benefits', ['[[A benefit for {audience}]]', '[[A second benefit]]', '[[A benefit that lasts]]'], 1),
      UL('Deliverables', ['[[What you will receive first]]', '[[What you will receive next]]', '[[The final result]]'], 2),
      TB('Timeline', ['Phase', 'What happens', 'When'], [['{{+B:Phase 1}}', '[[First phase]]', '[[Dates]]'], ['{{+B:Phase 2}}', '[[Second phase]]', '[[Dates]]'], ['{{+B:Phase 3}}', '[[Third phase]]', '[[Dates]]']], 2),
      TB('Budget', ['Item', 'Cost'], [['[[Item]]', '[[Amount]]'], ['[[Item]]', '[[Amount]]'], ['**Total**', '[[Amount]]']], 2),
      TB('Risks and how we handle them', ['Risk', 'Our plan'], [['[[A risk]]', '[[How we reduce it]]'], ['[[A risk]]', '[[How we reduce it]]']], 3),
      P('Next steps', 'To go ahead, we ask {audience} to [[the decision or approval you need]] by [[date]]. We are happy to answer questions at [[contact]].', 1),
    ],
  },
  {
    id: 'report', pa: 'sections', name: 'Report', icon: 'chart', title: '{Topic}: report', sub: 'Report for {audience}',
    ex: ['write a report on', 'report about', 'progress report', 'research report on', 'findings report', 'quarterly report', 'annual report for', 'write up the results of', 'incident report', 'status report for'],
    sections: [
      P('Summary', ['This report covers {topic}. It sets out what was looked at, what was found and what we recommend.', 'The purpose of this report is to give {audience} a clear picture of {topic} and to recommend what to do next.']),
      P('Background', 'Explain why this report exists and what the reader needs to know first: [[context]].', 2),
      P('Method', 'Say how the information was gathered: [[sources, dates and methods]].', 3),
      UL('Findings', ['[[Finding 1, with the evidence behind it]]', '[[Finding 2, with the evidence behind it]]', '[[Finding 3, with the evidence behind it]]'], 1, 'points'),
      P('Analysis', 'Explain what the findings mean together. Separate what the evidence shows from what you think it suggests.', 2),
      NT(null, 'note', 'Evidence first', 'Put each number or claim next to its source. A reader should be able to check every finding.', 2),
      OL('Recommendations', ['[[What to do first]]', '[[What to do next]]', '[[What to watch for]]'], 1),
      P('Next steps', '[[Who does what by when]].', 2),
    ],
  },
  {
    id: 'status', name: 'Status update', icon: 'activity', title: '{Topic}: status update', sub: 'Update for {audience}',
    ex: ['write a status update for', 'weekly update on', 'progress update about', 'status update', 'sprint update', 'project update', 'weekly status report', 'update the team on'],
    sections: [
      P('Overall', 'Overall status, keep one: {{G:On track}} {{O:At risk}} {{R:Blocked}}. One sentence on why: [[reason]].', 1),
      UL('Done since the last update', ['[[Finished item]]', '[[Finished item]]'], 1, 'points'),
      UL('In progress', ['[[Item]] ([[owner]])', '[[Item]] ([[owner]])'], 1),
      UL('Blocked or at risk', ['[[What is stuck and what is needed to unblock it]]'], 1),
      CK('Next', ['[[Next item]]', '[[Next item]]'], 1),
      P('Decisions needed', '[[Questions {audience} should answer]].', 2),
    ],
  },
  {
    id: 'essay', name: 'Essay outline', icon: 'book', title: '{Topic}', sub: 'Essay',
    ex: ['write an essay about', 'essay on', 'outline an essay about', 'essay outline', 'argumentative essay on', 'short essay about', 'write a paper about', 'draft an essay on the topic of'],
    sections: [
      P('Introduction', ['Start with a hook that makes a reader curious about {topic}: [[a question, a fact you can source or a short example]]. Then give the context, and end the paragraph with your thesis: [[your main claim in one sentence]].']),
      P('First point', 'Topic sentence: [[the first reason or idea]]. Then add evidence ([[a source, example or quote]]) and explain how it supports your thesis.', 1, 'points'),
      P('Second point', 'Topic sentence: [[the second reason or idea]]. Evidence: [[source or example]]. Explanation: [[how it supports your thesis]].', 1),
      P('Third point', 'Topic sentence: [[the third reason or idea]]. Evidence: [[source or example]]. Explanation: [[how it supports your thesis]].', 2),
      P('The other side', 'Name the strongest objection to your thesis in fairness. Then answer it.\n\n> [[The objection, in its strongest form]]\n\nYour answer: [[your response]].', 2),
      P('Conclusion', 'Restate the thesis in new words, pull the points together and finish with why {topic} matters: [[your closing thought]].', 1),
      UL('Sources to cite', ['[[Source 1]]', '[[Source 2]]', '[[Source 3]]'], 3),
    ],
  },
  {
    id: 'blog', name: 'Blog post', icon: 'edit', title: '{Topic}', sub: 'A post for {audience}',
    ex: ['write a blog post about', 'blog post on', 'article about', 'write an article on', 'post about', 'draft a blog about', 'blog article for my site', 'write a post announcing'],
    sections: [
      P(null, ['Open with the one thing {audience} will get from reading this: [[the promise of the post]].']),
      P('Why it matters', 'Say why {topic} matters now, in your own words: [[reason]].', 1),
      P('The main idea', 'Explain the main idea of the post in a short paragraph: [[main idea]].', 1, 'points'),
      UL('Key points', ['[[Point 1]]', '[[Point 2]]', '[[Point 3]]'], 1, 'points'),
      P('An example', 'Make it concrete with one real example: [[a story or case from your own experience]].', 2),
      P('What to do next', 'End with one clear next step for the reader: [[call to action]].', 1),
    ],
  },
  {
    id: 'study', name: 'Study guide', icon: 'graduation', title: '{Topic}: study guide', sub: 'Study notes',
    ex: ['write a study guide for', 'study notes on', 'revision notes for', 'study guide', 'exam notes about', 'make notes on the chapter about', 'summary notes of', 'cheat sheet for', 'flashcard notes on'],
    sections: [
      P('Overview', 'These notes cover {topic}. Use them to review the main ideas, test yourself and spot what to study again.', 1),
      UL('Key ideas', ['[[Idea 1, in one sentence]]', '[[Idea 2, in one sentence]]', '[[Idea 3, in one sentence]]'], 1, 'points'),
      TB('Words to know', ['Term', 'Meaning', 'Example'], [['[[Term]]', '[[Meaning in your own words]]', '[[Example]]'], ['[[Term]]', '[[Meaning in your own words]]', '[[Example]]'], ['[[Term]]', '[[Meaning in your own words]]', '[[Example]]']], 2),
      P('How sure are you?', 'Mark each key idea once you have tried the questions: {{R:Shaky}} {{O:Okay}} {{G:Solid}}. Study the shaky ones first.', 2),
      P('How it fits together', 'Explain how the key ideas connect: [[the link between them]]. Draw a diagram on paper if it helps.', 2),
      OL('Questions to test yourself', ['[[A question about idea 1]]', '[[A question about idea 2]]', '[[A question that mixes two ideas]]'], 1),
      CK('Before the exam', ['Read the notes once without stopping', 'Answer the questions without looking', 'Mark what you got wrong and study it again', '[[Anything else you need to do]]'], 2),
    ],
  },
  {
    id: 'lesson', name: 'Lesson plan', icon: 'graduation', title: '{Topic}: lesson plan', sub: 'For {audience}',
    ex: ['write a lesson plan for', 'lesson plan on', 'plan a class about', 'lesson plan', 'teaching plan for', 'plan a workshop on', 'lesson outline about', 'training session plan for'],
    sections: [
      TB('Overview', ['Item', 'Details'], [['**Topic**', '{Topic}'], ['**Learners**', '{audience}'], ['**Length**', '[[Minutes]]'], ['**Materials**', '[[What you need]]']], 1),
      UL('Learning goals', ['By the end, learners can [[do something they can show]]', 'By the end, learners can [[do something else they can show]]'], 1, 'points'),
      TB('Plan', ['Time', 'What happens', 'How learners take part'], [['[[5 min]]', 'Warm-up: [[a question or short task]]', '[[Talk in pairs]]'], ['[[15 min]]', 'Teach: [[the main idea]]', '[[Questions and examples]]'], ['[[15 min]]', 'Practice: [[the activity]]', '[[Work alone or in groups]]'], ['[[5 min]]', 'Wrap-up: [[summary]]', '[[Share one thing learned]]']], 1),
      P('Checking understanding', 'Decide in advance how you will know learners got it: [[a question, a short task or an exit ticket]].', 2),
      UL('If time runs short or long', ['Short on time: [[what to cut]]', 'Extra time: [[an extension activity]]'], 3),
      P('Notes for next time', 'Write what worked and what to change after the lesson: [[notes]].', 3),
    ],
  },
  {
    id: 'howto', name: 'How-to guide', icon: 'tool', title: 'How to {goal}', sub: 'A guide for {audience}',
    ex: ['write a how to guide for', 'tutorial on how to', 'step by step guide to', 'how to guide', 'guide for setting up', 'instructions for', 'walkthrough of', 'write a tutorial about', 'user guide for'],
    sections: [
      P(null, ['This guide shows you how to {goal}, step by step. It should take about [[time]].']),
      UL('What you need', ['[[Tool, account or material]]', '[[Another thing you need]]'], 1),
      OL('Steps', ['[[Step 1: say what to do and what the result should look like]]', '[[Step 2]]', '[[Step 3]]', '[[Step 4]]'], 1, 'steps'),
      NT(null, 'tip', 'Check as you go', 'After each step, say what the reader should see. It tells them quickly when something went wrong.', 2),
      TB('If something goes wrong', ['Problem', 'What to try'], [['[[A common problem]]', '[[The fix]]'], ['[[Another common problem]]', '[[The fix]]']], 2),
      P('What next', 'Now that you can {goal}, try [[a next guide or a bigger task]].', 2),
    ],
  },
  {
    id: 'faq', name: 'FAQ', icon: 'help', title: '{Topic}: frequently asked questions', sub: 'Answers for {audience}',
    ex: ['write an faq for', 'frequently asked questions about', 'faq page', 'common questions about', 'faq for my product', 'questions and answers about', 'help center page for'],
    sections: [
      P(null, 'Quick answers about {topic}. If your question is not here, [[say how to get in touch]].'),
      P('What is {topic}?', '[[A plain answer in two sentences]].', 1),
      P('Who is it for?', '{Topic} is for {audience}. [[Add who it is not for, if that helps]].', 1),
      P('How do I get started?', '[[The first step, with a link]].', 1),
      P('How much does it cost?', '[[The price, or that it is free]].', 2),
      P('What if something goes wrong?', '[[Where to look first and how to get help]].', 2),
    ],
    faq: true,
  },
  {
    id: 'changelog', name: 'Changelog', icon: 'history', title: 'Changelog: {topic}', sub: 'What changed and when',
    ex: ['write a changelog for', 'release notes for', 'changelog', 'release notes', 'what is new in version', 'patch notes for', 'write the update notes for'],
    sections: [
      P(null, 'All notable changes to {topic} are listed here, newest first.'),
      UL('[[Version]] ([[date]])', ['{{G:Added}} [[new things]]', '{{B:Changed}} [[things that work differently]]', '{{O:Fixed}} [[problems that are solved]]'], 1, 'points'),
      UL('[[Previous version]] ([[date]])', ['{{G:Added}} [[new things]]', '{{O:Fixed}} [[problems that are solved]]'], 2),
      NT(null, 'tip', 'Write for the reader', 'Say what changed for the person using it, not how the code changed.', 3),
    ],
  },
  {
    id: 'letter', name: 'Letter', icon: 'mail', title: '', sub: '',
    ex: ['write a cover letter for', 'write an email to', 'cover letter for a job', 'formal letter to', 'letter of complaint about', 'letter to my landlord about', 'write a thank you letter', 'email to my boss about', 'write a letter asking for', 'draft an email about', 'application letter for', 'resignation letter'],
    sections: [],
    letter: true,
  },
  {
    id: 'press', name: 'Press release', icon: 'megaphone', title: '[[Headline about {topic}]]', sub: 'For immediate release',
    ex: ['write a press release for', 'press release about', 'announcement for the launch of', 'media release', 'news release for', 'announce the opening of', 'write a launch announcement'],
    sections: [
      P(null, '**[[City, date]]** - [[Who]] today announced [[what]] so that [[why it matters]].'),
      P('The details', 'Give the key facts in order of importance: [[what, when, where, how much]].', 1),
      P('A quote', 'Add one quote from a real person and name them.\n\n> [[The quote]]\n>\n> [[Name and title]]', 1),
      P('About {topic}', '[[Two sentences about the organization or product]].', 2),
      P('Contact', '[[Name, email and phone for press questions]].', 1),
    ],
  },
  {
    id: 'policy', pa: 'sections', name: 'Policy', icon: 'shield', title: '{Topic} policy', sub: 'Policy for {audience}',
    ex: ['write a policy for', 'policy document on', 'company policy about', 'write a code of conduct for', 'rules for', 'sop for', 'standard operating procedure for', 'guidelines for', 'acceptable use policy'],
    sections: [
      P('Purpose', 'This policy explains how {audience} handle {topic} and why. It exists to [[the reason]].', 1),
      P('Who it applies to', 'This policy applies to {audience} and covers [[situations and places]].', 1),
      TB('Definitions', ['Term', 'Meaning'], [['[[Term]]', '[[Meaning]]'], ['[[Term]]', '[[Meaning]]']], 2),
      OL('The rules', ['[[Rule 1, written so it can be checked]]', '[[Rule 2]]', '[[Rule 3]]'], 1, 'points'),
      UL('Who is responsible', ['[[Role]]: [[what they do]]', '[[Role]]: [[what they do]]'], 2),
      P('Exceptions', 'Exceptions need approval from [[role]] and are written down: [[how]].', 3),
      P('Review', 'This policy is reviewed every [[period]] by [[role]]. Last updated: [[date]].', 2),
    ],
  },
  {
    id: 'spec', pa: 'sections', name: 'Product spec', icon: 'layout', title: '{Topic}: product spec', sub: 'Spec for {audience}',
    ex: ['write a product spec for', 'prd for', 'product requirements document', 'feature spec for', 'write requirements for', 'technical spec for', 'spec for a new feature', 'design doc for'],
    sections: [
      P('Problem', 'Describe the problem {audience} have today: [[the problem, with evidence]].', 1),
      UL('Goals', ['[[Goal 1]]', '[[Goal 2]]'], 1, 'points'),
      UL('Not goals', ['[[Something we are deliberately not doing]]'], 2),
      P('Who it is for', '[[The people who will use this and what they need]].', 2),
      TB('Requirements', ['Requirement', 'Priority', 'Notes'], [['[[Requirement 1]]', '{{R:Must}}', '[[Notes]]'], ['[[Requirement 2]]', '{{O:Should}}', '[[Notes]]'], ['[[Requirement 3]]', '{{B:Could}}', '[[Notes]]']], 1),
      UL('User stories', ['As [[a kind of user]], I want [[to do something]] so that [[benefit]]'], 3),
      UL('How we will know it worked', ['[[A measure and its target]]'], 2),
      UL('Open questions', ['[[Something we still need to decide]]'], 2),
    ],
  },
  {
    id: 'checklist', name: 'Checklist', icon: 'check', title: '{Topic}: checklist', sub: 'Tick things off as you go',
    ex: ['make a checklist for', 'checklist for', 'to do list for', 'packing list for', 'write a checklist', 'task list for', 'launch checklist', 'moving checklist', 'a list of things to do before'],
    sections: [
      CK('Before you start', ['[[First thing to prepare]]', '[[Second thing to prepare]]'], 1, 'points'),
      CK('Main tasks', ['[[Task 1]]', '[[Task 2]]', '[[Task 3]]', '[[Task 4]]'], 1, 'points'),
      CK('Before you finish', ['[[Final check 1]]', '[[Final check 2]]'], 1),
      NT(null, 'tip', 'Make items small', 'A good checklist item takes a few minutes and has an obvious finish. Split anything bigger.', 2),
    ],
  },
  {
    id: 'trip', name: 'Trip plan', icon: 'map', title: '{Topic}: trip plan', sub: 'Itinerary',
    ex: ['plan a trip to', 'write an itinerary for', 'travel plan for', 'trip itinerary', 'holiday plan for', 'plan a weekend in', 'plan our vacation to', 'road trip plan'],
    sections: [
      TB('Overview', ['Item', 'Details'], [['**Where**', '{Topic}'], ['**When**', '[[Dates]]'], ['**Who**', '[[Names]]'], ['**Budget**', '[[Amount]]']], 1),
      TB('Day by day', ['Day', 'Morning', 'Afternoon', 'Evening'], [['{{+C:Day 1}}', '[[Plan]]', '[[Plan]]', '[[Plan]]'], ['{{+C:Day 2}}', '[[Plan]]', '[[Plan]]', '[[Plan]]'], ['{{+C:Day 3}}', '[[Plan]]', '[[Plan]]', '[[Plan]]']], 1),
      TB('Bookings', ['What', 'Where and when', 'Confirmed'], [['Travel', '[[Details]]', '{{G:Booked}} {{O:To do}}'], ['Stay', '[[Details]]', '{{G:Booked}} {{O:To do}}']], 2),
      CK('Packing list', ['[[Documents]]', '[[Clothes]]', '[[Chargers]]', '[[Anything special for this trip]]'], 2),
      UL('Good to know', ['[[Local tips you have checked]]', '[[Opening hours to check before you go]]'], 3),
    ],
  },
  {
    id: 'compare', name: 'Comparison', icon: 'columns', title: '{Topic}: comparison', sub: 'Side by side',
    ex: ['compare', 'write a comparison of', 'comparison between', 'pros and cons of', 'x versus y', 'which is better', 'compare options for', 'vs', 'difference between'],
    sections: [
      P('What we are comparing', 'This page compares the options for {topic} so that {audience} can choose with the facts in front of them.', 1),
      TB('At a glance', ['', '{A}', '{B}'], [['**Cost**', '[[Cost]]', '[[Cost]]'], ['**Ease of use**', '[[Rating or note]]', '[[Rating or note]]'], ['**Best for**', '[[Who]]', '[[Who]]'], ['**Main drawback**', '[[Drawback]]', '[[Drawback]]']], 1),
      UL('{A}: strengths', ['[[Strength]]', '[[Strength]]'], 2, 'points'),
      UL('{B}: strengths', ['[[Strength]]', '[[Strength]]'], 2),
      P('Recommendation', 'For {audience}, we suggest [[the option]] because [[the main reason]]. Choose the other if [[the situation where it wins]].', 1),
    ],
  },
  {
    id: 'job', name: 'Job description', icon: 'briefcase', title: '[[Job title]]', sub: '{Topic}',
    ex: ['write a job description for', 'job posting for', 'job ad for', 'hiring post for', 'job description', 'role description for', 'position description for'],
    sections: [
      P('About the role', 'We are looking for [[a job title]] to join [[team or company]]. You will [[the main purpose of the role]].\n\n**Work style**, keep one: {{B:Remote}} {{G:Hybrid}} {{O:On site}}', 1),
      UL('What you will do', ['[[Responsibility 1]]', '[[Responsibility 2]]', '[[Responsibility 3]]'], 1, 'points'),
      UL('What we are looking for', ['[[Must have]]', '[[Must have]]'], 1),
      UL('Nice to have', ['[[Nice to have]]'], 3),
      UL('What we offer', ['[[Pay or range, if you can share it]]', '[[Benefits]]'], 2),
      P('How to apply', 'Send [[what to send]] to [[where]] by [[date]].', 1),
    ],
  },
  {
    id: 'routine', name: 'Routine plan', icon: 'clock', title: '{Topic}: routine', sub: 'A routine for {audience}',
    ex: ['make a morning routine', 'write my daily routine', 'evening routine for', 'create a bedtime routine', 'a study routine for', 'weekday routine plan', 'plan my daily schedule', 'routine for the mornings', 'build a healthy routine', 'a self care routine', 'after school routine for', 'skincare routine', 'create a daily routine for', 'write a night routine'],
    sections: [
      P(null, ['A good routine makes the important things automatic. This one is about {topic}, and it is built to be easy to keep.', 'This routine covers {topic}. Start small, keep it the same every day, and change one thing at a time.']),
      NT(null, 'tip', 'Start small', 'Pick the two or three steps that matter most and add the rest after a week. A routine you keep beats a perfect one you drop.', 1),
      TB('The routine', ['Time', 'What I do', 'Why it helps'], [['[[6:30]]', '[[First step]]', '[[Why it matters to me]]'], ['[[6:45]]', '[[Second step]]', '[[Why it matters to me]]'], ['[[7:15]]', '[[Third step]]', '[[Why it matters to me]]'], ['[[8:00]]', '[[Fourth step]]', '[[Why it matters to me]]']], 1),
      CK('Checklist for each day', ['[[Step 1]]', '[[Step 2]]', '[[Step 3]]', '[[Step 4]]'], 1, 'points'),
      RW('Track it this week', ['| Habit | Mon | Tue | Wed | Thu | Fri | Sat | Sun |', '| --- | --- | --- | --- | --- | --- | --- | --- |{flat}', '| [[Habit 1]] |   |   |   |   |   |   |   |', '| [[Habit 2]] |   |   |   |   |   |   |   |', '', 'Mark each day with {{G:Done}} or {{O:Skipped}}.'], 2),
      UL('If the day goes wrong', ['Do the [[smallest version]] of the routine instead of skipping it', 'Start again at the next step, not from the top', 'Note what got in the way and [[change one thing]]'], 2),
      NT(null, 'info', 'Review after two weeks', 'Look at what you actually kept. Remove what you skipped most, and add one new step.', 3),
    ],
  },
  {
    id: 'workout', name: 'Workout plan', icon: 'activity', title: '{Topic}: workout plan', sub: 'A plan for {audience}',
    ex: ['create a workout plan', 'write a weekly workout schedule', 'gym plan for', 'training plan for', 'exercise routine for', 'running plan for', 'plan my workouts', 'strength training plan', 'home workout plan', 'fitness plan for beginners', 'a 4 week training plan', 'stretching routine'],
    sections: [
      P(null, ['This plan is about {topic}. Its goal: [[what you want to be able to do in the end]].']),
      NT(null, 'warning', 'Stay safe', 'Check with a doctor before starting a new training plan if you have an injury or a health condition. Stop if something hurts in a sharp way.', 1),
      TB('Week at a glance', ['Day', 'Focus', 'Time', 'Done'], DAYS.map((d) => ['**' + d + '**', '[[Focus or rest]]', '[[Minutes]]', ' ']), 1),
      TB('Workout A', ['Exercise', 'Sets', 'Reps', 'Rest'], [['[[Exercise 1]]', '[[3]]', '[[10]]', '[[60 s]]'], ['[[Exercise 2]]', '[[3]]', '[[10]]', '[[60 s]]'], ['[[Exercise 3]]', '[[3]]', '[[10]]', '[[60 s]]']], 1),
      CK('Warm up', ['[[Light movement for 5 minutes]]', '[[Mobility for the joints you will use]]'], 2),
      CK('Cool down', ['[[Slow walk or easy movement]]', '[[Stretch the muscles you worked]]'], 2),
      RW('Progress log', ['| Date | Workout | How it felt | Next time |', '| --- | --- | --- | --- |{flat}', '| [[Date]] | [[Workout]] | {{G:Good}} | [[A little more]] |'], 2),
      UL('Rules of thumb', ['Add weight or reps slowly, one thing at a time', 'Rest days are part of the plan', 'Drink water and sleep enough'], 3),
    ],
  },
  {
    id: 'weekly', name: 'Weekly planner', icon: 'calendar', title: '{Topic}: weekly plan', sub: 'Plan the week for {audience}',
    ex: ['make a weekly planner', 'plan my week', 'weekly schedule for', 'week plan for', 'create a timetable', 'weekly timetable for', 'a schedule for the week', 'weekly to do planner', 'my schedule this week', 'plan the week for the team'],
    sections: [
      P(null, ['This is the plan for the week about {topic}. Keep three priorities and let everything else fit around them.']),
      CK('Top three priorities', ['[[Priority 1]]', '[[Priority 2]]', '[[Priority 3]]'], 1, 'points'),
      TB('The week', ['Day', 'Morning', 'Afternoon', 'Evening'], DAYS.map((d) => ['**' + d + '**', '[[Plan]]', '[[Plan]]', '[[Plan]]']), 1),
      NT(null, 'tip', 'Leave some space', 'Plan only about two thirds of your time. The rest is for surprises and rest.', 2),
      UL('Fixed commitments', ['[[Appointment or class]]', '[[Deadline]]'], 2),
      P('Review on Sunday', 'At the end of the week, write what went well, what did not, and one change for next week: [[your notes]].', 3),
    ],
  },
  {
    id: 'studyplan', name: 'Study schedule', icon: 'graduation', title: '{Topic}: study schedule', sub: 'A schedule for {audience}',
    ex: ['make a study schedule', 'exam revision timetable', 'study plan for my exams', 'revision plan for', 'plan my studying', 'study timetable for', 'create a study plan', 'a schedule to learn', 'learning plan for', 'prepare a revision schedule'],
    sections: [
      P(null, ['This schedule is for {topic}. The goal: [[what you want to know or pass]] by [[date]].']),
      TB('Subjects', ['Subject', 'Topics left', 'Priority', 'Exam or deadline'], [['[[Subject 1]]', '[[Topics]]', '{{R:High}}', '[[Date]]'], ['[[Subject 2]]', '[[Topics]]', '{{O:Medium}}', '[[Date]]'], ['[[Subject 3]]', '[[Topics]]', '{{G:Low}}', '[[Date]]']], 1),
      TB('Weekly timetable', ['Day', 'Session 1', 'Session 2', 'Rest'], DAYS.map((d) => ['**' + d + '**', '[[Subject]]', '[[Subject]]', '[[What I do to rest]]']), 1),
      NT(null, 'tip', 'Short sessions work best', 'Study for 25 to 50 minutes, then rest for 5 to 10. Test yourself instead of rereading.', 1),
      CK('Before the exam', ['[[Go through past papers]]', '[[Make a one page summary per subject]]', '[[Sleep well the night before]]'], 2),
      P('How I will know it works', 'I will check my progress every [[week]] by [[quizzing myself or doing a practice test]].', 3),
    ],
  },
  {
    id: 'meal', name: 'Meal plan', icon: 'tool', title: '{Topic}: meal plan', sub: 'Meals for {audience}',
    ex: ['create a meal plan', 'weekly meal plan for', 'meal prep plan', 'plan my meals', 'a menu for the week', 'healthy eating plan', 'dinner plan for the week', 'grocery and meal plan', 'family meal planner'],
    sections: [
      P(null, ['A simple plan for {topic}. Cook once, eat twice, and shop with a list.']),
      TB('The week', ['Day', 'Breakfast', 'Lunch', 'Dinner'], DAYS.map((d) => ['**' + d + '**', '[[Meal]]', '[[Meal]]', '[[Meal]]']), 1),
      CK('Shopping list', ['[[Vegetables and fruit]]', '[[Protein]]', '[[Grains and bread]]', '[[Dairy or alternatives]]', '[[Snacks and drinks]]'], 1, 'points'),
      NT(null, 'tip', 'Prep once', 'Wash and chop vegetables and cook a big batch of grains on one day. It makes the weekday meals fast.', 2),
      UL('Notes', ['[[Allergies or foods to avoid]]', '[[Budget for the week]]'], 2),
    ],
  },
  {
    id: 'chores', name: 'Cleaning schedule', icon: 'tool', title: '{Topic}: cleaning schedule', sub: 'Who does what, and when',
    ex: ['make a cleaning schedule', 'chore chart for', 'household chores plan', 'cleaning routine for the house', 'create a chore list', 'weekly cleaning plan', 'chore schedule for the family', 'office cleaning rota'],
    sections: [
      P(null, ['This schedule keeps {topic} clean with small jobs done often, so nothing piles up.']),
      CK('Every day', ['[[Wash the dishes]]', '[[Wipe the surfaces]]', '[[Tidy for five minutes]]'], 1, 'points'),
      TB('Every week', ['Job', 'Who', 'Day', 'Status'], [['[[Vacuum]]', '[[Name]]', '[[Day]]', '{{O:To do}}'], ['[[Bathroom]]', '[[Name]]', '[[Day]]', '{{O:To do}}'], ['[[Laundry]]', '[[Name]]', '[[Day]]', '{{G:Done}}']], 1),
      CK('Every month', ['[[Windows]]', '[[Fridge]]', '[[Under the furniture]]'], 2),
      NT(null, 'tip', 'Take turns', 'Swap the jobs every few weeks so nobody gets stuck with the one they like least.', 2),
    ],
  },
  {
    id: 'habit', name: 'Habit tracker', icon: 'check', title: '{Topic}: habit tracker', sub: 'Small steps, every day',
    ex: ['make a habit tracker', 'habit tracking sheet', 'track my habits', 'create a 30 day challenge', 'daily habit log', 'build a new habit plan', 'a habit plan for'],
    sections: [
      P(null, ['A habit sticks when it is small, clear and tied to something you already do. This tracker is for {topic}.']),
      TB('My habits', ['Habit', 'When', 'After I...', 'Reward'], [['[[Habit 1]]', '[[Time]]', '[[Existing habit]]', '[[Small reward]]'], ['[[Habit 2]]', '[[Time]]', '[[Existing habit]]', '[[Small reward]]']], 1),
      RW('This week', ['| Habit | Mon | Tue | Wed | Thu | Fri | Sat | Sun |', '| --- | --- | --- | --- | --- | --- | --- | --- |{flat}', '| [[Habit 1]] |   |   |   |   |   |   |   |', '| [[Habit 2]] |   |   |   |   |   |   |   |'], 1),
      NT(null, 'tip', 'Never miss twice', 'Missing one day is fine. Missing two starts a new habit: not doing it. Get back the next day, even with a tiny version.', 1),
      UL('Rules', ['Make it obvious: [[where you will see the reminder]]', 'Make it easy: [[the two minute version]]', 'Make it satisfying: [[how you will mark it done]]'], 2),
    ],
  },
  {
    id: 'goals', pa: 'sections', name: 'Goals and OKRs', icon: 'target', title: '{Topic}: goals', sub: 'What we want, and how we will know',
    ex: ['write goals for', 'set my goals for the year', 'create okrs for', 'quarterly goals for the team', 'goal setting plan', 'objectives and key results for', 'new year goals', 'personal goals plan', 'smart goals for'],
    sections: [
      P(null, ['These are the goals for {topic}. Each objective says what we want, and each key result says how we will measure it.']),
      RW('Objective 1', ['**[[What we want to achieve]]**', '', '| Key result | Target | Now | Status |', '| --- | --- | --- | --- |{flat}', '| [[Measurable result]] | [[Number]] | [[Number]] | {{O:On track}} |', '| [[Measurable result]] | [[Number]] | [[Number]] | {{O:On track}} |'], 1),
      RW('Objective 2', ['**[[What we want to achieve]]**', '', '| Key result | Target | Now | Status |', '| --- | --- | --- | --- |{flat}', '| [[Measurable result]] | [[Number]] | [[Number]] | {{R:Behind}} |'], 2),
      NT(null, 'tip', 'Aim high, keep it few', 'Two or three objectives with three key results each is plenty. If it is easy to reach, it is not an objective.', 1),
      CK('This month', ['[[First action]]', '[[Second action]]'], 2, 'points'),
      P('Check-ins', 'We will look at progress every [[week]] and score each key result honestly: {{G:Done}}, {{O:On track}} or {{R:Behind}}.', 2),
    ],
  },
  {
    id: 'budget', name: 'Budget', icon: 'chart', title: '{Topic}: budget', sub: 'Money in and money out',
    ex: ['create a budget', 'monthly budget for', 'budget plan for the event', 'household budget', 'make a budget spreadsheet', 'project budget for', 'savings plan', 'personal budget template', 'trip budget'],
    sections: [
      P(null, ['This budget covers {topic}. Write real numbers in the yellow chips, and the totals will tell you where you stand.']),
      TB('Money in', ['Source', 'Amount'], [['[[Income or funding]]', '[[0]]'], ['[[Other source]]', '[[0]]'], ['**Total in**', '[[Total]]']], 1),
      TB('Money out', ['Category', 'Planned', 'Actual', 'Difference'], [['[[Fixed costs]]', '[[0]]', '[[0]]', '[[0]]'], ['[[Everyday costs]]', '[[0]]', '[[0]]', '[[0]]'], ['[[Savings]]', '[[0]]', '[[0]]', '[[0]]'], ['**Total out**', '[[Total]]', '[[Total]]', '[[Total]]']], 1),
      NT(null, 'tip', 'Pay yourself first', 'Set the savings amount first, then plan the rest around it.', 1),
      P('Review', 'Compare planned and actual every [[month]], and move money between categories instead of ignoring the gap.', 2),
    ],
  },
  {
    id: 'event', pa: 'sections', name: 'Event plan', icon: 'calendar', title: '{Topic}: event plan', sub: 'Everything for the day',
    ex: ['plan an event', 'event plan for', 'party plan for', 'organize a wedding', 'plan a birthday party', 'conference plan for', 'run of show for', 'event checklist for the launch party', 'plan a school event', 'organize the fundraiser'],
    sections: [
      TB('Details', ['Item', 'Details'], [['**Event**', '{Topic}'], ['**Date and time**', '[[When]]'], ['**Place**', '[[Where]]'], ['**Guests**', '[[How many]]'], ['**Budget**', '[[Amount]]']], 1),
      P('Goal', 'The event is about {topic}. Success means [[what people should feel or do]].', 1),
      TB('Run of show', ['Time', 'What happens', 'Who'], [['[[17:00]]', '[[Doors open]]', '[[Name]]'], ['[[18:00]]', '[[Main part]]', '[[Name]]'], ['[[20:00]]', '[[Closing]]', '[[Name]]']], 1),
      CK('To do before the day', ['[[Book the place]]', '[[Send invitations]]', '[[Order food and drinks]]', '[[Plan the setup]]'], 1, 'points'),
      NT(null, 'warning', 'Plan for problems', 'Have a plan B for weather, late guests and anything that must work on the day: [[your backup plan]].', 2),
      P('After the event', 'Thank everyone, collect feedback and note what to change next time: [[your notes]].', 3),
    ],
  },
  {
    id: 'recipe', name: 'Recipe', icon: 'book', title: '{Topic}', sub: 'A recipe',
    ex: ['write a recipe for', 'recipe for', 'cooking instructions for', 'how to cook', 'write down my recipe', 'a recipe card for', 'bake'],
    sections: [
      TB('At a glance', ['Prep', 'Cook', 'Serves'], [['[[Minutes]]', '[[Minutes]]', '[[People]]']], 1),
      CK('Ingredients', ['[[Ingredient and amount]]', '[[Ingredient and amount]]', '[[Ingredient and amount]]'], 1, 'points'),
      OL('Method', ['[[Prepare the ingredients]]', '[[Cook or mix them]]', '[[Finish and serve]]'], 1, 'steps'),
      NT(null, 'tip', 'Chef note', '[[A tip that makes it better, or a good swap for an ingredient]].', 2),
      P('Storing', '[[How long it keeps and how to reheat it]].', 3),
    ],
  },
  {
    id: 'resume', name: 'Resume', icon: 'briefcase', title: '[[Your name]]', sub: '[[Your job title]] · [[email]] · [[city]]',
    ex: ['write my resume', 'create a cv', 'resume template', 'curriculum vitae', 'make a resume for', 'draft my cv', 'a resume for a'],
    sections: [
      P('Summary', ['[[Two sentences: who you are, what you do best, and what you are looking for]].']),
      RW('Experience', ['**[[Job title]]**, [[Company]] [[2022 to now]]', '', '- [[What you achieved, with a number]]', '- [[Another result]]', '', '**[[Previous job title]]**, [[Company]] [[2019 to 2022]]', '', '- [[What you achieved, with a number]]'], 1),
      RW('Skills', ['[[Skill 1]] · [[Skill 2]] · [[Skill 3]] · [[Skill 4]]'], 1),
      P('Education', '**[[Degree or course]]**, [[School]], [[Year]]', 1),
      NT(null, 'tip', 'Keep it to one page', 'Lead with results, use numbers, and cut anything older than ten years unless it matters for this job.', 2),
    ],
  },
  {
    id: 'newsletter', name: 'Newsletter', icon: 'mail', title: '{Topic}: newsletter', sub: '[[Issue number]] · [[Date]]',
    ex: ['write a newsletter', 'newsletter for', 'monthly newsletter about', 'company newsletter', 'create an email newsletter', 'school newsletter', 'club newsletter'],
    sections: [
      P(null, ['Hello [[name]]! This issue is about {topic}. Here is what is inside.']),
      RW('The big news', ['**[[Headline]]**', '', '[[Three sentences: what happened, why it matters, and what readers can do]].'], 1),
      RW(null, ['::divider{wavy|Also this month}'], 2),
      UL('Quick links', ['[[Link or update 1]]', '[[Link or update 2]]', '[[Link or update 3]]'], 1, 'points'),
      NT(null, 'info', 'Coming up', '[[Dates and events readers should put in their calendar]].', 2),
      P('Thanks', 'Thank you for reading! Reply to this email with [[what you want to see next]].', 2),
    ],
  },
  {
    id: 'social', name: 'Content calendar', icon: 'megaphone', title: '{Topic}: content calendar', sub: 'Posts for {audience}',
    ex: ['make a content calendar', 'social media plan for', 'posting schedule for', 'plan social posts for the month', 'content plan for', 'social media calendar', 'marketing calendar for the launch'],
    sections: [
      P(null, ['This calendar plans the posts about {topic}. One clear idea per post, and a call to action each time.']),
      TB('This week', ['Day', 'Platform', 'Post idea', 'Status'], [['**Monday**', '[[Platform]]', '[[Idea]]', '{{O:Idea}}'], ['**Wednesday**', '[[Platform]]', '[[Idea]]', '{{O:Idea}}'], ['**Friday**', '[[Platform]]', '[[Idea]]', '{{G:Scheduled}}']], 1),
      UL('Content pillars', ['[[Teach something]]', '[[Show behind the scenes]]', '[[Share a result or story]]'], 1, 'points'),
      NT(null, 'tip', 'Batch it', 'Write and design a week of posts in one sitting, then schedule them.', 2),
      CK('Before posting', ['[[Check the facts and the spelling]]', '[[Add a clear call to action]]', '[[Pick the best time]]'], 2),
    ],
  },
  {
    id: 'sop', pa: 'sections', name: 'Procedure (SOP)', icon: 'shield', title: '{Topic}: procedure', sub: 'How we do it, every time',
    ex: ['write a standard operating procedure', 'sop for', 'process document for', 'create a procedure for', 'step by step process for', 'write the process for onboarding', 'document our workflow for', 'runbook for'],
    sections: [
      TB('About this procedure', ['Item', 'Details'], [['**Purpose**', '[[Why this exists]]'], ['**Owner**', '[[Name or team]]'], ['**Applies to**', '[[Who follows it]]'], ['**Last updated**', '[[Date]]']], 1),
      OL('Steps', ['[[First step, starting with a verb]]', '[[Second step]]', '[[Third step]]', '[[Check the result]]'], 1, 'steps'),
      NT(null, 'warning', 'Do not skip', '[[The step that causes the most problems when it is missed]].', 1),
      TB('Who does what', ['Role', 'Responsibility'], [['[[Role]]', '[[What they do]]'], ['[[Role]]', '[[What they do]]']], 2),
      RW('Version history', ['| Version | Date | Change |', '| --- | --- | --- |{flat}', '| {{+B:1.0}} | [[Date]] | First version |'], 3),
    ],
  },
  {
    id: 'bug', name: 'Bug report', icon: 'tool', title: '{Topic}: bug report', sub: 'What is broken, and how to see it',
    ex: ['write a bug report', 'bug report for', 'report an issue with', 'issue template for', 'describe a bug in', 'file a bug about'],
    sections: [
      TB('Summary', ['Item', 'Details'], [['**Severity**', '{{R:High}}'], ['**Found in**', '[[Version or page]]'], ['**Environment**', '[[Browser, system, device]]']], 1),
      OL('Steps to reproduce', ['[[Go to...]]', '[[Click...]]', '[[See the problem]]'], 1, 'steps'),
      P('What I expected', '[[What should happen]].', 1),
      P('What happened', '[[What happens instead, with the exact error text]].', 1),
      NT(null, 'tip', 'Add a picture', 'A screenshot or a short recording often saves a long explanation.', 2),
    ],
  },
  {
    id: 'retro', name: 'Retrospective', icon: 'history', title: '{Topic}: retrospective', sub: 'What we learned',
    ex: ['write a retrospective', 'retro for the sprint', 'lessons learned for', 'post mortem for', 'project review for', 'what went well and what to improve', 'team retrospective on', 'after action review'],
    sections: [
      P(null, ['This is a look back at {topic}. The goal is to learn, not to blame.']),
      UL('What went well', ['[[Something we should keep doing]]', '[[Another win]]'], 1, 'points'),
      UL('What did not go well', ['[[A problem and what caused it]]', '[[Another problem]]'], 1),
      TB('Actions', ['Action', 'Owner', 'By when', 'Status'], [['[[One change we will make]]', '[[Name]]', '[[Date]]', '{{O:To do}}'], ['[[Another change]]', '[[Name]]', '[[Date]]', '{{O:To do}}']], 1),
      NT(null, 'tip', 'Pick fewer actions', 'Two actions that really happen beat ten that are forgotten.', 2),
    ],
  },
  {
    id: 'onboarding', name: 'Onboarding plan', icon: 'users', title: '{Topic}: onboarding plan', sub: 'The first 90 days',
    ex: ['write an onboarding plan', 'new hire plan for', '30 60 90 day plan', 'onboarding checklist for', 'welcome plan for a new employee', 'first week plan for', 'plan for a new team member'],
    sections: [
      P(null, ['Welcome! This plan helps a new person settle into {topic} with clear goals for each stage.']),
      CK('Before day one', ['[[Accounts and equipment ready]]', '[[Welcome message sent]]', '[[Buddy chosen]]'], 1),
      RW('First 30 days: learn', ['{{B:30 days}}', '', '- [[Meet the team and learn the tools]]', '- [[Finish the first small task]]'], 1),
      RW('Days 31 to 60: contribute', ['{{O:60 days}}', '', '- [[Own a small project]]', '- [[Share one thing you noticed]]'], 2),
      RW('Days 61 to 90: lead', ['{{G:90 days}}', '', '- [[Run something end to end]]', '- [[Agree goals for the next quarter]]'], 2),
      NT(null, 'tip', 'Check in often', 'Meet weekly for the first month. Ask what is confusing before it becomes a problem.', 2),
    ],
  },
  {
    id: 'brief', name: 'Project brief', icon: 'target', title: '{Topic}: brief', sub: 'One page to align everyone',
    ex: ['write a project brief', 'creative brief for', 'design brief for', 'brief for the campaign', 'project summary for the client', 'kickoff brief'],
    sections: [
      TB('At a glance', ['Item', 'Details'], [['**Project**', '{Topic}'], ['**Owner**', '[[Name]]'], ['**Deadline**', '[[Date]]'], ['**Audience**', '{audience}']], 1),
      P('Background', 'Why this project exists: [[the problem or chance]].', 1),
      UL('Goals', ['[[Goal 1]]', '[[Goal 2]]'], 1, 'points'),
      UL('Deliverables', ['[[What will be made]]', '[[What will be handed over]]'], 1),
      NT(null, 'warning', 'Out of scope', '[[What this project will not do]].', 2),
      P('Tone and style', '[[Words that describe how it should feel]].', 2),
    ],
  },
  {
    id: 'swot', name: 'SWOT analysis', icon: 'columns', title: '{Topic}: SWOT analysis', sub: 'Strengths, weaknesses, opportunities, threats',
    ex: ['make a swot analysis', 'swot for', 'strengths and weaknesses of', 'analyze the strengths weaknesses opportunities and threats of', 'swot analysis of my business'],
    sections: [
      P(null, ['A SWOT looks at what is inside our control (strengths and weaknesses) and what is outside it (opportunities and threats) for {topic}.']),
      RW('The four boxes', ['| {{G:Strengths}} | {{R:Weaknesses}} |', '| --- | --- |{flat}', '| [[What we do well]] | [[What we lack]] |', '| [[Another strength]] | [[Another weakness]] |', '', '| {{B:Opportunities}} | {{O:Threats}} |', '| --- | --- |{flat}', '| [[What we could use]] | [[What could hurt us]] |', '| [[Another opportunity]] | [[Another threat]] |'], 1),
      CK('What we will do', ['[[Use a strength on an opportunity]]', '[[Fix the weakness that matters most]]'], 1),
      NT(null, 'tip', 'Be specific', 'Write facts you can check, not feelings. "Replies in under one hour" beats "good support".', 2),
    ],
  },
  {
    id: 'decision', name: 'Decision record', icon: 'help', title: '{Topic}: decision', sub: 'What we chose and why',
    ex: ['write a decision record', 'decision document for', 'adr for', 'compare options and decide on', 'decision log for', 'document the decision about'],
    sections: [
      TB('Status', ['Item', 'Details'], [['**Status**', '{{O:Proposed}}'], ['**Decided by**', '[[Names]]'], ['**Date**', '[[Date]]']], 1),
      P('Context', 'We need to decide about {topic} because [[the situation]].', 1),
      TB('Options', ['Option', 'Good', 'Bad'], [['**[[Option A]]**', '[[Benefit]]', '[[Cost]]'], ['**[[Option B]]**', '[[Benefit]]', '[[Cost]]']], 1),
      P('Decision', 'We chose [[option]] because [[the main reason]].', 1),
      UL('Consequences', ['[[What gets easier]]', '[[What gets harder]]'], 2),
    ],
  },
  {
    id: 'interview', name: 'Interview plan', icon: 'users', title: '{Topic}: interview plan', sub: 'Questions and scoring',
    ex: ['write interview questions for', 'interview plan for', 'interview guide for', 'questions to ask a candidate', 'prepare for an interview about', 'user interview script for'],
    sections: [
      P(null, ['This plan is for the conversation about {topic}. Ask the same questions of everyone so the answers can be compared.']),
      OL('Questions', ['[[Tell me about yourself and what led you here]]', '[[Describe a time you handled...]]', '[[What would you do if...]]', '[[What questions do you have for us?]]'], 1, 'points'),
      TB('Scoring', ['Area', 'What good looks like', 'Score (1 to 5)'], [['[[Skill]]', '[[A clear sign]]', '[[ ]]'], ['[[Skill]]', '[[A clear sign]]', '[[ ]]']], 1),
      NT(null, 'tip', 'Listen more than you talk', 'Aim to speak about a quarter of the time. Write notes while they talk.', 2),
    ],
  },
  {
    id: 'notes', name: 'General document', icon: 'file', title: '{Topic}', sub: 'Draft for {audience}',
    ex: ['write a document about', 'make a page about', 'create a doc on', 'write something about', 'draft a document for', 'write up', 'summary of', 'overview of', 'notes about', 'brief on', 'one pager on'],
    sections: [
      P('Summary', ['This page is about {topic}. In short: [[the main point in one or two sentences]].']),
      UL('Key points', ['[[Point 1]]', '[[Point 2]]', '[[Point 3]]'], 1, 'points'),
      P('Details', 'Write the detail here, one idea per paragraph. Put the most important idea first.', 2),
      CK('Next steps', ['[[Next step]]', '[[Next step]]'], 2),
    ],
  },
];

// Letters have their own shapes
export const LETTERS = {
  cover: { name: 'Cover letter', words: ['cover letter', 'application letter', 'job application'], body: (s) => ([
    'Dear [[hiring manager\'s name]],', '',
    s.formal ? 'I am writing to apply for the position of [[job title]] at [[company]].' : 'I would like to apply for the [[job title]] role at [[company]].',
    '', 'Why me:', '',
    ...(s.points.length ? s.points.map((p) => '- ' + cap(p)) : ['- [[A skill the job needs, with one example of using it]]', '- [[A result you are proud of, with the facts]]', '- [[Why you want this role at this company]]']),
    '', s.formal ? 'I would welcome the chance to discuss how I can contribute. Thank you for your time and consideration.' : 'I would love to talk about how I can help. Thank you for reading.', '',
    s.formal ? 'Yours sincerely,' : 'Best wishes,', '[[Your name]]', '[[Your contact details]]']) },
  email: { name: 'Email', words: ['email', 'e-mail', 'message'], body: (s) => ([
    '**Subject:** [[A clear subject about ' + s.topic + ']]', '',
    s.formal ? 'Dear [[name]],' : 'Hi [[name]],', '',
    'I am writing about ' + s.topic + '. [[The one thing you need or want them to know]].', '',
    ...(s.points.length ? s.points.map((p) => '- ' + cap(p)) : ['- [[Detail 1]]', '- [[Detail 2]]']), '',
    'Could you [[the action you want]] by [[date]]?', '',
    s.formal ? 'Kind regards,' : 'Thanks,', '[[Your name]]']) },
  thanks: { name: 'Thank-you letter', words: ['thank you', 'thanks', 'thank-you', 'gratitude'], body: (s) => ([
    s.formal ? 'Dear [[name]],' : 'Hi [[name]],', '',
    'Thank you for ' + s.topic + '. [[Say what they did and what it meant to you]].', '',
    'Because of it, [[the result or what you were able to do]].', '',
    s.formal ? 'With sincere thanks,' : 'Thanks again,', '[[Your name]]']) },
  complaint: { name: 'Letter of complaint', words: ['complaint', 'complain', 'dispute'], body: (s) => ([
    'Dear [[name or team]],', '',
    'I am writing to complain about ' + s.topic + '. [[When it happened and what you bought or booked]].', '',
    '**What went wrong**', '',
    ...(s.points.length ? s.points.map((p) => '- ' + cap(p)) : ['- [[The problem, with dates]]', '- [[What you already tried]]']), '',
    '**What I would like you to do:** [[the fix you want, by what date]].', '',
    'I have attached [[receipts, photos or reference numbers]]. I look forward to your reply.', '',
    'Yours sincerely,', '[[Your name]]']) },
  letter: { name: 'Letter', words: [], body: (s) => ([
    s.formal ? 'Dear [[name]],' : 'Hi [[name]],', '',
    'I am writing to you about ' + s.topic + '. [[Say why you are writing in one sentence]].', '',
    ...(s.points.length ? s.points.map((p) => '- ' + cap(p)) : ['[[The main details, in short paragraphs]]']), '',
    'Please [[what you would like them to do]]. Thank you for your time.', '',
    s.formal ? 'Yours sincerely,' : 'Best wishes,', '[[Your name]]']) },
};
function cap(s) { s = String(s || '').trim(); return s ? s[0].toUpperCase() + s.slice(1) : s; }

// words used to turn a short request into an example sentence while training
export const TOPICS = ['a community garden', 'the spring product launch', 'our new website', 'the Q3 budget', 'a mobile app for runners', 'remote work', 'climate change in coastal cities', 'a school science fair', 'the office move', 'customer support', 'a podcast', 'the history of jazz', 'a charity bake sale', 'our open source library', 'photosynthesis', 'the city council vote', 'a team offsite', 'a coffee shop', 'online privacy', 'the sales dashboard', 'the Roman Empire', 'a wedding', 'a data migration', 'learning to code', 'public transport', 'a book club', 'machine learning basics', 'the annual conference', 'safety on the construction site', 'a newsletter for parents', 'neighborhood recycling', 'a new onboarding process', 'a student exchange program', 'electric cars', 'the user research findings', 'a hackathon', 'a volunteer day', 'water conservation', 'our brand guidelines', 'a trip to Lisbon'];
export const VERBS = ['write', 'draft', 'create', 'make', 'prepare', 'put together', 'generate', 'compose', 'I need', 'can you write', 'please write', 'could you draft', 'help me write', 'I want', 'build me', 'start'];
export const ARTICLES = ['a', 'an', 'the', 'my', 'our', 'some', ''];
