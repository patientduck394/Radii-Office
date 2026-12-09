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
