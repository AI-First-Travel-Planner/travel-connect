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
  static const homeIdeas = 'Thử một ý tưởng';
  static const homeSharedPlans = 'Lịch trình mọi người đã đi';
  static const homeUsePlan = 'Dùng lịch này';

  // Thông tin chuyến (RD-31)
  static const infoNewTrip = 'Chuyến đi mới';
  static const infoTripInfo = 'Thông tin chuyến';
  static const chooseDestination = 'Chọn điểm đến';
  static const addDestination = 'Thêm';
  static const destination = 'Điểm đến';
  static const destinationOrder = 'Thứ tự điểm đến';
  static const dates = 'Ngày đi và về';
  static const chooseDates = 'Chọn ngày';
  static const budgetWholeTrip = 'Ngân sách cả chuyến';
  static const enterAmount = 'Nhập số tiền';
  static const optional = 'Không bắt buộc';
  static const people = 'Số người';
  static const notChosen = 'Chưa chọn';
  static const goBackTime = 'Giờ đi và về';
  static const interests = 'Sở thích';
  static const transport = 'Phương tiện';
  static const saveForLater = 'Lưu, lên lịch sau';
  static const saveChanges = 'Lưu thay đổi';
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
  static const bothCities = 'Đi giữa các thành phố';
  static const inCity = 'Đi trong thành phố';

  // Chờ AI (RD-61)
  static const planning = 'AI đang lên lịch trình';
  static const planningReady = 'Lịch trình đã sẵn sàng';
  static const planningQuick = 'Thường mất dưới một phút';
  static const planningKeepUsing = 'Bạn cứ dùng app, xong mình báo';
  static const planningMinimize = 'Thu nhỏ, AI vẫn làm tiếp';
  static const planningOptions = 'Mình có 3 phương án cho bạn!';
  static const planningChoices = 'Xem 3 phương án';
  static const planningOtherTrip = 'AI đang lên lịch một chuyến khác. Bạn đợi một chút nhé';
  static const planningDoneToast = 'đã có 3 phương án';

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
  static const optionsWishTitle = 'Bạn muốn đổi gì?';
  static const optionsWishHint = 'Hoặc kể thêm cho AI';
  static const optionsRedoToast = 'Đang lên lịch lại';
  static const optionsFlag = 'Phương án này chưa ổn?';
  static const optionsFlagBody = 'Báo để AI đề xuất tốt hơn. Phương án và lịch trình của bạn không bị thay đổi.';
  static const optionsFlagReason = 'Lý do (không bắt buộc)';
  static const optionsFlagSend = 'Gửi báo cáo';
  static const optionsFlagSent = 'Cảm ơn bạn đã báo. Phương án và lịch trình của bạn không thay đổi.';
  static const optionsDayLeft = 'Còn ngày nữa';
  static const optionsMissing = 'Ước tính chưa gồm';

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
  static const authUsername = 'Tên người dùng';
  static const authUsernameHint = 'Nhập tên người dùng';
  static const authEmail = 'Email';
  static const authEmailHint = 'Nhập địa chỉ email';
  static const authLoginEmailHint = 'Nhập email của bạn';
  static const authPassword = 'Mật khẩu';
  static const authPasswordHint = 'Nhập mật khẩu';
  static const authConfirmPassword = 'Xác nhận mật khẩu';
  static const authConfirmPasswordHint = 'Nhập lại mật khẩu';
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
  static const authUsernameRequired = 'Nhập tên người dùng.';
  static const authEmailRequired = 'Nhập email.';
  static const authEmailInvalid = 'Email không đúng định dạng.';
  static const authPasswordRequired = 'Nhập mật khẩu.';
  static const authPasswordShort = 'Mật khẩu cần tối thiểu 8 ký tự.';
  static const authConfirmRequired = 'Nhập lại mật khẩu.';
  static const authConfirmMismatch = 'Mật khẩu xác nhận không trùng khớp.';
  static const authWrongCredentials = 'Email hoặc mật khẩu không đúng.';
  static const authEmailSent = 'Đã gửi email xác minh tới';
}
