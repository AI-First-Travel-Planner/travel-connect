/// Chuỗi hiển thị của app, gom một chỗ thay vì rải trong view.
/// App hiện chỉ có tiếng Việt; thêm ngôn ngữ thì thêm một lớp ở đây.
abstract final class L10n {
  // Chung
  static const back = 'Quay lại';
  static const close = 'Đóng';
  static const cancel = 'Huỷ';
  static const done = 'Xong';
  static const save = 'Lưu';
  static const next = 'Tiếp';
  static const retry = 'Thử lại';
  static const loading = 'Đang tải';
  static const empty = 'Chưa có gì ở đây';
  static const notDetermined = 'chưa xác định';
  static const notIncluded = 'chưa gồm';
  static const estimatedNotEnough = 'ước tính chưa đủ';

  // Điều hướng
  static const navHome = 'Trang chủ';
  static const navExplore = 'Khám phá';
  static const navNew = 'Tạo mới';
  static const navSocial = 'Cộng đồng';
  static const navMe = 'Tài khoản';

  // Trang chủ (RD-01)
  static const homeGreeting = 'Chào';
  static const homeGreetingYou = 'Chào bạn';

  /// Lời chào có tên hiển thị (PRD AC-TK-01.6); chưa có tên thì dùng [homeGreetingYou].
  static String homeGreetingNamed(String name) => '$homeGreeting $name';

  static const homeQuestion = 'Bạn muốn\nđi đâu?';
  static const homeAskAi = 'Hỏi La Cà';
  static const homeComposerHint = 'Ví dụ: Đà Lạt, thích cà phê';
  static const homeComposerLabel = 'Kể chuyến đi bạn muốn';
  static const homePlan = 'Lên lịch với AI';
  static const homeDays = 'Mấy ngày';
  static const homePeople = 'Mấy người';
  static const homeBudget = 'Ngân sách';
  static const homeMyTrips = 'Chuyến của bạn';
  static const homeSeeTrips = 'Chuyến đi của tôi';
  static const homeTripSaved = 'Đã lưu lịch trình';
  static const homeIdeas = 'Thử một ý tưởng';
  static const homePromptFilled = 'Mình đã điền nơi đến. Phần kể thêm chưa gửi được cho AI.';
  static const homePromptUnknown = 'Mình chưa nhận ra nơi đến, bạn chọn giúp nhé. Phần kể thêm chưa gửi được cho AI.';

  // Thông tin chuyến (RD-31)
  static const infoNewTrip = 'Chuyến đi mới';
  static const infoTripInfo = 'Thông tin chuyến';
  static const chooseDestination = 'Chọn điểm đến';
  static const addDestination = 'Thêm';
  static const destination = 'Điểm đến';
  static const destinationOrder = 'Thứ tự điểm đến';
  static const dates = 'Ngày đi và về';
  static const chooseDates = 'Chọn ngày';
  static String chooseDays(int days) => 'Chọn $days ngày';
  static const datesHintStart = 'Chạm ngày đi, rồi chạm ngày về';
  static const datesHintEnd = 'Chạm ngày về. Đi trong ngày thì chạm lại ngày này.';
  static const weekdaysShort = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  static const previousMonth = 'Tháng trước';
  static const nextMonth = 'Tháng sau';
  static String monthTitle(int month, int year) => 'Tháng $month, $year';
  static const budgetWholeTrip = 'Ngân sách cả chuyến';
  static const enterAmount = 'Nhập số tiền';
  static const currencySuffix = 'đ';
  static String millionShortcut(int millions) => '$millions triệu';
  static const optional = 'Không bắt buộc';
  static const people = 'Số người';
  static const addPerson = 'Thêm một người';
  static const removePerson = 'Bớt một người';
  static const askPeopleTitle = 'Chuyến đi có bao nhiêu người?';
  static const askPeopleHint = 'Bỏ qua thì tạm tính chi phí cho 1 người.';
  static const askPeoplePlan = 'Lên lịch';
  static const notChosen = 'Chưa chọn';
  static const goBackTime = 'Giờ đi và về';
  static const goTime = 'Giờ đi';
  static const backTime = 'Giờ về';
  static const clearGoTime = 'Xoá giờ đi';
  static const clearBackTime = 'Xoá giờ về';
  static String goAt(String time) => 'Đi $time';
  static String backAt(String time) => 'Về $time';
  static const timesReversed = 'Đi trong ngày thì giờ về phải sau giờ đi.';
  static const interests = 'Sở thích';
  static const transport = 'Phương tiện';
  static const saveForLater = 'Lưu, lên lịch sau';
  static const saveChanges = 'Lưu thay đổi';

  /// TASK-025: "Lưu, lên lịch sau" tạo chuyến trên máy chủ xong (design RD-31, dòng "Lưu xong").
  static const tripSaved = 'Đã lưu chuyến đi';

  // Sửa chuyến (TASK-026): nguyên văn AC-AI-23.1, AC-AI-23.5, AC-AI-17.8 và MASTER §5.
  static const reload = 'Tải lại';
  static const itineraryWillMismatch =
      'Chuyến đi đã có lịch trình. Lịch trình hiện tại được giữ nguyên nhưng sẽ không khớp thông tin mới; bạn có thể tạo lại lịch trình sau.';
  static const discardOptionsTitle = 'Bỏ phương án đang có?';
  static const discardOptionsBody =
      'Đổi ngày, điểm đến, ngân sách hoặc số người sẽ dừng lượt tạo đang chạy và bỏ các phương án chờ chọn.';
  static const discardOptionsConfirm = 'Lưu và bỏ phương án';
  static const discardOptionsCancel = 'Không lưu';
  static const discardDraftTitle = 'Bỏ thông tin vừa nhập?';
  static const discardDraftConfirm = 'Bỏ';
  static const discardDraftCancel = 'Ở lại';

  /// TASK-025 §11 A3: nơi từ câu kể không có trong danh mục máy chủ.
  static String destinationNotSupported(String name) =>
      '$name chưa có trong danh sách điểm đến. Bỏ nơi này hoặc chọn nơi khác.';
  static const travelTime = 'Di chuyển';
  static const maxDestinations = 'Chọn tối đa 5 điểm đến.';
  static const tooManyDestinations = 'Số điểm đến không được nhiều hơn số ngày của chuyến đi';
  static const pickTime = 'Chọn giờ';
  static const pickDay = 'Chọn ngày đi, rồi chạm ngày về';
  static const pickEndDay = 'Chạm ngày về. Đi trong ngày thì chạm lại ngày này.';
  static const max14Days = 'Chuyến đi tối đa 14 ngày, tính cả ngày đi và ngày về.';
  static const whereTitle = 'Bạn đi đâu?';
  static const whereHint = 'Tìm thành phố, tỉnh';
  static const whereRule = 'Chọn theo thứ tự bạn sẽ đi, nhiều nhất 5 nơi.';
  static const noPlace = 'Chưa tìm thấy nơi này';
  static const noPlaceHint = 'Thử tên thành phố hoặc tỉnh gần đó.';
  static const orderTitle = 'Thứ tự điểm đến';
  static const orderCurrent = 'Thứ tự hiện tại';
  static const orderAi = 'AI đề xuất';
  static const orderSame = 'Thứ tự hiện tại đã là thứ tự AI đề xuất.';
  static const orderNoData = 'Chưa đủ dữ liệu để đề xuất';
  static const orderNoDataHint = 'Có chặng chưa xác định thời gian di chuyển. Bạn tự xếp ở Thứ tự hiện tại.';
  static const orderUse = 'Dùng thứ tự này';
  static const orderEstimate = 'Thời gian di chuyển là ước tính theo đường bộ.';
  // TASK-083 (A1, Sang duyệt 24/12): số tính theo phương tiện đã chọn nên máy bay, tàu không ghi "đường bộ".
  static const orderEstimatePlane = 'Thời gian di chuyển là ước tính theo máy bay.';
  static const orderEstimateTrain = 'Thời gian di chuyển là ước tính theo tàu hoả.';
  static const orderCalculating = 'đang tính';
  static const zeroMinutes = '0 phút';
  static const bothCities = 'Đi giữa các thành phố';
  static const inCity = 'Đi trong thành phố';

