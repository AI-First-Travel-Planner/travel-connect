# Trip-creation input flow in five dedicated trip-planning apps

Accessed 2026-12-12. Evidence labels used below:

- **[SEEN-LIVE]**: opened in a browser at a 412x915 mobile viewport on 2026-12-12. This is the mobile *website*, not the native Android app.
- **[SEEN-SHOT]**: read from a screenshot (App Store listing, or the ScreensDesign gallery). App Store shots are marketing composites. ScreensDesign shots show iOS, carry no app version, and the page shows only "© 2026".
- **[TEXT]**: stated in a page that was fetched and read.
- **[SNIPPET]**: known only through a search-engine extract, because the page itself returned HTTP 403. Lower confidence.
- **[OLDER]**: before 2025.

No app was installed. Nothing here was verified on a native Android screen. No swap to Roadtrippers or TripIt was made; Tripadvisor is the weakest of the five (see its section).

| App | Pattern | Fields confirmed | Required | Input controls confirmed | Evidence strength |
|---|---|---|---|---|---|
| Wanderlog | One short form, then an empty plan | Destination(s), dates, tripmates, privacy | Destination only | Search list, range calendar, "+" for another destination | Strong (mobile web) |
| Polarsteps | One scrolling form sheet, then suggested stops on a map | Destinations, trip direction, start/end point, type of travel, (duration, companions, note: from text) | Not verified | Removable chip + "+", two-way segment, icon tile grid, nights stepper after generation | Good, partial (form bottom not visible) |
| Layla | Guided chat with progress bar | Destination, who, when, how long; budget per text only | Not verified | Photo cards, quick-reply chips, free text, voice | Medium |
| Mindtrip | Open chat/voice plus a separate preference profile | Destination, dates, travellers, interests, budget (text, not as fields) | Not verified | Text, voice, preference quiz with sliders | Weak for the trip-creation screen |
| Tripadvisor | Four-question wizard (2024); conversational assistant (now) | Destination, dates or length, companions, interests | Not verified | Suggested interests + free text; others not verified | Weak and older |

## Wanderlog

### Takeaway
One form with three short rows and one button. Only the destination is required. It leads to an empty, editable plan; AI is an optional helper inside the plan, not part of creation.

