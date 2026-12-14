# Large travel platforms: how users enter a trip (Airbnb, Booking.com, Google, Trip.com, Traveloka/Klook)

Evidence labels used below:
- **[Observed 2026-12-12]**: seen directly on the live public website on 12 Dec 2026, signed out. Airbnb and Booking.com were viewed at 390x844 px (mobile web, Vietnamese). Trip.Planner was viewed at 1280x850 px (desktop web, English). **None of these is the native Android app**; the app may differ.
- **[Source]**: stated in the linked page. Date in brackets.
- **[Search summary]**: read only in a search-result summary; the page itself was not opened. Treat as weaker.
- "Not verified": no source describes it.

Screenshots of the observed screens (temporary folder, may be cleared): `C:/Users/lenovo/AppData/Local/Temp/claude/s/500188148523/scratchpad/shots/` (files `rs-ab*.png` Airbnb, `rs-bk*.png` Booking.com, `rs-tp*.png` and `rs-gen*.png` Trip.Planner).

## 1. How are where / when / who split, and what is shown collapsed?

### Takeaway
Three patterns exist. Airbnb uses an accordion with one open card at a time; Booking.com uses one short stacked box; Trip.Planner uses one compact form with two main fields and an optional "Preferences" panel. Google uses a free-text prompt with no fields. None of the trip or search inputs observed asks for a total budget up front.

### Cited Findings