  // Chờ AI (RD-61)
  static const planning = 'Đợi mình xếp lịch nhé';
  static const planningQuick = 'Thường chưa tới một phút. Bạn cứ lướt app, xong mình báo.';
  static const planningSteps = [
    'Xem bạn muốn đi thế nào',
    'Chọn nơi đáng ghé',
    'Xếp lịch cho từng ngày',
    'Soát lại và ước tính chi phí',
  ];
  static const planningShowDetails = 'Xem chi tiết';
  static const planningHideDetails = 'Thu gọn';
  static const planningInputs = 'Theo thông tin bạn nhập';
  static const planningOffline = 'Đang mất mạng';
  static const planningMinimize = 'Thu nhỏ, AI vẫn làm tiếp';
  static const planningOtherTrip = 'AI đang lên lịch một chuyến khác. Bạn đợi một chút nhé';
  static const planningDoneToast = 'đã có 3 phương án';
  static const planningFailedTitle = 'Chưa lên được lịch trình';
  static const planningCancelled = 'Lượt lên lịch đã dừng vì chuyến đi vừa thay đổi.';
  static const planningHome = 'Về Trang chủ';
  static const planningMinimizedToast = 'AI vẫn đang lên lịch trình, xong sẽ báo';
  static const planningChoicesNoCount = 'Xem phương án';
  static const planningOptionsNoCount = 'Đã có phương án cho bạn';
  static const planningOptionsHintOne = 'Bạn xem có hợp ý không nhé.';
  static const planningOptionsHintMany = 'Bạn xem rồi chọn phương án ưng ý nhé.';

  static String planningStep(int step, int total) => 'Bước $step/$total';
  static String planningStepDone(String name) => '$name, đã xong';
  static String planningDays(int n) => '$n ngày';
  static String planningPeople(int n) => '$n người';
  static String planningDates(String from, String to) => '$from đến $to';

  /// Câu và nút theo `optionCount` thật (1 đến 3), không cố định "3".
  static String planningOptionsCount(int n) => 'Có $n phương án cho bạn';
  static String planningChoicesCount(int n) => 'Xem $n phương án';

  /// Báo khi màn chờ đã đóng. [count] `null` (máy chủ không trả số) thì câu không có số.
  static String planningDoneToastFor(String trip, int? count) =>
      count == null ? '$trip: đã có phương án' : '$trip: đã có $count phương án';
  static String planningFailedToast(String trip) => '$trip: $planningFailedTitle';

  // So sánh phương án (RD-62)
  static const optionsQuestion = 'Bạn thích lịch nào?';
  static const optionsSub = '3 phương án cho';
  static const optionsEstimate = 'Ước tính';
  static const optionsChoose = 'Chọn';
  static const optionsViewDay = 'Xem và chỉnh';
  static const optionsRedo = 'Chưa ưng? Lên lịch lại';
  static const optionsPickTitle = 'Chọn phương án này?';
  static const optionsPickBody = 'Phương án này sẽ thành lịch trình của chuyến đi. Hai phương án còn lại sẽ không được lưu.';
  static const optionsReview = 'Xem lại';
  static const optionsSaved = 'Đã lưu lịch trình.';
  static const optionsRedoTitle = 'Lên lịch lại?';
  static const optionsRedoToast = 'Đang lên lịch lại';
  static const optionsFlag = 'Phương án này chưa ổn?';
  static const optionsFlagBody = 'Báo để AI đề xuất tốt hơn. Phương án và lịch trình của bạn không bị thay đổi.';
  static const optionsFlagReason = 'Lý do (không bắt buộc)';
  static const optionsFlagSend = 'Gửi báo cáo';
  static const optionsFlagSent = 'Cảm ơn bạn đã báo. Phương án và lịch trình của bạn không thay đổi.';
  static const optionsDayLeft = 'Còn ngày nữa';
  static const optionsMissing = 'Ước tính chưa gồm';

  // RD-62 với phương án từ máy chủ (TASK-022). Chữ theo PRD AC-AI-20.2, 20.7, 20.8, 21.3, MASTER bảng nhãn.
  static String optionsSubFor(int count) => '$count phương án cho';
  static String optionsPickBodyFor(int count) => switch (count) {
    >= 3 => optionsPickBody,
    2 => 'Phương án này sẽ thành lịch trình của chuyến đi. Phương án còn lại sẽ không được lưu.',
    _ => 'Phương án này sẽ thành lịch trình của chuyến đi.',
  };
  static String optionsRedoBodyFor(int count) => count > 1
      ? 'AI sẽ làm kết quả mới thay $count phương án này. Khi AI bắt đầu, các phương án cũ không xem lại được.'
      : 'AI sẽ làm kết quả mới thay phương án này. Khi AI bắt đầu, phương án cũ không xem lại được.';
  static const optionsPickAlternativeBody =
      'Phương án này sẽ thành lịch trình của chuyến đi, kể cả những chỗ chưa đúng yêu cầu. Bạn chỉnh lại lúc nào cũng được.';
  static const optionsAlternativeTitle = 'Lịch gần nhất';
  static const optionsAlternativeSub = 'Chưa có lịch đúng hết yêu cầu';
  static const optionsAlternativeLabel = 'Phương án thay thế';
  static String optionsViolationCount(int count) => '$count chỗ chưa đúng yêu cầu';
  static const optionsViolationOpening = 'ngoài giờ mở cửa';
  static const optionsViolationOverlap = 'trùng giờ với hoạt động khác';
  static const optionsViolationOther = 'chưa đúng yêu cầu';
  static const optionsFlagTooltip = 'Báo phương án không phù hợp';
  static const optionsFlagDone = 'Đã báo phương án này';
  static const optionsOverBudget = 'Vượt ngân sách của bạn';
  static const optionsIncomplete = 'Ước tính chưa đủ';
  static const optionsIntercity = 'Chưa gồm chi phí di chuyển liên tỉnh';
  static const optionsReopenTrip = 'Mở lại chuyến';

  // Lịch từng ngày (RD-63)
  static const dayN = 'Ngày';
  static const addDay = 'Thêm ngày';
  static const activities = 'hoạt động';
  static const addActivity = 'Thêm hoạt động vào ngày';
  static const addActivityHint = 'Nhấn để chọn mục muốn thêm';
  static const emptyDay = 'Ngày này chưa có hoạt động.';
  static const removeDay = 'Bỏ ngày này';
  static const night = 'Đêm';
  static const optimize = 'Tối ưu';
  static const redo = 'Lên lịch lại';
  static const unplaced = 'Chưa xếp giờ';
  static const spare = 'Dự phòng';
  static const addToPlan = 'Đưa vào lịch';
  static const popular = 'Mọi người hay đến';
  static const popularSub = 'Được thêm và check-in nhiều nhất quanh đây';
  static const nearby = 'Điểm đến quanh';
  static const nearbySub = 'Các điểm tham quan gần trung tâm';
  static const eatNearby = 'Quán ăn quanh';
  static const eatNearbySub = 'Gần các nơi trong ngày của bạn';
  static const chooseThisPlan = 'Chọn lịch này';
  static const tabsItinerary = 'Lịch trình';
  static const tabsSpend = 'Chi tiêu';
  static const tabsMemory = 'Kỷ niệm';
  static const tabsNotes = 'Ghi chú';
  static const itineraryMismatch = 'Lịch trình chưa khớp';
  static const itineraryMismatchBody = 'Ngày hoặc điểm đến đã đổi. Lịch trình được giữ nguyên, bạn có thể tạo lại.';
  static const estimateCost = 'Chi phí ước tính';
  static const estimatedCost = 'Chi phí ước tính';
  static const editActivity = 'Sửa hoạt động';
  static const startTime = 'Bắt đầu';
  static const stayFor = 'Ở lại';
  static const pin = 'Cố định';
  static const unpin = 'Bỏ cố định';
  static const delete = 'Xoá';
  static const up = 'Lên';
  static const down = 'Xuống';
  static const openHours = 'Giờ mở cửa';
  static const clash = 'Trùng giờ với';
  static const outsideHours = 'Ngoài giờ mở cửa';
  static const noOpenHours = 'Chưa có giờ mở cửa — hãy kiểm tra trước khi đi';
  static const swapEatery = 'Đổi quán khác';
  static const whereEat = 'Ăn ở đâu?';
  static const whereSleep = 'Nghỉ đêm ở đâu?';
  static const deleteActivity = 'Xoá hoạt động này?';
  static const deleteActivityBody = 'Các nơi khác giữ nguyên giờ.';
  static const saved = 'Đã lưu';
  static const added = 'Đã thêm vào';
  static const moveToDay = 'Chuyển sang ngày khác';
  static const reorderToast = 'Đã đổi thứ tự. Giờ từng nơi giữ nguyên';
  static const dayMenu = 'Tuỳ chọn của ngày';
  static const addDayBefore = 'Thêm ngày trước';
  static const addDayAfter = 'Thêm ngày sau';
  static const sortDays = 'Sắp xếp các ngày';
  static const deleteDay = 'Xoá ngày này';
  static const moveDayTo = 'Chuyển ngày này tới…';
  static const deleteDayTitle = 'Xoá ngày?';
  static const deleteDayBody = 'Hoạt động và chuyến di chuyển trong ngày cũng bị xoá.';
  static const chooseTime = 'Chọn giờ hoạt động';