### Cited Findings
**Steps and fields**
- Mobile app steps per Wanderlog's blog: tap the plus icon at the bottom of the home page, choose "Trip Plan", enter destination and start/end dates, optionally "Invite a Tripmate", optionally choose privacy (Public, Friends, Private), tap "Start Planning". [TEXT, page date not shown] — [Wanderlog blog](https://wanderlog.com/blog/?p=1031)
- Mobile web form, top to bottom: title "Plan a new trip"; "Where to?" with placeholder "e.g. Paris, Hawaii, Japan"; "Dates (optional)" with Start date and End date in one box; "+ Invite tripmates" on the left and a "Friends" privacy dropdown on the right; coral pill button "Start planning"; small text link "Or write a new guide". [SEEN-LIVE] — [Wanderlog create form](https://wanderlog.com/plan/create)
- The form has no budget, interests, pace, transport or traveller-count field. [SEEN-LIVE] — [Wanderlog create form](https://wanderlog.com/plan/create)

**Controls**
- Pressing the button with no destination keeps the user on the form and shows red text right under the field: "Choose a destination to start planning". The button stays enabled; it is not greyed out. [SEEN-LIVE] — [Wanderlog create form](https://wanderlog.com/plan/create)
- Tapping the destination field opens a full-screen text search. Each result row has the place name, the region/country beneath, and a type tag on the right ("City", "District"). No photos. [SEEN-LIVE] — [Wanderlog create form](https://wanderlog.com/plan/create)
- After one destination is picked, a round "+" appears inside the field; tapping it reopens the empty search to add another (the button is named "addMoreButton" in the page code). [SEEN-LIVE] — [Wanderlog create form](https://wanderlog.com/plan/create)
- Dates open a single-month calendar dropdown with previous/next arrows and a "Clear dates" action. No flexible-date, month or number-of-days option was visible. [SEEN-LIVE] — [Wanderlog create form](https://wanderlog.com/plan/create)

**After the button**
- Web only: a "Sign up to save your trip" dialog appears after the form is filled, with a "Skip and sign up later" link. After that comes a plain spinner with "We're loading your page; it should just take a moment." [SEEN-LIVE] — [Wanderlog create form](https://wanderlog.com/plan/create)
- The new plan opened with an "Add some places" prompt, recommended places, a budgeting block starting at 0, and "Add trip dates" where dates had been skipped. The itinerary section said it was empty. A five-step coach-mark tour covered the screen ("1 of 5 ... Next tip"). [SEEN-LIVE, guest test trip] — [Wanderlog create form](https://wanderlog.com/plan/create)
- AI is offered later, inside the plan: auto-fill days with top-reviewed places, and an AI Assistant. [TEXT, accessed 2026-12-12] — [Wanderlog trip planner AI](https://wanderlog.com/trip-planner-ai)
- In a hands-on test on 2026-09-16 (desktop browser), the assistant produced four days and mapped places, but the itinerary stayed empty until the user moved dates and places into it; the tester called this "either friction or useful control". [TEXT] — [Macaron comparison](https://macaron.im/blog/best-ai-trip-planners)

**Visual**
- Form: white, outlined fields, one coral accent, no imagery. [SEEN-LIVE] — [Wanderlog create form](https://wanderlog.com/plan/create)
- Inside a plan: photo header with an overlapping white card holding trip name, date range, avatars and Share; map with numbered pins above a bottom sheet. [SEEN-SHOT, listing v2.232 of 2026-12-11] — [App Store](https://apps.apple.com/us/app/wanderlog/id1476732439)

**Reviews**
- Praise: "I select my destination, then points of interest and it creates suggested routes efficiently" (2026-10-31, 5 stars). Several reviews praise multi-city trips (e.g. 7 cities in 20 days, 2026-11-15). — [App Store review feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1476732439/sortby=mostrecent/json)
- Complaint: an account wall at the front of the app and a bad sign-up process (2026-09-21, 1 star). — [App Store review feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1476732439/sortby=mostrecent/json)
- Complaints on Android: non-stop pop-up tips within the first 30 minutes; another user found "the endless questions it asked ... excessive, intrusive, and unnecessary". Review dates not captured. — [Google Play](https://play.google.com/store/apps/details?id=com.wanderlog.android&hl=en&gl=US)

### Inferences
- Wanderlog can afford to ask so little because its result is an empty plan. An app that must generate from a budget has to ask more.
- Same-name places are a real risk. In the live test a keyboard selection landed on Lisbon, Iowa, and the plan filled with Cedar Rapids suggestions with no confirmation of which Lisbon. The region line and type tag help only if the user looks. A fixed short list of destinations avoids this.
- A button that stays enabled and shows an inline message explains what is missing better than a greyed-out one.

### Gaps
- Native Android form not seen; the blog's steps match the web form, but the layout may differ. The "endless questions" in the review may refer to app onboarding: not verified.
- Maximum number of destinations: not verified.

## Polarsteps

### Takeaway
The closest match to this project's use case: a single scrolling sheet titled "Get a personalized trip plan" with sectioned inputs and a sticky "Generate itinerary" button. Results appear as suggested stops on a map that the user accepts or rejects one at a time.

### Cited Findings
**Two stages: create the trip, then ask for AI**
- Creating a trip: tap "+ Add trip" on the profile page, enter a trip name and start date; end date can be "I don't know yet"; dates can be changed later in Settings. [SNIPPET, undated] — [Polarsteps support](https://support.polarsteps.com/article/250-how-to-create-a-trip-or-planned-trip)
- The AI builder is opened from the trip's "Plan" view. With no planned steps the button reads "Get a personalized itinerary"; with one or two it reads "Personalize"; with three or more it is unavailable. It works in two stages: build a preference profile, then suggest destinations. Users without past trips are asked for more information. A final free-text note can be added before generating. [SNIPPET, undated] — [Polarsteps support](https://support.polarsteps.com/hc/en-us/articles/27170922889874-How-do-I-use-the-AI-powered-itinerary-builder-to-plan-my-trip)

**Form order and controls, as visible in one screenshot** [SEEN-SHOT, iOS, © 2026, version not stated] — [ScreensDesign](https://screensdesign.com/showcase/polarsteps), [image](https://media.screensdesign.com/avs-pp-640/1dfc7bd04eb441f58b2e989fe309ef6b.webp)
1. Title "Get a personalized trip plan", round close button at top right.
2. "Destinations", helper text "Countries, states and regions": a removable chip with flag and name ("United Kingdom ×"), followed by a round "+" button.
3. "Trip direction": two-way segmented control, "Round Trip" (selected) or "One way", with a "Start and end destination" field under it.
4. "Type of travel", helper text "Choose one": grid of icon tiles, three per row. "No preference" is preselected; then Cycling, Road, Hiking, Rail and Boat trip. The grid is cut off below.
5. Sticky crimson button "Generate itinerary" with a sparkle icon, overlapping the scrolling content.

**Other inputs stated in text**
- "Who's joining, your travel style, and how long you're going for" are inputs. [SNIPPET] — [Polarsteps travel planner](https://www.polarsteps.com/travel-planner)
- Users can state must-sees, things to avoid and companions; past trips are used only with opt-in. [TEXT, undated] — [Polarsteps AI trip planner](https://www.polarsteps.com/travel-planner/ai-trip-planner)
- Set start and end points, pick transport modes, add "Travel DNA". [TEXT; page stamped 2026-10-15 but titled "Planning Update 2025"] — [Polarsteps release page](https://news.polarsteps.com/releases/planning-update-2025)
- The feature is opt-in and live on iPhone and Android. [TEXT, stamped 2026-10-15] — [Polarsteps AI itineraries](https://news.polarsteps.com/releases/ai-itineraries)

**Result and editing**
- Map on the top half, bottom sheet below. A header row shows start date and a "32 nights" button. Each stop is a card with round-cornered photo, order number, name, date range and a "− 4 nights +" stepper, with a small "+" between stops. An AI suggestion ("Siem Reap, 2 nights") sits in the same list but in a pink/orange gradient with a sparkle and an "Add" button. [SEEN-SHOT, listing v10.24.0 of 2026-12-07] — [App Store](https://apps.apple.com/us/app/polarsteps/id947925763)
- Tapping a suggestion shows why it was recommended; the user keeps it or swipes it away. [SNIPPET] — [Polarsteps support](https://support.polarsteps.com/hc/en-us/articles/27170922889874-How-do-I-use-the-AI-powered-itinerary-builder-to-plan-my-trip)
- The gallery says AI planning is shown with a "loading sequence"; its content is not described. [TEXT] — [ScreensDesign](https://screensdesign.com/showcase/polarsteps)

**Visual**
- Form: soft pink gradient fading to pale grey, white rounded section cards, dark navy headings, light-blue selected state, crimson main button, line icons and no photos. [SEEN-SHOT] — [image](https://media.screensdesign.com/avs-pp-640/1dfc7bd04eb441f58b2e989fe309ef6b.webp)
- Onboarding question "What are you up to?" uses full-width checkbox rows with an emoji per option over a blurred globe. [SEEN-SHOT] — [image](https://media.screensdesign.com/avs-pp-640/cf781dcd5da34858b7fdc0f70267d9b3.webp)

**Reviews**
- Praise: suggests places and lengths of stay, public-transport option between stops, UI "doesn't feel too crowded or overwhelming" (2026-11-23, 4 stars). — [App Store review feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=947925763/sortby=mostrecent/json)
- Complaint: "Creating an itinerary is needlessly tedious. Too many clicks" (2026-08-30, 2 stars). Another could not enter several stays at the same hotel or planned train travel (2026-08-20, 2 stars). — [App Store review feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=947925763/sortby=mostrecent/json)

### Inferences
- A preselected "No preference" makes an optional field skippable without a Skip button, and shows the user what will be assumed.
- Visually separating AI suggestions from user-chosen stops is directly relevant to a "AI proposes, user decides" principle.
- Nights per stop as a stepper after generation avoids asking for it up front when there are several destinations.

### Gaps
- Lower part of the form (duration, companions, note) and which fields are required: not verified visually.
- No budget field was found in any source.
- Loading screen content: not verified.

## Layla (layla.ai)

### Takeaway
A chat with guard rails: free text first, then a short list of missing details, with photo cards, quick-reply chips and a progress bar. The biggest complaints concern lost work, forgotten instructions and a paywall or sign-up after the effort is spent.

### Cited Findings
**Entry**
- Mobile web home: multi-line text box with example prompt "Japan with my parents and kids, Tokyo to Kyoto by train, slow pace.", a microphone button, and a lilac "Start planning" button that is disabled while empty. Two chips sit below: "Create a new trip" and "Inspire me where to go". [SEEN-LIVE] — [Layla](https://layla.ai/)
- On the web, "Create a new trip" or submitting a prompt opens an account dialog ("Create an account to save your trip and pick up right where you left off", "No card, no subscription") before any planning question. [SEEN-LIVE] — [Layla](https://layla.ai/)

**Questions and controls**
- Onboarding in the app is listed as 16 steps. [TEXT, © 2026] — [ScreensDesign](https://screensdesign.com/showcase/layla-ai-trip-planner)
- Chat screen: back arrow and lilac progress bar at about half; horizontal carousel of tall photo cards (flag, city, country, then date, temperature and flight price, e.g. "Jul 17, 31°, $537"); assistant avatar and message: "I need a few details: **Who's coming along** ... **When** are we thinking of heading out? ... **how long** ..."; quick-reply chips "Tokyo and Kyoto", "Osaka for food", "Surprise me!"; text box "Tell me where you'd like to travel". Three questions arrive in one message. [SEEN-SHOT, iOS] — [image](https://media.screensdesign.com/avs-pp-640/08923c5af259455ea017757e0ef8e548.webp), [gallery](https://screensdesign.com/showcase/layla-ai-trip-planner)
- A review says Layla confirms departure airport, exact dates and preferences before generating, and that a budget can be entered and is remembered. [TEXT, published 2026-04-17, updated 2026-11-27; testing method not explained] — [Real Journey Travels](https://www.realjourneytravels.com/layla-ai-review/)

**Waiting, result, editing**
- Waiting time is reported inconsistently within one review: "a few seconds after you finish answering" and "just a few minutes". [TEXT] — [Real Journey Travels](https://www.realjourneytravels.com/layla-ai-review/)
- Result tabs: Itinerary, Route, Transport, Stays, Activities. [TEXT] — [ScreensDesign](https://screensdesign.com/showcase/layla-ai-trip-planner)
- Editing is through chat; the same review says continued tweaking needs Premium. [TEXT] — [Real Journey Travels](https://www.realjourneytravels.com/layla-ai-review/)
- A paywall headed "One last step to unlock your trip" comes after the first trip is built, showing the user's own route map above the plan prices, with a Skip link. [SEEN-SHOT] — [image](https://media.screensdesign.com/avs-pp-640/4102995bf84546f9ad5adbc00240fbad.webp)

**Visual**
- Off-white background, lilac accent, near-black plum buttons, large destination photos, a human-faced assistant avatar. [SEEN-SHOT / SEEN-LIVE] — [gallery](https://screensdesign.com/showcase/layla-ai-trip-planner), [Layla](https://layla.ai/)

**Reviews** (all from the [App Store review feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6758730467/sortby=mostrecent/json))
- Praise: "I answered a few short questions and got amazing recommendations ... with a whole plan and explanation and videos" (2026-05-10, 5 stars).
- Complaints: "forgets information during the chat" (2026-08-06, 1 star); crashed and lost chat and itinerary (2026-07-09, 1 star); freezes with "the circle of death for hours" (2026-07-04, 1 star); would not keep the user's own hotels despite repeated requests (2026-06-10, 3 stars).
- On Android: pushes back on specific instructions and makes errors in costs and totals. Date not captured. — [Google Play](https://play.google.com/store/apps/details?id=ai.layla.android.app&hl=en&gl=US)

### Inferences
- The progress bar addresses the main weakness of chat: the user cannot tell how many questions remain.
- The "forgets information" complaints suggest keeping entered values visible as editable fields instead of only in conversation history.
- Cost-total errors matter for a budget-led product; totals should be computed, not generated.

### Gaps
- Later chat turns, how budget is asked, whether a calendar appears, any summary before generating, and the waiting screen: not verified.

## Mindtrip

### Takeaway
No fixed wizard was found. The product is chat and voice first, with travel preferences kept in a separate reusable profile. There is no Android app yet.

### Cited Findings
- Platforms: web and iOS; "A Mindtrip Android app is coming soon". [TEXT, last updated 2026-12-02] — [What Mindtrip Does](https://mindtrip.ai/what-mindtrip-does). Some directories claim Android exists; the official page contradicts them.
- Users use natural language "rather than relying on traditional search filters or forms". Itineraries are based on destination, dates, interests, budget, companions and other preferences, then refined by conversation, adding/removing places or reordering. [TEXT, 2026-12-02] — [What Mindtrip Does](https://mindtrip.ai/what-mindtrip-does)
- Preferences are collected separately by answering questions on how the user likes to travel, where they have been, accommodation and dining, and are remembered across trips. [TEXT, 2026-12-02] — [What Mindtrip Does](https://mindtrip.ai/what-mindtrip-does)
- App home: category chips (Stays, Flights, Restaurants, Trips), a large round voice button, "Tell me a bit about how you like to travel", and a bottom bar with Home, Chat, Trips, Explore, Profile. Hero screen shows an "Ask anything..." box with plus, microphone and voice buttons. [SEEN-SHOT, listing v24.1 of 2026-12-10, marketing composite] — [App Store](https://apps.apple.com/us/app/mindtrip/id6503107567)
- Waiting: the chat shot shows "Thinking longer" and a card "Mindtrip is browsing: American, Delta ...", which names what is being checked. This is for booking, not itinerary generation. [SEEN-SHOT] — [App Store](https://apps.apple.com/us/app/mindtrip/id6503107567)
- The travel quiz used sliding scales to rank preferences. [SNIPPET, OLDER, 2024; the article itself returned 403 or was not opened] — [Axios](https://www.axios.com/2024/07/31/ai-trip-planner-travel-itinerary-mindtrip), [TravelAwaits](https://www.travelawaits.com/3005771/inside-new-travel-ai-mindtrip/)
- A user (June 2025) started from an open "ask anything" chat; quiz answers were sometimes unavailable to the AI, entered items were sometimes dropped, and the same five restaurants kept returning. [TEXT, 2025-06-09] — [Business Insider via AOL](https://www.aol.com/used-ai-platform-plan-honeymoon-130202920.html)
- Given a full written brief on desktop (2026-09-16), it set the correct dates and traveller count, filled a map and added 23 items. [TEXT] — [Macaron comparison](https://macaron.im/blog/best-ai-trip-planners)
- Generation time reported as about 6 minutes for one city and 8-12 minutes for several. [TEXT, 2026-04-29; low-confidence site, test method not checkable] — [TechYorker](https://techyorker.com/?p=666808)
- Complaints: adding a trip "only allows you to put in one destination", and the chat "took forever to generate anything and then said it failed"; after a restart the answer was there (2026-03-27, 3 stars). Leaving the app lost the plan and the chat (2026-07-07, 1 star). — [App Store review feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6503107567/sortby=mostrecent/json)
- Visual: black and white interface, large photography, and saturated blue/rust panels in the store listing. [SEEN-SHOT] — [App Store](https://apps.apple.com/us/app/mindtrip/id6503107567)

### Inferences
- The "add a trip" review implies a form with one destination field exists, but its layout is unknown.
- Reports of "failed, but the result was there after restart" support treating generation as a server job whose status is re-read when the app reopens.

### Gaps
- Number of steps, field order, required fields, date and budget controls, and the pre-generation summary: not verified. The web chat page did not render without login.

## Tripadvisor Trips / AI trip builder

### Takeaway
The best-documented version is an older four-question sequence: where, when, who, what. The current native mobile flow could not be verified.

### Cited Findings
- **[OLDER, updated 2024-03-05]** Four questions in order: "Where do you want to go?" ("The world is your oyster!"); "When do you want to go?" with specific dates *or* only a trip length; "Who's coming with you?" with solo, partner, friends or family; "How do you want to spend your time?" with suggestions such as "must-see attractions", "great food", "museums", plus typing your own ("nightlife"). The author ends with "And that's it!". No budget, pace or transport question is mentioned. [TEXT] — [Business Insider via Yahoo](https://ca.news.yahoo.com/tried-tripadvisors-free-ai-tool-123101378.html)
- The same review describes the result: add attractions, ask for more by category, drag items to reorder or change day, and a map the author found the most useful part. [TEXT, OLDER] — [Yahoo](https://ca.news.yahoo.com/tried-tripadvisors-free-ai-tool-123101378.html)
- **[OLDER, 2023-07-19]** Launch: inputs were destination, dates, travel group and activity types; itinerary "in just a few seconds"; US only, desktop and mobile web, native app planned. [TEXT] — [Hospitality Net](https://www.hospitalitynet.org/news/4117380/tripadvisor-launches-ai-powered-travel-planning-product)
- Current: an AI assistant page describes three steps (tell it about the trip, get picks, save the itinerary); it asks follow-up questions on where, dates and who is coming; usable without an account, sign-in needed to save. [SNIPPET, undated, accessed 2026-12-12] — [Tripadvisor AI assistant](https://www.tripadvisor.com/AIAssistant)
- The current app description only says "Create an itinerary in seconds with top recs"; none of the first four store screenshots shows a trip-creation screen. [SEEN-SHOT, listing v70.8.0 of 2026-11-20] — [App Store](https://apps.apple.com/us/app/tripadvisor/id284876795)
- Visual (general app, not this flow): bright green, near-black green pill buttons, sticker-style illustrations over photos. [SEEN-SHOT] — [App Store](https://apps.apple.com/us/app/tripadvisor/id284876795)

### Inferences
- "Specific dates or just a length" is the only flexible-date option confirmed in any of the five apps.
- The move from fixed questions to a conversational assistant is suggested by the two sources, but whether the four-question wizard was removed is not confirmed.

### Gaps
- One question per screen or a single page, control types, progress indicator, summary and loading state: not verified. Tripadvisor pages returned 403.
- No user review specifically about this flow was found in the most recent App Store reviews checked.

## Cross-app answers to the key questions

### Takeaway
All five need a destination first and let people leave most other things open. None of the sources shows a typed total-budget field in the creation screen, so the budget step in this project has no direct model among these apps.

### Cited Findings
- Form pattern: [Wanderlog](https://wanderlog.com/plan/create) and [Polarsteps](https://screensdesign.com/showcase/polarsteps). Question sequence: [Tripadvisor, 2024](https://ca.news.yahoo.com/tried-tripadvisors-free-ai-tool-123101378.html). Chat: [Layla](https://screensdesign.com/showcase/layla-ai-trip-planner) and [Mindtrip](https://mindtrip.ai/what-mindtrip-does).
- Multiple destinations: a "+" beside or inside the destination field in both [Wanderlog](https://wanderlog.com/plan/create) and [Polarsteps](https://media.screensdesign.com/avs-pp-640/1dfc7bd04eb441f58b2e989fe309ef6b.webp).
- Budget: Wanderlog puts it inside the plan after creation ([live test](https://wanderlog.com/plan/create)); Layla and Mindtrip say budget is considered but no control was seen ([Layla review](https://www.realjourneytravels.com/layla-ai-review/), [Mindtrip](https://mindtrip.ai/what-mindtrip-does)).
- Progress indicator: seen only in [Layla](https://media.screensdesign.com/avs-pp-640/08923c5af259455ea017757e0ef8e548.webp).

### Inferences (suggestions for the designer, not findings)
- For 1-5 fixed domestic destinations, dates, total VND budget and two optional fields, a single sectioned form in the Polarsteps style fits better than chat: every value stays visible and editable, so the form is its own summary.
- Photo destination cards (as in Layla's carousel) could replace text search, since the destination list is short and closed.
- Mark optional fields in the label, as Wanderlog does with "Dates (optional)", or preselect "No preference", as Polarsteps does.
- Keep the main button fixed at the bottom and enabled, with an inline message at the missing field.
- Save the draft continuously and resume the running job on reopen; lost work is the most serious complaint found for both Layla and Mindtrip.
- Do not place tutorials or extra prompts over the first result; Wanderlog's tips draw complaints.

### Gaps
- No app was confirmed to show a separate review-your-choices screen before generating.
- No source showed an itinerary-generation waiting screen in detail for any of the five.
- Paid galleries (Mobbin, Page Flows) were not accessed. ScreensDesign had no page content for Wanderlog, Mindtrip or Tripadvisor at the addresses tried.
- App Store review quotes come from the US store's most recent reviews and are individual opinions, not a measured sample.