**Airbnb: accordion, one card open at a time**
- [Observed 2026-12-12] The home page shows a single pill, "Bắt đầu tìm kiếm" (Start your search), above tabs All / Stays / Experiences / Services. — [Airbnb VN](https://www.airbnb.com.vn/)
- [Observed] Tapping it opens a full-screen overlay over a blurred background, with three stacked rounded cards: Địa điểm (Where), Thời gian (When), Khách (Who). Only one card is expanded. The other two are one-line rows with the label on the left and the value or an invitation on the right ("Thêm ngày" / Add dates, "Thêm khách" / Add guests). — [Airbnb VN](https://www.airbnb.com.vn/)
- [Observed] Choosing a destination automatically collapses Where into "Địa điểm · Đà Nẵng" and opens When. "Tiếp theo" (Next) then opens Who. A finished card can be tapped to reopen it. — [Airbnb VN](https://www.airbnb.com.vn/)
- [Observed] The bottom bar is fixed and its content changes by step: "Xóa tất cả" (Clear all) + pink "Tìm kiếm" (Search) on Where and Who; "Bỏ qua" (Skip) + black "Tiếp theo" (Next) on When. Search is available from the first card, so dates and guests are optional. — [Airbnb VN](https://www.airbnb.com.vn/)
- [Observed] After searching, everything collapses into one header pill: "Chỗ ở tại Da Nang" with "13 – 16 thg 1, 2027 · 3 khách" below it. — [Airbnb results](https://www.airbnb.com.vn/s/Da-Nang/homes?checkin=2027-01-13&checkout=2027-01-16&adults=2&children=1)
- Budget is not part of this flow; price sits in the filters after results appear (see section 2).

**Booking.com: one stacked box**
- [Observed 2026-12-12] One box with a thick yellow border holds three rows and a full-width blue "Tìm" button: "Nhập điểm đến / Bạn muốn đến đâu?", "Chọn ngày / Nhận phòng — Trả phòng", "Chọn số lượng / 2 người lớn · 0 trẻ em · 1 phòng". Each row has an icon, a small label and a larger value. The guest row is pre-filled with a default. — [Booking.com VI](https://www.booking.com/index.vi.html)
- [Observed] Each field opens as a dropdown attached under its row, not as a separate step. No budget field in the box. — [Booking.com VI](https://www.booking.com/index.vi.html)
- The AI Trip Planner is separate: a chat in the mobile app. — [Booking.com newsroom, 25 Aug 2023, older](https://news.booking.com/how-bookingcoms-ai-trip-planner-can-inspire-travelers-to-plan-that-last-minute-summer-vacation/)

**Google: free-text prompt**
- AI Mode: describe the trip in the search box, then choose "Create Canvas" in the first answer. [14 Jan 2026] — [Google blog](https://blog.google/products-and-platforms/products/search/tips-prompts-ai-mode-canvas-travel-planning/)
- By 17 Apr 2026 the entry had moved earlier: pick Canvas from the plus (+) menu, then describe the trip. Available to everyone in the U.S. — [Google blog](https://blog.google/products-and-platforms/products/search/summer-travel-tips-google-search-ai/)
- Gemini app: advice is to include at least destination and dates in the prompt, then add specifics. [6 Aug 2026] — [Google blog](https://blog.google/products-and-platforms/products/gemini/how-gemini-plans-trips/)
- Google Maps "Ask Maps" builds itineraries from a typed request, on Android and iOS. [16 Nov 2026] — [Google blog](https://blog.google/products-and-platforms/products/maps/ask-maps-holiday-travel-features-2026/)

**Trip.com Trip.Planner: one compact form**
- Trip.com describes it as "just three questions: destination, trip duration, and your travel style". [16 Sep 2025] — [Trip.com blog](https://us.trip.com/blog/trip-planner/); same claim in [Skift, 28 Aug 2025](https://skift.com/2025/08/28/trip-com-groups-ai-shrinks-planning-work-answer-three-questions-get-a-bookable-trip/), which adds that a single image can be used instead.
- [Observed 2026-12-12, desktop web] The form is one card: "Starting from: Any" (small, optional), "Heading to", "Date/Duration", a collapsed "Preferences" dropdown, then two buttons side by side: outlined "Create It Myself" and gradient "Plan a Trip with AI" with a sparkle icon. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage)
- [Observed] **Several destinations are supported**: each becomes a removable chip inside the field ("Bangkok x", "Da Nang x"). The AI ran with only destinations and "3 days"; Preferences and start date were left empty. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage)

**Traveloka**
- [Observed 2026-12-12, page did not adapt to mobile width] The hotel search has three fields: city/place/hotel name, check-in and check-out dates (pre-filled with tonight, 1 night), guests and rooms (pre-filled, starting with 2 people). — [Traveloka VN](https://www.traveloka.com/vi-vn/hotel)

### Inferences
- The accordion fits three to four inputs where each control is tall (calendar, steppers). The stacked box works when good defaults can be pre-filled.
- For an app with 1-5 destinations, Trip.Planner's removable chips are the closest direct precedent. Airbnb's and Booking.com's observed boxes take one destination.
- A required total budget would be unusual compared with these five. The app would need to explain why it asks, rather than rely on habit.

### Gaps
- Native Android layouts of all five: not verified (no screen gallery could be opened; search for Mobbin screens returned nothing usable).
- How Trip.Planner looks in the Trip.com phone app: not verified.
- Klook search or planner layout: not verified; the site returned an access error (403).

## 2. Which controls are used?

### Takeaway
Destination rows with one-line reasons, calendars with a "flexible" alternative, quick chips and steppers are the shared vocabulary. Price is a histogram with two handles plus two number boxes, shown after results. Trip.Planner adds a live map and labelled preference chips.

### Cited Findings

**Destination**
- Airbnb [Observed 2026-12-12]: search field plus "Điểm đến được đề xuất" (Suggested destinations). The first row is "Lân cận" (Nearby). Each row has a small coloured line illustration, not a photo, and one reason, e.g. "Đà Nẵng: Điểm đến có bãi biển được ưa chuộng", "Thành phố Huế: Thích hợp cho kỳ nghỉ hè", "Hà Nội: Có kiến trúc ấn tượng". — [Airbnb VN](https://www.airbnb.com.vn/)
- Booking.com [Observed]: an empty field opens "Các điểm đến thịnh hành" (Trending): TP. Hồ Chí Minh, Đà Lạt, Hà Nội, Vũng Tàu, Đà Nẵng. Pin icons, no photos. — [Booking.com VI](https://www.booking.com/index.vi.html)
- Trip.Planner [Observed]: "You might enjoy these places" city suggestions; the same cities appear as photo pins on the map. Typing "Da Nang" returned the city with the hint **"Suggested : 4 days"**, plus nearby places such as Hoi An, My Khe Beach and Ba Na Hills. Selected cities get a check mark on the map, and the map zooms to fit. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage)

**Dates**
- Airbnb [Observed]: a two-way switch "Ngày / Linh hoạt" (Dates / Flexible). Dates is a vertically scrolling calendar with tolerance chips at the bottom (Exact dates, ± 1 day, ± 2 days, ...). After picking Đà Nẵng some dates turned green; the info icon explains green = lower price, red = higher price. — [Airbnb VN](https://www.airbnb.com.vn/)
- Airbnb Flexible [Observed]: two questions: "Bạn muốn ở trong bao lâu?" with chips Weekend / 1 week / 1 month, and "Bạn muốn đi khi nào?" with a row of month cards. — [Airbnb VN](https://www.airbnb.com.vn/). Matches the help page. — [Airbnb Help 252](https://www.airbnb.com/help/article/252) (undated)
- Booking.com [Observed]: two tabs, "Lịch" (Calendar) and "Ngày linh hoạt" (Flexible dates). — [Booking.com VI](https://www.booking.com/index.vi.html)
- Trip.Planner [Observed]: a "Date / I'm flexible" switch. Flexible shows chips 1 to 7 days, a minus/plus stepper beside them, then 12 month chips. "Confirm" is disabled until something is chosen. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage)

**Travellers**
- Airbnb [Observed]: four rows with minus/plus steppers: Adults (13+), Children (2-12), Infants (under 2), Pets. Age ranges are shown under each label and everything starts at 0. — [Airbnb VN](https://www.airbnb.com.vn/)
- Booking.com [Observed]: one summary line, default "2 người lớn · 0 trẻ em · 1 phòng". — [Booking.com VI](https://www.booking.com/index.vi.html)
- Trip.Planner [Observed]: no head count. "Travel companions" chips: Solo, Family, Couple, Friends, Elderly. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage)

**Interests and preferences**
- Trip.Planner [Observed] Preferences panel, all optional, as emoji chips in groups: Travel companions; Travel style (Cultural, Classic, Nature, Cityscape, Historical); Travel pace (Ambitious, Moderate, Relaxed); Accommodation (Comfort, Premium, Luxury); Day's rhythm (Early starts, Late nights); then a free-text box "Enter more preferences here" with a 0/1000 counter. Buttons: Clear, Confirm. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage)

**Budget and price**
- Airbnb [Observed]: in Filters, a switch "Giá chuyến đi / Giá theo đêm" (Trip price / Nightly price), a pink histogram with two round handles, and two boxes Tối thiểu / Tối đa (₫780000 and ₫45000000+ for that search). The main button carries a live count: "Hiển thị 1.000+ địa điểm". — [Airbnb results](https://www.airbnb.com.vn/s/Da-Nang/homes?checkin=2027-01-13&checkout=2027-01-16&adults=2&children=1)
- Trip.Planner [Observed]: **no money field** in the form. The nearest input is the accommodation level. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage). Trip.com says the planner can fit spending preferences but does not say how they are entered. — [Trip.com blog](https://us.trip.com/blog/trip-planner/)
- Google Ask Maps: a reviewer wrote budget ceilings, daily driving limits and dietary needs directly into the prompt. [4 Dec 2026] — [Android Authority](https://www.androidauthority.com/google-maps-ask-maps-ai-road-trip-planner-guide-3741364/)

### Inferences
- A suggested number of days per city ("Suggested: 4 days") is a low-cost aid for an app limited to 14 days and 1-5 destinations.
- A histogram depends on real inventory prices. For a total trip budget without such data, quick amounts plus a number box are safer than a fake distribution.
- None of the destination lists observed in a search field used photos; photos appeared on map pins and browsing sections.

### Gaps
- Booking.com price filter and guest panel details: not verified in this session.
- Whether Trip.Planner limits the number of destinations or days: not verified.

## 3. How does the AI collect missing details? Output and waiting state?

### Takeaway
The best-documented waiting state is Trip.Planner's: an itinerary skeleton appears within about 2 seconds, named steps tick off, and text streams in, with a stop button. It did not ask follow-up questions; it started from minimal input and left gaps to fill later. No platform page reviewed documents a fixed clarifying-question script.

### Cited Findings

**Trip.Planner [Observed 2026-12-12, one run: Bangkok + Da Nang, 3 days, no preferences, signed out, desktop web]** — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage)
- The form is turned into a visible chat message: "I want to travel to Bangkok, Da Nang.for 3 days.Please help me design a detailed travel itinerary." (spacing errors are theirs).
- At about 2 s: a three-part workspace was already there: AI chat, itinerary (Overview, Day 1-3, "To be planned", Notes) with grey placeholder bars, and the map. The title "3-day Itinerary in Bangkok and Da Nang" and a "Set departure date" link were shown.
- At about 4 to 32 s: a spinner with a changing step name, and a checklist of finished steps: "Trip Planning in Progress", "Prepare your itinerary", "Research sights and the international transfer", "Check the palace closure and backup routes". Overview text was already readable while days were still loading. The send button became a stop button.
- It was still running at 32 s. The exact finish time was not measured. On finish the steps folded into "DeepDive Thinking Finished".
- It did not ask about the missing start date, travellers or budget. It offered "Set departure date" and included conditional advice ("If you arrive in Bangkok after lunch: ...").
- It stated uncertainty openly: a December closure of the Grand Palace "couldn't be confirmed", with an alternative offered.
- One itinerary was produced, not several options. Saving and editing required sign-in (bottom bar).
- Editing after generation, per Trip.com: rename, reorder, replace, delete, add notes, and a floating AI button for suggestions. [16 Sep 2025] — [Trip.com blog](https://us.trip.com/blog/trip-planner/). Skift adds route editing on the map, swapping attractions and calling in a human agent. [28 Aug 2025] — [Skift](https://skift.com/2025/08/28/trip-com-groups-ai-shrinks-planning-work-answer-three-questions-get-a-bookable-trip/)

**Google**
- Canvas output: a side panel with flights, hotels, a map and activity ideas, refined by follow-up messages; progress is saved in history. [17 Apr 2026] — [Google blog](https://blog.google/products-and-platforms/products/search/summer-travel-tips-google-search-ai/)
- At launch (17 Nov 2025) Canvas travel planning was desktop-only in the U.S. — [Google blog](https://blog.google/products-and-platforms/products/search/agentic-plans-booking-travel-canvas-ai-mode/). The April 2026 post does not mention devices, so phone support is unconfirmed.
- Ask Maps output: day-by-day schedule with tips and **numbered map pins**; shareable; reopened from chat history through an "itinerary" badge; before leaving it shows live traffic and whether stops are open. [16 Nov 2026] — [Google blog](https://blog.google/products-and-platforms/products/maps/ask-maps-holiday-travel-features-2026/)
- Ask Maps entry on the phone: a card "Road trip itinerary with hikes" marked "New" opens a **prefilled prompt** to edit. The itinerary appeared "within a few seconds" in this reviewer's test. [4 Dec 2026] — [Android Authority](https://www.androidauthority.com/google-maps-ask-maps-ai-road-trip-planner-guide-3741364/)
- Whether Gemini asks clarifying questions: the Google post does not say. — [Google blog, 6 Aug 2026](https://blog.google/products-and-platforms/products/gemini/how-gemini-plans-trips/)

**Booking.com**
- Chat accepts general or specific requests and returns destinations, stays and itineraries; plans are refined by continuing the chat. The company advises full sentences with as much detail as possible. [25 Aug 2023, older] — [Booking.com newsroom](https://news.booking.com/how-bookingcoms-ai-trip-planner-can-inspire-travelers-to-plan-that-last-minute-summer-vacation/)
- Smart Filter: the user describes the ideal property in words and the system ticks the matching filters. [31 Oct 2024, older] — [press release](https://www.hospitalitynet.org/news/4124415/bookingcom-enhances-travel-planning-with-new-ai-powered-features-for-easier-smarter-decisions)
- By 9 Oct 2025 the company described moving "from a standalone AI Trip Planner" to an embedded companion at key stages of booking. — [press release](https://www.hospitalitynet.org/news/4129287.html)

**Airbnb**
- No itinerary generator. AI Search, with text or voice, sits behind an on/off toggle at the top of the search page. The help page says it is English only, in a desktop or laptop browser. (undated, read 12 Dec 2026) — [Airbnb Help 4280](https://www.airbnb.com/help/article/4280). Conflict: a search summary of Skift/TechCrunch coverage says the 30 Sep 2026 launch covers home page and app in the U.S. — [Skift](https://skift.com/2026/09/30/airbnb-launches-ai-tools-catching-up-to-ota-rivals/) [Search summary]
- Filters change while the user types: "baby" brings up cribs, playgrounds and children's toys. [30 Sep 2026] — [TechCrunch](https://techcrunch.com/2026/09/30/airbnb-adds-ai-search-more-social-features/)

**Klook / Agoda (regional)**
- Klook was beta-testing a single conversational agent with a small group of users. [9 Jun 2026] — [Skift](https://skift.com/2026/06/09/klook-co-founder-bets-ai-can-finally-fix-travel-experiences-discovery/). An earlier K.AI chatbot and trip planner was announced at a "9th Birthday" event. — [PhocusWire](https://www.phocuswire.com/klook-k-ai-trip-planner-kreators-affiliate-program) [Search summary; page not accessible]
- Agoda (extra, not in the assigned five): users can reply in words **or tap suggested choices**; earlier decisions stay visible; a canvas holds bookings, wished-for places and unfinished plans. Expanded to 21 markets. [30 Oct 2026] — [Agoda press](https://www.agoda.com/press/1509063/)

### Inferences
- Useful waiting pattern for a job of up to a minute: show the day structure at once, name the real steps, stream readable text early, keep a stop control.
- Generating first and leaving "Set departure date" or "To be planned" visible is an alternative to blocking the user with questions.
- None of the planners reviewed was seen offering up to 3 parallel itineraries, so comparison has no direct precedent here.

### Gaps
- Waiting and error screens in the Booking.com, Google and Agoda apps: not verified.
- Trip.Planner behaviour when input is contradictory (too many cities, too few days): not tested.

## 4. Visual and motion approach, and the team's reasons

### Takeaway
Airbnb is the only one of the five with well-documented design reasoning: dimensional, animated icons and rounded cards, described as "Fun, alive, and simple". No source confirmed haptics for any platform.

### Cited Findings
- Airbnb's May 2025 redesign aims to be "Fun, alive, and simple". The design lead calls the new icons "a universal language" with "a ton of utility", and "playful". The icons were built in-house over a couple of years; the interface is described as softer, with more curved edges and smooth animation. People will always come to book homes, so the team had to "enhance that, not get in the way of it". [14 May 2025] — [It's Nice That](https://www.itsnicethat.com/articles/airbnb-app-redesign-140525)
- The Services tab icon is a bellhop bell that moves when tapped; Experiences uses a hot-air balloon. [20 May 2025] — [One Thing newsletter](https://onethingnewsletter.substack.com/p/airbnbs-relaunch-and-the-texture)
- Bloomberg frames it as a return of skeuomorphism, with the home icon's door opening and porch light turning on. [13 Jun 2025] — [Bloomberg](https://www.bloomberg.com/news/articles/2025-06-13/apple-airbnb-ditch-flat-app-icons-for-new-3d-ui-design) [Search summary]
- [Observed 2026-12-12] The three dimensional icons (house, balloon, bell) stay above the search cards. Everything else is plain: white cards, large radius, soft shadow, blurred grey background, black text, and one pink gradient reserved for Search. Filter suggestions also use object illustrations. — [Airbnb VN](https://www.airbnb.com.vn/)
- Reasoning against chat: Airbnb's CEO has said a chatbot is a poor fit as a travel interface, and the company has stayed away from AI itinerary builders. [20 May 2026] — [TechCrunch](https://techcrunch.com/2026/05/20/airbnb-gets-into-hotels-expands-ai-for-host-onboarding-and-customer-support/)
- Yet in Nov 2025 Airbnb tested adding a natural-language "What" box to the existing Where / dates / Who bar, as "phase one". [6 Nov 2025] — [Skift](https://skift.com/2025/11/06/airbnb-is-testing-a-what-box-for-natural-language-search/)
- Trip.Planner [Observed]: blue-violet gradient and a sparkle mark only the AI action; the manual path is a plain outlined button of similar size next to it. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage)
- Booking.com [Observed]: flat blue header, yellow border around the search box, blue button, line icons. — [Booking.com VI](https://www.booking.com/index.vi.html)
- Klook's reason for one conversational interface: consumers should not have to manage "so many different interfaces". [9 Jun 2026] — [Skift](https://skift.com/2026/06/09/klook-co-founder-bets-ai-can-finally-fix-travel-experiences-discovery/)

### Inferences
- Airbnb concentrates expression in a few small objects and keeps the input controls neutral. Personality does not compete with the form.
- Giving "do it myself" equal standing beside the AI button supports user control.

### Gaps
- Haptics, animation durations and easing: not verified for any platform.
- The name "Lava" for Airbnb's icon format was found only on a third-party tool's listing, not in an Airbnb source.
- Design reasoning from Booking.com, Trip.com, Traveloka for trip input: none found.

## 5. Published numbers and user reactions

### Takeaway
There is little hard evidence on input-form performance. The most relevant item is an old Airbnb test (2019) in which auto-opening the next field was rejected on the results page. Most AI figures are company claims without absolute numbers.

### Cited Findings
- Airbnb A/B test: a combined search bar that automatically prompted dates after destination, then guests after dates, was **rejected** against a destination-only search. Screens from 9 Oct 2019, published 20 Jan 2020 (**older**). Authors' hypotheses, not proven: people already viewing results prefer to browse, and Booking.com saves a step by defaulting guests. The page's status badge reads "implemented", which conflicts with its text. — [GoodUI](https://goodui.org/leaks/airbnb-a-b-tests-search-with-automatic-prompts-which-gets-rejected/)
- Counterpoint [Observed 2026-12-12]: Airbnb's current start-of-search overlay on mobile web does auto-advance from Where to When. — [Airbnb VN](https://www.airbnb.com.vn/)
- Airbnb on AI search: "Anyone can vibe-code a search function, but to do something that doesn't kill conversion rate, that's the hard part." No metrics given. [30 Sep 2026] — [TechCrunch](https://techcrunch.com/2026/09/30/airbnb-adds-ai-search-more-social-features/)
- Trip.com claims (company press release, 16 Mar 2026): AI-assisted orders up about 400% year on year; nearly 60% of TripGenie interactions are booking-related; 7-day revisit rate up 45%; hotel comparison cuts clicks by 80%. No baselines given. — [press release](https://www.aap.com.au/aapreleases/cision20260315ae09481)
- Booking.com: first AI Trip Planner prototype built in 10 weeks; users moved from typing place names to full descriptions such as "I want to go to a quiet beach in September with my dog". Users stay longer, but no figures. (undated) — [OpenAI case study](https://openai.com/index/booking-com/)
- Complaints about Ask Maps itineraries: hotels sometimes missing on multi-day trips; route hard to reach while driving; shared links do not show later edits; feature absent on the reviewer's own phone. [4 Dec 2026] — [Android Authority](https://www.androidauthority.com/google-maps-ask-maps-ai-road-trip-planner-guide-3741364/)
- Criticism of Airbnb's icons: one reader asked whether oversized icons infantilise users; the author argues the style is easy to copy with AI. [20 May 2025] — [One Thing newsletter](https://onethingnewsletter.substack.com/p/airbnbs-relaunch-and-the-texture)

### Inferences
- Auto-advance seems acceptable at the start of a task, and less so once people are browsing. This rests on one old test plus one observation.

### Gaps
- No organised 2025 backlash to Airbnb's redesign was found; absence in search is not proof there was none.
- No user reviews specific to Trip.Planner's itinerary quality were found. Trip.com complaints that surfaced concern bookings and refunds.
- App store reviews and release notes for Traveloka and Klook: pages did not load their content.

## 6. Specific to Vietnam and Southeast Asia

### Takeaway
Vietnamese travellers are unusually open to AI planning, but more are neutral than trusting. Family is the most common travel group. Airbnb, Booking.com and Traveloka have Vietnamese interfaces; Airbnb shows all-fees-included totals in dong.

### Cited Findings
- 81% of Vietnamese respondents intend to use AI for their next trip, against 63% across Asia. On trust in AI information: 28% trust it, 59% are neutral. 30% of AI users use it for personalised itineraries. [27 Feb 2026; Agoda survey] — [VnExpress](https://e.vnexpress.net/news/travel/vietnamese-travelers-lead-asia-in-readiness-to-use-ai-for-travel-planning-agoda-5044210.html)
- In the same Agoda outlook, typical trips last 4-7 days, mostly with family (61%) or a partner (18%). — [press release, 10 Mar 2026](https://www.aap.com.au/aapreleases/cision20260310ae95363) [Search summary]
- Airbnb VN [Observed 2026-12-12]: first-visit message "Giờ đây bạn sẽ thấy một mức giá duy nhất cho chuyến đi của mình, đã bao gồm mọi khoản phí" (one price for the trip, all fees included). Map pins and cards show full amounts with separators, e.g. "2.836.620 ₫". The price filter boxes show digits **without** separators ("₫45000000+"), which is hard to read. — [Airbnb results](https://www.airbnb.com.vn/s/Da-Nang/homes?checkin=2027-01-13&checkout=2027-01-16&adults=2&children=1)
- Booking.com VI [Observed]: all five trending destinations shown to a visitor in Vietnam were domestic. — [Booking.com VI](https://www.booking.com/index.vi.html)
- Trip.Planner [Observed]: opened in English and US dollars; Da Nang, Hoi An and nearby sights are in its data. — [Trip.Planner](https://www.trip.com/webapp/tripmap/tripplanner?source=seo_H5_homepage). In Sep 2025 it was offered on English-language sites in select regions. — [Trip.com blog](https://us.trip.com/blog/trip-planner/)
- Traveloka VN [Observed]: header shows "VND | VI", and the product menu contains **"Trợ lý lập lịch trình"** (itinerary-planning assistant). The feature itself could not be opened (later requests returned 403), and no press coverage of it was found. — [Traveloka VN](https://www.traveloka.com/vi-vn/hotel)
- Traveloka instalments: a Home Credit buy-now-pay-later option at 0% interest, approval in under 60 seconds, first payment one month later, covering rooms, flights and tours. [12 Dec 2023, **older**] — [VnReview](https://vnreview.vn/threads/traveloka-va-home-credit-bat-tay-ra-mat-dich-vu-du-lich-mua-truoc-tra-sau.14653/)
- Booking.com AI Trip Planner markets named in Oct 2024 (older): UK, Australia, New Zealand, Singapore, after the U.S.; six European countries planned. Vietnam not listed. — [press release](https://www.hospitalitynet.org/news/4124415/bookingcom-enhances-travel-planning-with-new-ai-powered-features-for-easier-smarter-decisions)
- Ask Maps reaches more than 200 countries and territories, with itineraries available wherever Ask Maps is. Vietnam is not named. [16 Nov 2026] — [Google blog](https://blog.google/products-and-platforms/products/maps/ask-maps-holiday-travel-features-2026/)

### Inferences
- Budget entry in dong should group digits while typing and offer quick amounts; Airbnb's filter shows the cost of skipping that.
- High openness with mostly neutral trust argues for showing sources, uncertainty and missing costs openly.
- Family as the main group argues for children and elderly options close at hand, as with Airbnb's age-labelled steppers or Trip.Planner's "Family" and "Elderly" chips.

### Gaps
- Traveloka's "Trợ lý lập lịch trình": inputs, output and launch date unknown. **Worth checking by hand in the Android app**, as it is the closest Vietnamese-language competitor feature found.
- Klook in Vietnam: no Vietnam-specific planner evidence found.
- Vietnamese-language quality of the Booking.com, Google or Trip.com planners: not verified.