  // Chuyến đi của tôi (RD-11)
  static const myTrips = 'Chuyến đi của tôi';
  static const tripsGoing = 'Đang đi';
  static const tripsNext = 'Sắp đi';
  static const tripsPast = 'Đã đi';
  static const tripsEmpty = 'Bạn chưa có chuyến đi nào';
  static const tripsEmptyHint = 'Kể nơi bạn muốn đến, AI sẽ lên lịch.';
  static const tripsFillManually = 'Tự điền thông tin';
  static const tripWaitingAi = 'AI đang lên lịch trình';
  static const tripWaitingPick = 'Chờ chọn phương án';
  static const tripFresh = 'Có phương án mới';
  static const tripIdle = 'Chưa có lịch trình';
  static const tripMismatch = 'Lịch trình chưa khớp';
  static const tripNoActivities = 'Hôm nay không còn hoạt động';
  static const tripToday = 'Hôm nay trên đường đi';
  static const dayOf = 'Ngày';
  static const newTrip = 'Tạo mới';
  static const newTripTitle = 'Tạo chuyến mới';
  static const tellAi = 'Kể cho AI';
  static const fillInfo = 'Tự điền thông tin';
  static const joinByCode = 'Nhập mã tham gia';

  // Màn chưa xây
  static const notBuilt = 'Màn này chưa được xây dựng';

  // Hướng dẫn lần đầu (RD-70)
  static const introSkip = 'Bỏ qua';
  static const introContinue = 'Tiếp';
  static const introStart = 'Bắt đầu';
  static const introPageOf = 'trên'; // "01 / 03" đọc là "Trang 1 trên 3"
  static const introTagPlan = 'Lên kế hoạch';
  static const introTitlePlan1 = 'Tạo chuyến đi trong';
  static const introTitlePlan2 = 'vài bước';
  static const introBodyPlan = 'Chọn điểm đến, ngày đi, ngày về và tổng ngân sách. Các thông tin khác có thể bỏ trống.';
  static const introTagCompare = 'So sánh';
  static const introTitleCompare1 = 'AI đề xuất tối đa';
  static const introTitleCompare2 = '3 phương án';
  static const introBodyCompare = 'So sánh chi phí ước tính rồi chọn một phương án làm lịch trình. Bạn sửa được lịch trình bất cứ lúc nào.';
  static const introTagClear = 'Minh bạch';
  static const introTitleClear1 = 'Thông tin thiếu được';
  static const introTitleClear2 = 'ghi rõ';
  static const introBodyClear = 'Mọi số tiền là chi phí ước tính. Chỗ thiếu dữ liệu sẽ ghi "chưa xác định", "chưa gồm" hoặc nằm trong "Gợi ý chưa xếp giờ".';

  // Đăng ký, đăng nhập (RD-71)
  static const authWelcomeTitle = 'Lập lịch trình du lịch trong nước với AI.';
  static const authContinueGoogle = 'Tiếp tục với Google';
  static const authSignupEmail = 'Đăng ký';
  static const authHaveAccount = 'Đã có tài khoản?';
  static const authNoAccount = 'Chưa có tài khoản?';
  static const authLogin = 'Đăng nhập';
  static const authSignup = 'Đăng ký';
  static const authSignupSub = 'Tạo tài khoản để lưu lịch trình của bạn.';
  static const authLoginSub = 'Chào mừng bạn quay lại.';
  /// Tên hiển thị (PRD AC-TK-01.1), khác "tên người dùng" duy nhất để mời vào chuyến (R-12.4).
  static const authDisplayName = 'Tên của bạn';
  static const authDisplayNameHint = 'Nhập tên của bạn';
  static const authEmail = 'Email';
  static const authEmailHint = 'Nhập địa chỉ email';
  static const authLoginEmailHint = 'Nhập email của bạn';
  static const authPassword = 'Mật khẩu';
  static const authPasswordHint = 'Nhập mật khẩu';
  static const authShowPassword = 'Hiện mật khẩu';
  static const authHidePassword = 'Ẩn mật khẩu';
  static const authForgot = 'Quên mật khẩu?';
  static const authCreateAccount = 'Tạo tài khoản';
  static const authOr = 'hoặc';
  static const authPrivacy = 'Chính sách quyền riêng tư';
  static const authTerms = 'Điều khoản sử dụng';
  static const authConsentPrefix = 'Tôi xác nhận đã đủ 18 tuổi và đồng ý với ';
  static const authConsentAnd = ' và việc xử lý dữ liệu cá nhân theo ';
  static const authConsentEnd = '.';
  static const authConsentError = 'Bạn cần xác nhận đủ 18 tuổi và đồng ý điều khoản để tạo tài khoản.';
  static const authDisplayNameRequired = 'Nhập tên của bạn.';
  static const authEmailRequired = 'Nhập email.';
  static const authEmailInvalid = 'Email không đúng định dạng.';
  static const authPasswordRequired = 'Nhập mật khẩu.';
  static const authPasswordHelper = 'Tối thiểu 8 ký tự.';
  static const authPasswordShort = 'Mật khẩu cần tối thiểu 8 ký tự.';
  static const authWrongCredentials = 'Email hoặc mật khẩu không đúng.';
  static const authLiveError = 'Chưa thực hiện được. Vui lòng thử lại.';
  static const authEmailSent = 'Đã gửi email xác minh tới';

  // Xác minh email, đặt lại mật khẩu (RD-72)
  static const authCheckInbox = 'Kiểm tra hộp thư của bạn';
  static const authVerifySentPrefix = 'Hãy kiểm tra hộp thư của ';
  static const authVerifySentSuffix = ' và làm theo hướng dẫn trong email nếu nhận được.';
  static const authContinue = 'Tiếp tục';
  static const authInboxHelp = 'Kiểm tra cả thư rác. Nếu chưa nhận được thư, hãy thử đăng nhập hoặc đặt lại mật khẩu.';
  static const authResendVerification = 'Gửi lại email xác minh';
  static const authOpenMail = 'Mở ứng dụng email';
  static const authSending = 'Đang gửi…';
  static const authResendSuccess = 'Đã gửi lại email xác minh.';
  static const authResendFailed = 'Không gửi được email. Kiểm tra kết nối rồi thử lại.';
  static const authBackToLogin = 'Về đăng nhập';
  static const authForgotTitle = 'Quên mật khẩu';
  static const authForgotGuide = 'Nhập email của bạn để yêu cầu liên kết đặt lại mật khẩu.';
  static const authSendLink = 'Gửi liên kết';
  static const authLinkSentPrefix = 'Nếu ';
  static const authLinkSentSuffix = ' đủ điều kiện đặt lại mật khẩu, bạn sẽ nhận được email hướng dẫn.';
  static const authResend = 'Gửi lại';
  static const authSendFailed = 'Không gửi được liên kết. Kiểm tra kết nối rồi thử lại.';
  static const authNewPassword = 'Mật khẩu mới';
  static const authNewPasswordHint = 'Tối thiểu 8 ký tự.';
  static const authReenterPassword = 'Nhập lại mật khẩu mới';
  static const authSavePassword = 'Lưu mật khẩu mới';
  static const authPasswordResetTitle = 'Đặt mật khẩu mới';
  static const authPasswordForPrefix = 'Cho tài khoản ';
  static const authPasswordInvalid = 'Liên kết không còn hiệu lực';
  static const authPasswordInvalidBody = 'Liên kết đặt lại mật khẩu đã hết hạn hoặc đã được dùng. Mở ứng dụng, chọn "Quên mật khẩu?" để nhận liên kết mới.';
  static const authPasswordDoneTitle = 'Đã đặt mật khẩu mới';
  static const authPasswordDoneBody = 'Đã đặt mật khẩu mới. Mở ứng dụng và đăng nhập bằng mật khẩu mới.';
  static const authEmailVerifiedTitle = 'Đã xác minh email';
  static const authEmailVerifiedBody = 'Email đã được xác minh. Bạn có thể quay lại ứng dụng.';
  static const authEmailVerifiedBefore = 'Email này đã được xác minh trước đó.';
  static const authVerifyTitle = 'Xác minh email';
  static const authVerifyInvalidBody = 'Liên kết xác minh không hợp lệ hoặc đã hết hạn. Mở email xác minh mới nhất để thử lại.';
  static const authBackToApp = 'Về ứng dụng';
  static const authNewPasswordRequired = 'Nhập mật khẩu mới.';
  static const authReenterRequired = 'Nhập lại mật khẩu mới.';
  static const authPasswordMismatch = 'Hai mật khẩu chưa giống nhau.';
  static const authOpenVerifyMail = 'Mở hộp thư xác minh';
  static const authReviewVerifyMail = 'Xem lại hộp thư xác minh';
  static const authLocked = 'Bạn đã nhập sai mật khẩu 5 lần. Đăng nhập bằng mật khẩu tạm khoá 15 phút. Vui lòng thử lại sau.';
  static String authLockRemaining(String time) => 'Còn $time';
  static const authSessionExpired = 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
  static const authLoginAgain = 'Đăng nhập lại';
  static const authGooglePickTitle = 'Chọn tài khoản Google';
  static const authGoogleConsentTitle = 'Hoàn tất đăng ký';
  static String authGoogleConsentBody(String email) => 'Bạn đang đăng ký bằng tài khoản Google $email.';
  static String authEmailConsentBody(String email) =>
      'Tài khoản $email chưa hoàn tất đăng ký. Nhập tên của bạn và xác nhận để tiếp tục.';
  static const authGoogleUnverified = 'Email này đã đăng ký bằng mật khẩu nhưng chưa xác minh. Hãy đăng nhập bằng email và mật khẩu trước.';
  static const authCancel = 'Huỷ';

  // Hồ sơ du lịch (RD-73)
  static const profileTitle = 'Hồ sơ du lịch';
  static const profileNote = 'Mọi thông tin đều không bắt buộc. Hồ sơ được dùng khi chuyến đi không nhập sở thích hoặc phương tiện.';
  static const profileLikes = 'Sở thích';
  static const profileStyle = 'Phong cách';
  static const profileOther = 'Thông tin khác';
  static const profileMove = 'Phương tiện yêu thích';
  static const profileMoney = 'Ngân sách thường dùng';
  static const profileAge = 'Tuổi';
  static const profileSave = 'Lưu hồ sơ';
  static const profileSaved = 'Đã lưu hồ sơ du lịch.';
  static const profileMoneyFor = 'Cho một chuyến đi';
  static const profileMoneyInvalid = 'Ngân sách thường dùng phải lớn hơn 0 đ.';
  static const profileAgeInvalid = 'Tuổi không hợp lệ.';
  static const profileAgeUnit = 'tuổi';
  static const profileLeaveTitle = 'Bỏ thay đổi chưa lưu?';
  static const profileStay = 'Ở lại';
  static const profileDiscard = 'Bỏ';
  static const profileClear = 'Xoá';
  static String fromProfile(String value) => 'Theo hồ sơ: $value';
  static String moreItems(int count) => 'và $count mục khác';
  static String profileAgeValue(int age) => '$age tuổi';

  // Trang cá nhân (RD-36)
  static const meSaved = 'Đã lưu';
  static const meWallet = 'Ví';
  static const meSettings = 'Cài đặt';
  static const meFollowersUnit = 'người theo dõi';
  static const meFollowingUnit = 'đang theo dõi';

  /// Tên khi tài khoản chưa đặt tên hiển thị (`Profile.displayName` null, community-api §3.1).
  static const meUnnamed = 'Người dùng';
  static const meAddBio = 'Thêm vài dòng giới thiệu và liên kết mạng xã hội để mọi người biết thêm về bạn.';
  static const meEdit = 'Sửa hồ sơ';
  static String meBeenTo(int cities) => 'Đã tới $cities thành phố';
  static const meOpenBigMap = 'Mở bản đồ lớn';
  static const meTabAll = 'Tất cả';
  static const meTabCheckin = 'Check-in';
  static const meTabTrips = 'Chuyến đi';
  static const meEmptyAllTitle = 'Chưa có gì ở đây';
  static const meEmptyAllBody = 'Check-in một nơi hoặc lên lịch chuyến đầu tiên.';
  static const meEmptyCheckinTitle = 'Bạn chưa check-in nơi nào';
  static const meEmptyCheckinBody = 'Chụp một tấm ảnh ở nơi bạn đang đứng để bắt đầu.';
  static const meEmptyTripsTitle = 'Bạn chưa có chuyến đi nào';
  static const meEmptyTripsBody = 'Kể nơi bạn muốn đến, AI sẽ lên lịch.';
  static const meCheckin = 'Check-in';
  static const meCheckinKind = 'Check-in';
  static const meLike = 'Thích';
  static const meComment = 'Bình luận';
  static const meShare = 'Gửi cho bạn bè';
  static const meSave = 'Lưu';
  static const meTripDays = 'Ngày';
  static const meTripPeople = 'Người đi';
  static const meTripUpcoming = 'Sắp đi';
  static const meTripOngoing = 'Đang đi';
  static const meTripFinished = 'Đã đi';
  static const mePrivacyMeHint = 'Chỉ thành viên chuyến đi xem được.';
  static const mePrivacyLinkHint = 'Ai có link đều xem được.';
  static const mePrivacyAllHint = 'Hiện ở Khám phá, mọi người xem và lưu được.';
  static const meSavedUndo = 'Đã bỏ lưu';
  static const meSavedRemove = 'Bỏ lưu';
  static const meSavedAddressUnknown = 'Địa chỉ: chưa xác định';
  static const meYou = 'Bạn';
  static const meTripKind = 'Chuyến đi';
  static const mePrivate = 'Riêng tư';
  static const meLinkOnly = 'Chỉ link';
  static const mePublic = 'Công khai';
  static const mePrivacyTitle = 'Ai xem được chuyến đi này?';
  static String meWhoSees(String city) => 'Ai xem được chuyến $city';
  static const meEditTitle = 'Sửa hồ sơ';
  static const meDisplayName = 'Tên hiển thị';
  static const meUsername = 'Tên người dùng';
  static const meBio = 'Giới thiệu ngắn';
  static const meBioHint = 'Bạn thích đi đâu, ăn gì?';
  static const meInstagram = 'Instagram';
  static const meFacebook = 'Facebook';
  static const meUsernameTip = 'Bạn bè gõ tên này để mời bạn đi cùng';
  static const meUsernameChars = 'Chỉ dùng chữ cái không dấu, số và dấu gạch dưới';
  static const meUsernameTaken = 'Tên này đã có người dùng';
  static const meUsernameShort = 'Cần ít nhất 3 ký tự';
  static const mePhotoTitle = 'Ảnh đại diện';
  static const mePhotoDefault = 'Hình mặc định';
  static String mePhotoN(int index) => 'Ảnh $index';
  static const mePhotoChanged = 'Đã đổi ảnh đại diện';
  static const meUndo = 'Hoàn tác';
  static const meProfileSaved = 'Đã lưu hồ sơ';
  static const meFollowersTitle = 'Người theo dõi';
  static const meFollowingTitle = 'Đang theo dõi';
  static const meFollow = 'Theo dõi';
  static const meFollowingLabel = 'Đang theo dõi';
  static const meFollowAgain = 'Theo dõi lại';
  static const meNoFollowers = 'Chưa có ai theo dõi bạn. Check-in công khai sẽ giúp mọi người tìm thấy bạn.';
  static const meNoFollowing = 'Bạn chưa theo dõi ai. Mở một bài ở Khám phá rồi chọn Theo dõi, bài của họ sẽ có ở tab Bạn bè.';
  static const meMapCityCountUnit = 'thành phố';
  static const meZoomIn = 'Phóng to';
  static const meZoomOut = 'Thu nhỏ';
  static String meTripsInCity(int trips) => '$trips chuyến đi';
  static String meCheckinsInCity(int checkins) => '$checkins check-in';
  static String meTripCity(String city) => 'Chuyến $city';
  static const meNotBuilt = 'Màn này chưa được xây dựng.';
  static const meMapVietnam = 'Việt Nam';
  static String meAndMorePlaces(int places) => 'và $places nơi';
  static String meDays(int days) => '$days ngày';
  static String meOpening(String label) => 'Đang mở $label';
  static String meOpenProfileLink(String label) => 'Mở $label của bạn';

  // Cài đặt (RD-39)
  static const settingsTitle = 'Cài đặt';
  static const settingsEmailUnknown = 'chưa xác định';
  static const settingsLoginEmail = 'Đăng nhập bằng email';
  static const settingsLoginGoogle = 'Đăng nhập bằng Google';
  static const settingsVerified = 'Đã xác minh';
  static const settingsVerifyBanner = 'Email của bạn chưa được xác minh. Chưa xác minh thì không đặt lại mật khẩu được.';
  static const settingsResendEmail = 'Gửi lại email';
  static const settingsTravelProfile = 'Hồ sơ du lịch';
  static const settingsTravelProfileSub = 'Sở thích và cách đi của bạn';
  static const settingsPreferences = 'Tuỳ chọn';
  static const settingsLanguage = 'Ngôn ngữ';
  static const settingsLangVi = 'Tiếng Việt';
  static const settingsLangEn = 'English';
  static const settingsLanguageSaved = 'Đã lưu ngôn ngữ. Bản này chỉ có chữ tiếng Việt.';
  static const settingsAutoTranslate = 'Tự động dịch bài viết';
  static const settingsAutoTranslateOn = 'Bài tiếng nước ngoài sẽ hiện bằng tiếng Việt';
  static const settingsAutoTranslateOff = 'Bài viết hiện bằng tiếng gốc';
  static const settingsCurrency = 'Tiền tệ';
  static const settingsCurrencyNote = 'Giá gốc là đồng Việt Nam. Tiền khác là số quy đổi ước tính.';
  static const settingsCurrencyVnd = '₫ Việt Nam Đồng';
  static const settingsCurrencyUsd = r'$ Đô la Mỹ';
  static const settingsCurrencyEur = '€ Euro';
  static const settingsCurrencyJpy = '¥ Yên Nhật';
  static const settingsCurrencyKrw = '₩ Won Hàn Quốc';
  static const settingsCurrencyVndSaved = 'Giá hiện bằng đồng Việt Nam';
  static String settingsCurrencySaved(String label) => 'Giá hiện bằng $label, số ước tính';
  static const settingsReferral = 'Nhập mã giới thiệu';
  static const settingsReferralSub = 'Bạn còn 3 ngày để nhập mã';
  static const settingsReferralDone = 'Đã nhập mã giới thiệu';
  static const settingsReferralTitle = 'Nhập mã giới thiệu';
  static const settingsReferralHint = 'Nhập mã của người đã giới thiệu ứng dụng cho bạn. Mã chỉ dùng được trong 3 ngày sau khi đăng ký.';
  static const settingsReferralLabel = 'Mã giới thiệu';
  static const settingsReferralPlaceholder = 'INV-tennguoidung';
  static const settingsReferralSubmit = 'Nhập mã';
  static const settingsReferralNotFound = 'Không tìm thấy mã này. Bạn kiểm tra lại giúp nhé.';
  static const settingsReferralSuccess = 'Đã nhập mã giới thiệu';
  static const settingsDark = 'Giao diện tối';
  static const settingsDarkSaved = 'Đã lưu lựa chọn giao diện tối.';
  static const settingsNotifications = 'Thông báo';
  static const settingsNotificationsTitle = 'Thông báo';
  static const settingsPushOnTheWay = 'Trên đường đi';
  static const settingsPushTogether = 'Đi cùng nhau';
  static const settingsPushCommunity = 'Cộng đồng';
  static const settingsPushReminder = 'Nhắc lịch';
  static const settingsPushReminderSub = '30 phút trước mỗi hoạt động';
  static const settingsPushDelay = 'Trễ giờ và thời tiết';
  static const settingsPushDelaySub = 'Khi có thể trễ hoặc sắp mưa';
  static const settingsPushInvite = 'Lời mời và yêu cầu';
  static const settingsPushInviteSub = 'Ai mời bạn, ai xin vào chuyến';
  static const settingsPushTrip = 'Thay đổi trong chuyến';
  static const settingsPushTripSub = 'Khi có người sửa lịch, ghi chi tiêu';
  static const settingsPushMessage = 'Tin nhắn';
  static const settingsPushFollow = 'Người theo dõi và bài mới';
  static const settingsPushNote = 'Loại đã tắt vẫn có trong mục Thông báo của ứng dụng.';
  static const settingsSupport = 'Hỗ trợ và quyền riêng tư';
  static const settingsReplayGuide = 'Xem lại hướng dẫn';
  static const settingsFeedback = 'Góp ý và báo lỗi';
  static const settingsPrivacy = 'Quyền riêng tư';
  static const settingsAccount = 'Tài khoản';
  static const settingsSignOut = 'Đăng xuất';
  static const settingsDeleteAccount = 'Xoá tài khoản';
  static const settingsSignOutTitle = 'Đăng xuất?';
  static const settingsSignOutBody = 'Chuyến đi đã lưu vẫn còn khi bạn đăng nhập lại.';
  static const settingsSignOutCancel = 'Huỷ';
  static const settingsSignedOut = 'Đã đăng xuất.';
  static const settingsSigningOut = 'Đang đăng xuất…';
  static const settingsSignOutFailed = 'Chưa đăng xuất được. Vui lòng thử lại.';
  static const settingsFeedbackTitle = 'Góp ý và báo lỗi';
  static const settingsFeedbackKind = 'Góp ý';
  static const settingsFeedbackBug = 'Báo lỗi';
  static const settingsFeedbackContent = 'Nội dung';
  static const settingsFeedbackHint = 'Bạn muốn ứng dụng tốt hơn ở chỗ nào?';
  static const settingsFeedbackBugHint = 'Bạn đang làm gì thì gặp lỗi?';
  static const settingsFeedbackSend = 'Gửi';
  static const settingsFeedbackSent = 'Đã gửi. Cảm ơn bạn đã góp ý';

  // Cài đặt (RD-39): nhóm Hoạt động của bạn, offline, ngôn ngữ, tiền tệ
  static const settingsYourActivity = 'Hoạt động của bạn';
  static const settingsContributePlace = 'Đóng góp địa điểm';
  static const settingsMyContributions = 'Đóng góp của tôi';
  static const settingsInvitations = 'Lời mời';
  static const settingsRequests = 'Yêu cầu';
  static const settingsBlockedPeople = 'Người đã chặn';
  static const settingsPrivacyPolicy = 'Chính sách quyền riêng tư';
  static const settingsTerms = 'Điều khoản sử dụng';
  static const settingsVersion = 'Phiên bản 1.0.0';
  static const settingsNotificationsOff = 'Đang tắt';
  static const settingsOffline = 'Dùng khi mất mạng';
  static const settingsOfflineOn = 'Đang bật';
  static const settingsLanguageTitle = 'Chọn ngôn ngữ';
  static const settingsCurrencyTitle = 'Chọn tiền tệ';
  static const settingsLanguageSavedToast = 'Bản mẫu này chỉ có chữ tiếng Việt';
  static const languageNames = [
    'Tiếng Việt',
    'English',
    'ไทย',
    '日本語',
    '繁體中文',
    '简体中文',
    'Русский',
    'हिन्दी',
    '한국어',
    'Français',
    'Deutsch',
    'Español',
  ];
  static const languageCodes = ['vi', 'en', 'th', 'ja', 'zh-TW', 'zh-CN', 'ru', 'hi', 'ko', 'fr', 'de', 'es'];
  static const currencyCodes = ['VND', 'USD', 'EUR', 'GBP', 'JPY', 'KRW', 'THB', 'SGD', 'AUD'];
  static const currencySymbols = ['₫', r'$', '€', '£', '¥', '₩', '฿', r'S$', r'A$'];
  static const currencyNames = [
    'Việt Nam Đồng',
    'Đô la Mỹ',
    'Euro',
    'Bảng Anh',
    'Yên Nhật',
    'Won Hàn Quốc',
    'Baht Thái Lan',
    'Đô la Singapore',
    'Đô la Úc',
  ];

  // Dùng khi mất mạng (RD-39 f, g, h, i, k) — chỉ mô phỏng
  static const offlineTitle = 'Dùng khi mất mạng';
  static const offlineToggle = 'Không dùng mạng';
  static const offlineToggleSub = 'Chỉ dùng dữ liệu đã tải. Thay đổi được gửi khi bạn dùng mạng lại.';
  static const offlineBadge = 'Không dùng mạng';
  static const offlinePending = 'Chờ gửi';
  static const offlinePendingSub = 'Thay đổi đang giữ trên máy';
  static const offlineChanges = 'Thay đổi của bạn';
  static const offlineSending = 'Đang gửi…';
  static const offlineSent = 'Đã gửi xong';
  static String offlineConflict(String who, String trip) => '$who cũng sửa $trip';
  static const offlinePickVersion = 'Chọn bản';
  static const offlineOnTrips = 'Chuyến đi trên máy';
  static const offlineTripsNote = 'Chuyến đã tải xem và sửa được khi không có mạng.';
  static const offlineTripsEmpty = 'Chuyến đi có lịch trình sẽ hiện ở đây để bạn tải về trước khi đi.';
  static const offlineDownload = 'Tải về';
  static const offlineDownloading = 'Đang tải…';
  static String offlineDownloaded(String time) => 'Đã tải $time';
  static const offlineNotDownloaded = 'Chưa tải về máy';
  static String offlineDownloadTrip(String trip) => 'Tải chuyến $trip';
  static String offlineRemoveTrip(String trip) => 'Xoá bản đã tải của chuyến $trip';
  static const offlineGotNetwork = 'Đang dùng dữ liệu đã tải';
  static const offlineBackOnline = 'Đã dùng mạng trở lại';
  static const offlineSendingChanges = 'Đang gửi thay đổi của bạn…';
  static const offlineSentChanges = 'Đã gửi xong thay đổi của bạn';
  static const offlineConflictToast = 'Có chỗ hai người cùng sửa, bạn chọn bản giữ lại nhé';
  static const offlinePendingRemove = 'Chuyến này còn thay đổi chưa gửi, chưa xoá được';
  static const offlineRemoved = 'Đã xoá bản trên máy, chuyến đi vẫn còn';
  static String offlineDownloadedToast(String trip) => 'Đã tải chuyến $trip';
  static const offlineNeedNetwork = 'Phần này cần có mạng';
  static const offlineNeedNetworkBody = 'Các chuyến đi đã tải vẫn xem và sửa được.';
  static const offlineUseNetwork = 'Dùng mạng trở lại';
  static const offlineViewTrips = 'Xem chuyến đã tải';
  static const offlineNotDownloadedTitle = 'Chuyến đi chưa tải';
  static String offlineNotDownloadedBody(String trip) => 'Chuyến $trip chưa tải về máy';
  static const offlineNotDownloadedHint = 'Cần có mạng để mở chuyến đi này.';
  static const offlineActionBlocked = 'Việc này cần có mạng. Bạn đang tắt mạng trong Cài đặt';
  static const offlineEditSaving = 'Đang gửi thay đổi của chuyến';
  static const offlineEditDone = 'Đã lưu thay đổi trên máy';
  static const offlineClose = 'Đóng';

  // Đã lưu (màn con của RD-36)
  static const savedTitle = 'Đã lưu';
  static const savedPlaces = 'Địa điểm';
  static const savedPosts = 'Bài viết';
  static const savedPlans = 'Lịch trình';
  static const savedEvents = 'Sự kiện';
  static const savedEmptyPlace = 'Chưa lưu nơi nào';
  static const savedEmptyPlaceHint = 'Chạm dấu trang ở một địa điểm để giữ lại, kèm lý do bạn muốn tới.';
  static const savedEmptyPost = 'Chưa lưu bài nào';
  static const savedEmptyPostHint = 'Chạm dấu trang dưới một bài ở Khám phá.';
  static const savedEmptyPlan = 'Chưa lưu lịch trình nào';
  static const savedEmptyPlanHint = 'Lưu lịch trình của mọi người để dùng cho chuyến sau.';
  static const savedEmptyEvent = 'Chưa lưu sự kiện nào';
  static const savedEmptyEventHint = 'Sự kiện bạn lưu hoặc tham gia sẽ nằm ở đây.';
  static const savedOpenExplore = 'Mở Khám phá';

  // Quyền riêng tư (RD-47)
  static const privacyTitle = 'Quyền riêng tư';
  static const privacyYourChoices = 'Lựa chọn của bạn';
  static const privacyBugReports = 'Gửi báo cáo lỗi';
  static const privacyBugReportsSub = 'Gửi chi tiết lỗi để chúng tôi sửa. Không gửi những gì bạn xem hay tìm.';
  static const privacyBugOn = 'Cảm ơn bạn. Lỗi sẽ được gửi khi ứng dụng gặp sự cố';
  static const privacyBugOff = 'Không gửi báo cáo lỗi nữa';
  static const privacyAiMemory = 'La Cà nhớ sở thích';
  static const privacyAiMemorySub = 'Ăn kiêng, nhịp độ đi, thói quen. Tắt là xoá hết.';
  static const privacyAiMemoryOff = 'Đã tắt và xoá hết ghi nhớ';
  static const privacyAiNotes = 'La Cà đang nhớ';
  static const privacyAiNotesTitle = 'La Cà đang nhớ';
  static const privacyAiNotesEmpty = 'Chưa có gì. Khi trò chuyện, bạn cứ kể, ví dụ "mình ăn chay".';
  static const privacyAiNotesNone = 'Chưa có';
  static const privacyForget = 'Quên: ';
  static const privacyForgot = 'Đã quên: ';
  static const undo = 'Hoàn tác';
  static const privacyGoogle = 'Hiện trang cá nhân trên Google';
  static const privacyGoogleSub = 'Trang của bạn trong ứng dụng vẫn công khai dù bật hay tắt.';
  static const privacyGoogleOn = 'Trang của bạn có thể mất vài ngày mới hiện trên Google';
  static const privacyGoogleOff = 'Google có thể mất vài ngày mới gỡ trang của bạn';
  static const privacyDevicePermissions = 'Quyền trên điện thoại';
  static const privacyLocation = 'Vị trí';
  static const privacyLocationOff = 'Đang tắt';
  static const privacyLocationWhileUsing = 'Khi dùng ứng dụng';
  static const privacyLocationAlways = 'Cả khi không mở';
  static const privacyLocationTitle = 'Vị trí';
  static const privacyLocationBody = 'Dùng để tính giờ tới nơi, báo khi sắp trễ và gợi ý nơi gần bạn.';
  static const privacyLocationBackground = 'Báo trễ khi không mở ứng dụng';
  static const privacyLocationBackgroundSub = 'Chỉ trong những ngày đi, tự tắt khi chuyến đi kết thúc.';
  static const privacyLocationAllow = 'Cho phép vị trí';
  static const privacyLocationStop = 'Ngừng dùng vị trí';
  static const privacyLocationStopped = 'Đã ngừng dùng vị trí';
  static const privacyLocationAllowed = 'Sẽ báo khi bạn có thể trễ từ 15 phút';
  static const privacyNotificationsOn = 'Đang bật';
  static const privacyNotificationsOff = 'Đang tắt';
  static const privacyTexts = 'Văn bản và tài khoản';
  static const privacyPolicy = 'Chính sách quyền riêng tư';
  static const privacyTerms = 'Điều khoản sử dụng';
  static const privacyVersion = 'Phiên bản 1.0 · hiệu lực từ 01/12/2026';
  static const privacyContact = 'Liên hệ về quyền riêng tư: hotro@example.com';
  static const privacyOpenBrowser = 'Mở bằng trình duyệt';
  static const privacyBrowserSample = 'Bản mẫu không mở trình duyệt bên ngoài';
  static const privacyBlockedTitle = 'Người đã chặn';
  static const privacyBlockedNone = 'Bạn chưa chặn ai';
  static const privacyBlockedNote = 'Bạn và người đã chặn không thấy trang, bài và không nhắn tin cho nhau.';
  static const privacyUnblock = 'Bỏ chặn';
  static String privacyUnblockPerson(String name) => '$privacyUnblock $name';
  static const privacyUnblocked = 'Đã bỏ chặn ';
  static const privacyBlockedToast = 'Đã bỏ chặn';
  static const policySections = [
    ('Ai dùng được ứng dụng', ['Ứng dụng dành cho người từ 18 tuổi.']),
    ('Dữ liệu chúng tôi thu thập', [
      'Tài khoản: email, cách đăng nhập, thời điểm và phiên bản điều khoản bạn đã đồng ý. Mật khẩu chỉ lưu ở dạng không đọc được.',
      'Hồ sơ du lịch: tuổi, sở thích, phong cách, ngân sách, phương tiện. Bạn bỏ trống được.',
      'Chuyến đi: điểm đến, ngày, ngân sách, số người, lịch trình và những gì bạn sửa.',
      'Nội dung bạn đăng: bài viết, ảnh, tin nhắn, chi tiêu chung.',
      'Báo cáo lỗi: chỉ khi bạn bật.',
    ]),
    ('Dữ liệu chúng tôi không thu thập', ['Chúng tôi không theo dõi cách bạn dùng ứng dụng và không có quảng cáo.']),
    ('Vị trí', [
      'Chỉ dùng khi bạn cho phép, để tính giờ tới nơi và gợi ý nơi gần bạn. Khi không mở ứng dụng, vị trí chỉ được dùng nếu bạn bật báo trễ, và tự tắt khi chuyến đi kết thúc.',
    ]),
    ('Dữ liệu được dùng làm gì', [
      'Đăng nhập, lập lịch trình, ước tính chi phí, lưu chuyến đi và sửa những phương án bạn báo là không phù hợp.',
    ]),
    ('Chia sẻ với bên cung cấp dịch vụ', [
      'Dịch vụ AI nhận thông tin chuyến đi để lập lịch, không nhận email và họ tên của bạn.',
      'Chúng tôi cũng dùng dịch vụ bản đồ, gửi email và đăng nhập Google.',
    ]),
    ('Lưu giữ và bảo mật', ['Dữ liệu nằm trên máy chủ và được mã hoá khi truyền. Chuyến đi được giữ tới khi bạn xoá.']),
    ('Xoá tài khoản và dữ liệu', [
      'Trong ứng dụng, vào Cài đặt rồi chọn Xoá tài khoản. Bạn cũng xoá được trên trang web.',
      'Dữ liệu đang dùng bị xoá ngay. Bản sao lưu và nhật ký bị xoá trong tối đa 30 ngày. Sau khi xoá thì không khôi phục được.',
    ]),
    ('Khi chính sách thay đổi', ['Mỗi bản đều ghi số phiên bản và ngày có hiệu lực ở đầu trang.']),
  ];
  static const termsSections = [
    ('Điều kiện sử dụng', ['Bạn từ 18 tuổi và chịu trách nhiệm giữ mật khẩu của mình.']),
    ('Lịch trình do AI đề xuất', [
      'AI chỉ đề xuất, bạn là người quyết định. Hãy kiểm tra lại giờ mở cửa và giá trước khi đi.',
    ]),
    ('Giá và thời gian', [
      'Giá, đánh giá và thời gian di chuyển là số ước tính hoặc do bên cung cấp dữ liệu đưa ra, có thể khác thực tế.',
    ]),
    ('Nội dung bạn đăng', [
      'Bài và ảnh vẫn là của bạn. Không đăng nội dung xúc phạm, giả mạo hoặc quảng cáo làm phiền người khác. Bài vi phạm có thể bị gỡ.',
    ]),
    ('Đi cùng người khác', [
      'Người bạn mời vào chuyến xem và sửa được lịch trình. Bạn có thể đổi quyền hoặc đưa họ ra khỏi chuyến.',
    ]),
    ('Ngừng sử dụng', ['Bạn xoá tài khoản lúc nào cũng được trong Cài đặt.']),
  ];

  // Xoá tài khoản (RD-74)
  static const deleteTitle = 'Xoá tài khoản';
  static const deleteIntro = 'Xoá vĩnh viễn tài khoản ';
  static const deleteNow = 'Dữ liệu bị xoá ngay';
  static const deleteAccountRow = 'Tài khoản và Hồ sơ du lịch';
  static const deleteAccountRowSub = 'Đăng xuất khỏi mọi thiết bị';
  static const deleteTripsRow = 'Mọi chuyến đi';
  static const deleteTripsRowSub = 'Cả lịch trình và phương án chờ chọn';
  static const deletePostsRow = 'Bài viết và ảnh';
  static const deletePostsRowSub = 'Những gì bạn đã đăng';
  static const deleteCyclic = 'Dữ liệu xoá theo chu kỳ';
  static const deleteCyclicBody =
      'Bản sao lưu và nhật ký hệ thống được xoá trong tối đa 30 ngày. Bản sao lưu chỉ dùng để phục hồi khi hệ thống gặp sự cố, không dùng để khôi phục tài khoản.';
  static const deleteWarning =
      'Không thể khôi phục tài khoản sau khi xoá. Đăng ký lại cùng email sẽ là tài khoản mới, không có dữ liệu cũ.';
  static const deleteKeep = 'Giữ tài khoản';
  static const deleteAskTitle = 'Xoá vĩnh viễn tài khoản?';
  static const deleteAskBody = 'Mọi chuyến đi và lịch trình sẽ bị xoá ngay và không khôi phục được.';
  static const deleteConfirm = 'Xoá vĩnh viễn';
  static const deleteDeleting = 'Đang xoá…';
  static const deleteDone = 'Tài khoản của bạn đã được xoá.';
  static String deleteTripCount(int count) => '$count chuyến đi';

  // Thông báo (RD-05)
  static const noticeTitle = 'Thông báo';
  static const noticeTabAll = 'Tất cả';
  static const noticeTabInvites = 'Lời mời';
  static const noticeTabRequests = 'Yêu cầu';
  static const noticeToday = 'Hôm nay';
  static const noticeEarlier = 'Trước đó';
  static const noticeYesterday = 'Hôm qua';
  static const noticeReadAll = 'Đọc hết';
  static const noticeReadAllToast = 'Đã đọc hết';
  static const noticeEmpty = 'Chưa có thông báo';
  static const noticeEmptyBody = 'Lời mời, nhắc lịch và việc của nhóm sẽ hiện ở đây.';
  static const noticeInvitesEmpty = 'Chưa có lời mời nào';
  static const noticeInvitesEmptyBody = 'Khi có người mời bạn vào chuyến đi, lời mời sẽ hiện ở đây.';
  static const noticeRequestsEmpty = 'Không có yêu cầu đang chờ';
  static const noticeRequestsEmptyBody = 'Có mã của bạn bè? Nhập mã để xin vào chuyến đi của họ.';
  static const noticeWaitingTitle = 'Chờ bạn đồng ý';
  static const noticeSentTitle = 'Bạn đã gửi';
  static const noticeAccept = 'Đồng ý';
  static const noticeDecline = 'Từ chối';
  static const noticeJoin = 'Tham gia';
  static const noticeSendRequest = 'Gửi yêu cầu';
  static const noticeRequestSent = 'Đã gửi yêu cầu tới ';
  static const noticeCodeAlreadySent = 'Bạn đã gửi yêu cầu, đang chờ đồng ý.';
  static const noticeCodeLabel = 'Mã chuyến đi';
  static const noticeJoinByCode = 'Nhập mã chuyến đi';
  static const noticeCodeHint = 'NT8Q2M';
  static const noticeLockFrom = 'Đi từ';
  static String noticeLockFromPlace(String place, String time) => 'Đi từ $place khoảng $time';
  static String noticeReminderDetail(String time) => 'Lúc $time, hoạt động kế tiếp';
  static String tripOf(String name) => 'Chuyến của $name';
  static const noticeInviteJoined = 'Bạn đã vào chuyến ';
  static const noticeInviteDeclined = 'Đã từ chối lời mời của ';
  static const noticeRequestAccepted = 'Đã đồng ý ';
  static const noticeRequestDeclined = 'Đã từ chối ';
  static String noticeWantsToJoin(String name, String trip) => '$name muốn tham gia chuyến $trip';
  static String noticeWaitingOwner(String owner) => 'Chờ $owner đồng ý';
  static String noticeInvitedYou(String name) => '$name mời bạn đi cùng';
  static String noticeInvitePeople(int people) => '$people người';
  static const noticePermissionTitle = 'Nhắc trước 30 phút';
  static const noticePermissionBody = 'Bật thông báo để không lỡ giờ đi.';
  static const noticePermissionTurnOn = 'Bật thông báo';
  static const noticePermissionAsk = 'Cho phép ứng dụng gửi thông báo cho bạn?';
  static const noticePermissionAllow = 'Cho phép';
  static const noticePermissionDeny = 'Không cho phép';
  static const noticePermissionOnToast = 'Sẽ nhắc bạn 30 phút trước mỗi hoạt động';
  static const noticePermissionOffToast = 'Lịch trình vẫn dùng được như thường';
  static const noticeUnread = 'Chưa đọc';
  static const noticeWithdraw = 'Thu hồi yêu cầu';
  static const noticeWithdrawn = 'Đã thu hồi yêu cầu';
  static const noticeLockTitle = 'Nhắc lịch';
  static const noticeLockNow = 'bây giờ';
  static String noticeLockAhead(int minutes, String place) => '$minutes phút nữa: $place';
  static const noticeLockAddress = 'Địa chỉ chưa xác định';
  static const noticeLockWay = 'Thời gian đi chưa xác định';
  static const noticeLockDirections = 'Chỉ đường';
  static const noticeLockMapLater = 'Bản đồ chuyến đi sẽ có ở bước bản đồ.';
  static const noticeLockToday = 'Xem lịch hôm nay';
  static const noticeLockEmpty = 'Chưa có hoạt động nào để nhắc';
  static String noticeLockDay(String weekday, int day, int month) => '$weekday, $day tháng $month';
  static String noticeDay(int day, int month) => '$day thg $month';
  static String noticeFeedInvite(String city, String span) => 'mời bạn đi $city, $span';
  static String noticeFeedRequest(String trip) => 'muốn tham gia chuyến $trip';

  // Chi tiết hoạt động (RD-57, TASK-028): chữ theo design page rd-57-chi-tiet-hoat-dong và PRD FR-LT-25.
  static const activityOptions = 'Tuỳ chọn hoạt động';
  static const activityChipDay = 'Ngày';
  static const activityChipStart = 'Giờ bắt đầu';
  static const activityChipStay = 'Ở lại';
  static const activityChipTransport = 'Phương tiện';
  static const activityPickTransport = 'Chọn phương tiện';
  static const activityRatingUnknown = 'Đánh giá: chưa xác định';
  static const activityOpeningHours = 'Giờ mở cửa';
  static const activityOpeningUnknown = 'Chưa có giờ mở cửa — hãy kiểm tra trước khi đi';
  static const activityClosed = 'Đóng cửa';
  static const activityOutsideHours = 'Ngoài giờ mở cửa';
  static const activityPinHint = 'AI sẽ không di chuyển hoặc xoá hoạt động này khi tạo lại lịch trình.';
  static const activityPickTime = 'Chọn giờ hoạt động';
  static const activityHour = 'Giờ';
  static const activityMinute = 'Phút';
  static const activityStayFor = 'Ở lại bao lâu?';
  static const activityMoveDay = 'Chuyển sang ngày khác';
  static const activityMoveUp = 'Đưa lên trước';
  static const activityMoveDown = 'Đưa xuống sau';
  static const activityDelete = 'Xoá hoạt động';
  static const activityDeleteBody = 'Các nơi khác giữ nguyên giờ.';
  static const activityReordered = 'Đã đổi thứ tự. Giờ từng nơi giữ nguyên';
  static const activityDeleted = 'Đã xoá';
  static const activityGone = 'Hoạt động này không còn trong lịch.';
  static const activityConflict = 'Hoạt động này vừa được người khác sửa.';
  static const activityReload = 'Tải lại';
  static String activityDeleteTitle(String name) => 'Xoá hoạt động $name?';
  static String activityStartsAt(String time) => 'Bắt đầu lúc $time';
  static String activityMovedToDay(int day) => 'Đã chuyển sang ngày $day';
  static String activityOverlapWith(String name) => 'Trùng giờ với $name';
  static String activityOutsideRange(String open, String close) => 'Ngoài giờ mở cửa ($open – $close)';
  static String activityShiftTo(String time) => 'Đổi sang $time';
  static String activityOpeningOn(String weekday) => '$activityOpeningHours · $weekday';
  static String activityDayRow(String weekday, int day, int month) => '$weekday, $day thg $month';

  // RD-57c, 57f, 57h (TASK-029): dự phòng, ghi chú, ngân sách, chi tiêu của một hoạt động.
  static const activityNote = 'Ghi chú';
  static const activityExpense = 'Chi tiêu';
  static const activityBackup = 'Dự phòng';
  static const activityBackupSwap = 'Đổi sang';
  static const activityBackupAdd = 'Thêm dự phòng';
  static const activityBackupHint = 'Để sẵn một nơi khác, phòng khi mưa hoặc hết chỗ.';
  static const activityBackupNone = 'Chưa có nơi phù hợp quanh đây.';
  static const activityBudgetSet = 'Đặt ngân sách';
  static const activityBudgetEdit = 'Sửa ngân sách';
  static const activityBudgetTitle = 'Ngân sách cho nơi này';
  static const activityBudgetSave = 'Lưu ngân sách';
  static const activityBudgetSaved = 'Đã lưu ngân sách';
  static const activityPlannedUnknown = 'Dự kiến chưa xác định';
  static const activitySpentUnknown = 'Đã chi chưa xác định';
  static const activityNoteAdd = 'Thêm ghi chú';
  static const activityNoteHint = 'Nhớ mang theo, số điện thoại, mã đặt chỗ…';
  static const activityNoteSave = 'Lưu ghi chú';
  static const activityNoteSaved = 'Đã lưu ghi chú';
  static const activityNoteEmpty = 'Chưa có ghi chú';
  static const activityExpenseEmpty = 'Chưa có chi tiêu nào';
  static const expenseAdd = 'Thêm chi tiêu';
  static const expenseAmount = 'Số tiền';
  static const expenseCategory = 'Nhóm chi phí';
  static const expenseDescription = 'Mô tả';
  static const expenseDescriptionHint = 'Chi cho việc gì?';
  static const expenseDate = 'Ngày chi';
  static const expenseWhere = 'Ở đâu';
  static const expenseMissingAmount = 'số tiền';
  static const expenseMissingCategory = 'nhóm chi phí';
  static const expenseDiscardTitle = 'Bỏ thay đổi vừa nhập?';
  static const expenseStay = 'Ở lại';
  static const expenseDiscard = 'Bỏ';
  static const expenseSaved = 'Đã lưu';
  static const expenseAmountRequired = 'Nhập số tiền.';
  static const expenseCategoryRequired = 'Chọn nhóm chi phí.';
  static String activityBackupSwapped(String name) => 'Đã đổi sang $name';
  static String activityBackupRemove(String name) => 'Bỏ $name';
  static String activityRatingPoints(String rating) => '$rating điểm';
  static String activityPlanned(String amount) => 'Dự kiến $amount';
  static String activitySpent(String amount) => 'Đã chi $amount';
  static String expenseMissing(List<String> parts) => 'Còn thiếu: ${parts.join(', ')}';
  static String expenseSavedUsed(int percent) => 'Đã lưu. Đã dùng $percent% ngân sách';
  static String expenseSavedOver(String amount) => 'Đã lưu. Vượt ngân sách $amount';

  // Phương tiện từng chặng: nhãn theo prototype man-63 (LEG) và design RD-58.
  static const transportWalking = 'Đi bộ';
  static const transportMotorbike = 'Xe máy';
  static const transportCar = 'Ô tô';
  static const transportCoach = 'Xe khách';
  static const transportTrain = 'Tàu hoả';
  static const transportFerry = 'Tàu thuỷ';
  static const transportPlane = 'Máy bay';
  static const transportTaxi = 'Taxi, xe công nghệ';

  // Nhóm chi phí (design RD-22, `expense.md` §3.2).
  static const expenseFood = 'Ăn uống';
  static const expenseTransport = 'Di chuyển';
  static const expenseLodging = 'Lưu trú';
  static const expenseTickets = 'Vé';
  static const expenseShopping = 'Mua sắm';
  static const expenseOther = 'Phát sinh';
}
