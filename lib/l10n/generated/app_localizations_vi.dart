// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class L10nVi extends L10n {
  L10nVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Math Sprint';

  @override
  String get settings => 'Cài đặt';

  @override
  String get profileSubtitle => 'Hồ sơ và tùy chọn của bạn';

  @override
  String get phoneLogin => 'Đăng nhập bằng số điện thoại';

  @override
  String get verifyOtp => 'Xác thực bằng mã OTP';

  @override
  String get pushNotifications => 'Thông báo đẩy';

  @override
  String get pushSubtitle => 'Nhận thông báo từ Math Sprint';

  @override
  String get learner => 'Học viên';

  @override
  String get editProfileHint => 'Nhấn để chỉnh sửa hồ sơ';

  @override
  String get sound => 'Âm thanh';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get chooseLanguage => 'Chọn ngôn ngữ';

  @override
  String get version => 'Phiên bản 1.0';

  @override
  String get home => 'Trang chủ';

  @override
  String get games => 'Trò chơi';

  @override
  String get statistics => 'Thống kê';

  @override
  String get hello => 'Xin chào,';

  @override
  String get chooseOperation => 'Chọn phép tính';

  @override
  String get addition => 'Cộng';

  @override
  String get subtraction => 'Trừ';

  @override
  String get multiplication => 'Nhân';

  @override
  String get division => 'Chia';

  @override
  String get suggestedLesson => 'Bài học gợi ý';

  @override
  String get tablePracticeTen => 'Học bảng và luyện 10 câu';

  @override
  String get learnNow => 'Học ngay';

  @override
  String get learningPath => 'Hành trình học';

  @override
  String get seeAll => 'Tất cả ›';

  @override
  String get todayTasks => 'Việc nhỏ hôm nay';

  @override
  String get dailyGoal => 'Mục tiêu trong ngày';

  @override
  String get learnTable => 'Học một bảng';

  @override
  String get challengeTen => 'Thử thách 10 câu';

  @override
  String get openGame => 'Mở một trò chơi';

  @override
  String get thisWeek => 'Tuần này';

  @override
  String get practiceHistoryEmpty => 'Các phiên học sẽ xuất hiện ở đây.';

  @override
  String get quickMath => 'Tính nhanh';

  @override
  String get mathCrossword => 'Giải Toán Ô Chữ';

  @override
  String get multiplicationGameDescription => 'Giải phép nhân trong 60 giây';

  @override
  String get start => 'Bắt đầu';

  @override
  String get leaderboard => 'Bảng xếp hạng';

  @override
  String get close => 'Đóng';

  @override
  String get cancel => 'Hủy';

  @override
  String get save => 'Lưu';

  @override
  String get correct => 'Đúng';

  @override
  String get completed => 'Hoàn thành!';

  @override
  String get goHome => 'Về trang chủ';

  @override
  String get newGame => 'Ván mới';

  @override
  String get centerBoard => 'Về giữa';

  @override
  String get chooseOpponent => 'Chọn đối thủ';

  @override
  String get chooseMode => 'Chọn chế độ chơi';

  @override
  String get gomoku => 'Cờ Caro';

  @override
  String get continueLearning => 'Tiếp tục học';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageChinese => '简体中文';

  @override
  String get allGames => 'Tất cả trò chơi';

  @override
  String get chooseGameHint => 'Chọn một trò để bắt đầu';

  @override
  String get statisticsSubtitle => 'Theo dõi hành trình học của bạn';

  @override
  String get settingsSubtitle => 'Hồ sơ và tùy chọn của bạn';

  @override
  String get practiceHistory => 'Lịch sử luyện tập';

  @override
  String get noPracticeYet =>
      'Chưa có lượt luyện. Hãy bắt đầu một bài học nhé!';

  @override
  String practiceSummary(String correct, String total) {
    return 'Bạn đã trả lời đúng $correct/$total câu. Tiếp tục luyện tập nhé!';
  }

  @override
  String get dailyTasks => 'Việc nhỏ hôm nay';

  @override
  String get yourProgress => 'Tiến độ của bạn';

  @override
  String get playMath => 'Chơi cùng toán';

  @override
  String get gamesLink => 'Trò chơi ›';

  @override
  String get sessionCount => 'Phiên học';

  @override
  String get accuracy => 'Chính xác';

  @override
  String get today => 'Hôm nay';

  @override
  String get learnTableTask => 'Học một bảng';

  @override
  String get challengeTenTask => 'Thử thách 10 câu';

  @override
  String get openGameTask => 'Mở một trò chơi';

  @override
  String get timeUnitDay => 'ngày';

  @override
  String get bingo => 'Bingo';

  @override
  String get mathMaze => 'Mê cung toán học';

  @override
  String get answerSnake => 'Rắn săn đáp án';

  @override
  String get crossword => 'Ô chữ toán học';

  @override
  String get crosswordDescription => 'Điền số theo hàng và cột';

  @override
  String get gomokuDescription => 'Tính đúng để đánh dấu';

  @override
  String get bingoDescription => 'Tìm kết quả trên bảng';

  @override
  String get mazeDescription => 'Giải toán để mở đường thoát';

  @override
  String get snakeDescription => 'Điều khiển rắn ăn số đúng';

  @override
  String get quickRace => 'Đua với thời gian';

  @override
  String get bingoGameDescription => 'Đấu máy hoặc hai người, nối đủ 5 ô.';

  @override
  String get crosswordGameDescription =>
      '50 cấp điền số vào các phép tính giao nhau.';

  @override
  String get confirmOtp => 'Xác nhận mã OTP';

  @override
  String get firebaseMissing =>
      'Firebase chưa được cấu hình. Xem hướng dẫn FIREBASE_SETUP.md trong source.';

  @override
  String get phoneLoginPrivacy =>
      'Phụ huynh hoặc người dùng có thể xác thực bằng SMS. Google xử lý số điện thoại để ngăn lạm dụng.';

  @override
  String get phoneNumber => 'Số điện thoại';

  @override
  String get phoneNumberHint => '+84 hoặc 0…';

  @override
  String get otpCode => 'Mã OTP';

  @override
  String get processing => 'Đang xử lý…';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get sendOtp => 'Gửi mã OTP';

  @override
  String get changePhoneOrResend => 'Đổi số hoặc gửi lại mã';

  @override
  String get playAgain => 'Chơi lại';

  @override
  String get writeAnswer => 'Viết đáp án';

  @override
  String get drawingInstruction =>
      'Viết từng chữ số trong ô, rồi chọn Thêm số.';

  @override
  String get clearDrawing => 'Xóa nét';

  @override
  String get addDigit => 'Thêm số';

  @override
  String get useAnswer => 'Dùng đáp án';

  @override
  String get gomokuWinHint => 'Nối 5 quân liên tiếp để giành chiến thắng.';

  @override
  String get chooseOpponentHint => 'Chọn đối thủ để bắt đầu ván cờ.';

  @override
  String get levelsCompleteTitle => 'Đã hoàn thành 50 cấp!';

  @override
  String get levelsCompleteBody => 'Bạn đã hoàn thành toàn bộ ô chữ toán học.';

  @override
  String get mazeExplorer => 'Milo · Nhà thám hiểm';

  @override
  String get wrongTryAgain => 'Chưa đúng, thử lại nhé!';

  @override
  String get drawingAutoCheck =>
      'Vẽ đáp án từ trái sang phải. Hệ thống sẽ tự kiểm tra.';

  @override
  String get recognitionModelMissing =>
      'Không tải được mô hình nhận diện. Hãy thử lại.';

  @override
  String get editProfile => 'Chỉnh sửa hồ sơ';

  @override
  String get profileEditDescription => 'Đặt tên hiển thị cho hồ sơ học viên.';

  @override
  String get displayName => 'Tên hiển thị';

  @override
  String get quizMode => 'Trắc nghiệm';

  @override
  String get drawMode => 'Vẽ';

  @override
  String get localRecords => 'Thành tích trên thiết bị này';

  @override
  String get leaderboardLoadError => 'Không tải được bảng xếp hạng.';

  @override
  String get playFirstToRecord => 'Chơi một lượt để có thành tích đầu tiên.';

  @override
  String get timeUnitSeconds => 'giây';

  @override
  String get learnAction => 'Học';

  @override
  String get assessmentAction => 'Kiểm tra';

  @override
  String operationTableTitle(String operation, String number) {
    return 'Phép tính $operation $number';
  }

  @override
  String questionProgress(String current, String total) {
    return 'Câu $current / $total';
  }

  @override
  String elapsedTime(String time) {
    return 'Thời gian $time';
  }

  @override
  String get gameWon => 'Bạn đã thắng!';

  @override
  String get gameNotWon => 'Chưa thắng lần này';

  @override
  String get gameWonBody => 'Chúc mừng bạn đã hoàn thành!';

  @override
  String get gameLostBody => 'Thử lại một ván nữa nhé!';

  @override
  String get practicePerfect => 'Tuyệt vời! Bạn đã trả lời đúng tất cả.';

  @override
  String get practiceFinished => 'Bạn đã hoàn thành lượt luyện tập.';

  @override
  String get correctAnswers => 'Câu đúng';

  @override
  String get timeLabel => 'Thời gian';

  @override
  String get back => 'Quay lại';

  @override
  String get correctNextQuestion => 'Chính xác! Câu tiếp theo…';

  @override
  String get learningTime => 'Thời gian học';

  @override
  String timeSpentToday(String minutes) {
    return 'Hôm nay: $minutes phút';
  }

  @override
  String timeSpentWeek(String minutes) {
    return 'Tuần này: $minutes phút';
  }

  @override
  String get learningDays => 'Ngày có học';

  @override
  String get completedSessions => 'Phiên hoàn thành';

  @override
  String get totalXp => 'XP tích lũy';

  @override
  String historyCorrectCount(String correct, String total) {
    return '$correct/$total câu đúng';
  }

  @override
  String historyDateDuration(String date, String seconds) {
    return '$date • $seconds giây';
  }

  @override
  String get minutesShort => 'p';

  @override
  String get answerLabel => 'Đáp án';

  @override
  String get writeNumberManually => 'Viết số bằng tay';

  @override
  String get drawDigitLarger => 'Hãy viết chữ số lớn hơn.';

  @override
  String recognizedDigitEditable(String digit) {
    return 'Đã nhận số $digit. Bạn có thể sửa bên dưới.';
  }

  @override
  String get brushRainbow => 'Cầu vồng';

  @override
  String get brushPencil => 'Bút chì';

  @override
  String get brushInk => 'Mực xanh';

  @override
  String get brushNeon => 'Neon';

  @override
  String get brushSparkle => 'Lấp lánh';

  @override
  String get historySaveFailed => 'Không lưu được lịch sử trên thiết bị.';

  @override
  String get invalidPhoneNumber => 'Số điện thoại không hợp lệ.';

  @override
  String get invalidOtp => 'Mã OTP chưa đúng. Vui lòng thử lại.';

  @override
  String get otpExpired => 'Mã đã hết hạn. Vui lòng gửi lại.';

  @override
  String get tooManyRequests => 'Quá nhiều yêu cầu. Vui lòng thử lại sau.';

  @override
  String get smsQuotaExceeded => 'Đã hết hạn mức SMS Firebase.';

  @override
  String get authenticationFailed => 'Không xác thực được. Vui lòng thử lại.';

  @override
  String get connectionFailed => 'Không kết nối được. Vui lòng thử lại.';

  @override
  String get enterValidPhone => 'Nhập số điện thoại hợp lệ, ví dụ 0912345678.';

  @override
  String get enterSixDigitOtp => 'Nhập đủ 6 chữ số của mã OTP.';

  @override
  String get fcmTokenCopied => 'Đã sao chép FCM token.';

  @override
  String get fcmTokenUnavailable =>
      'Chưa lấy được FCM token. Kiểm tra kết nối và quyền thông báo.';

  @override
  String get firebaseSetupRequired =>
      'Hãy cấu hình Firebase theo FIREBASE_SETUP.md trước.';

  @override
  String get notificationPermissionRequired =>
      'Hãy cấp quyền thông báo trong Cài đặt thiết bị.';

  @override
  String get notificationUpdateFailed =>
      'Không cập nhật được thông báo. Vui lòng thử lại.';

  @override
  String get signOutQuestion => 'Đăng xuất?';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get signOutFailed => 'Không đăng xuất được.';

  @override
  String get androidIosOnly => 'Hỗ trợ trên Android và iOS';

  @override
  String get copyTestToken => 'Sao chép FCM token (thử nghiệm)';

  @override
  String get mazeDoorOpened => 'Đã mở cửa!';

  @override
  String get mazeEscaped => 'Thoát mê cung!';

  @override
  String mazeGatesOpened(String count) {
    return 'Bạn đã mở $count cổng toán học.';
  }

  @override
  String get snakeCorrect => 'Đúng rồi!';

  @override
  String get snakeWrongFood => 'Ăn nhầm đáp án.';

  @override
  String get snakeCollision => 'Va chạm, mất một lượt.';

  @override
  String get snakeVictory => 'Rắn săn xuất sắc!';

  @override
  String get snakeOutOfLives => 'Hết lượt!';

  @override
  String snakeScoreSummary(String wrong, String correct, String total) {
    return '${wrong}Bạn đã ăn đúng $correct/$total đáp án.';
  }

  @override
  String get resume => 'Tiếp tục';

  @override
  String get pause => 'Tạm dừng';

  @override
  String get directionUp => 'Lên';

  @override
  String get directionDown => 'Xuống';

  @override
  String get directionLeft => 'Trái';

  @override
  String get directionRight => 'Phải';

  @override
  String get snakeBoard => 'Bàn rắn săn đáp án';

  @override
  String doorsOpenedCount(String opened, String total) {
    return 'Cửa đã mở $opened/$total';
  }

  @override
  String get explorer => 'Thám hiểm';

  @override
  String get mathDoor => 'Cửa toán';

  @override
  String get mazeExit => 'Lối thoát';

  @override
  String get mazeBoard => 'Bàn mê cung';

  @override
  String get doorOpenedSuccessfully => 'Mở cửa thành công!';

  @override
  String get secretDoor => 'Cánh cửa bí mật';

  @override
  String get miloFoundTheWay => 'Milo đã tìm được đường đi!';

  @override
  String get miloThinkingDoor => 'Milo đang suy nghĩ… Chọn đáp án để mở cửa.';

  @override
  String get emptyCellHint => 'Chạm ô trống để đặt X.';

  @override
  String get fiveStonesConnected => 'Đã nối 5 quân!';

  @override
  String playerTurnMark(String mark) {
    return 'Lượt người chơi $mark';
  }

  @override
  String get machineChoosingMove => 'Máy đang chọn ô…';

  @override
  String get machineWonGomoku => 'Máy đã nối 5 ô.';

  @override
  String get yourTurn => 'Lượt của bạn';

  @override
  String gomokuPlayerWon(String mark) {
    return 'Người chơi $mark thắng!';
  }

  @override
  String get gomokuSubtitle => 'Bàn cờ mở rộng • Nối 5 quân liên tiếp';

  @override
  String get boardLabel => 'Bàn cờ';

  @override
  String stoneCount(String count) {
    return '$count quân';
  }

  @override
  String get gomokuBoardHelp =>
      'Kéo để di chuyển, chụm để phóng to. Chạm ô trống để đánh.';

  @override
  String get playAgainstMachine => 'Đấu máy';

  @override
  String get playerXMachineO => 'Bạn đánh X, máy đánh O';

  @override
  String get twoPlayers => 'Hai người chơi';

  @override
  String get takeTurnsSameDevice => 'Luân phiên đặt X và O trên cùng thiết bị';

  @override
  String playerWon(String player) {
    return 'Người chơi $player thắng!';
  }

  @override
  String get bingoFiveConnected => 'Đã nối đủ 5 ô Bingo.';

  @override
  String bingoRoundTime(String seconds, String round) {
    return '$seconds giây • Lượt $round/25';
  }

  @override
  String get gameIllustration => 'Minh họa trò chơi';

  @override
  String get machineBingo => 'Máy đã Bingo!';

  @override
  String get bingoNoQuestions => 'Hết câu hỏi. Chơi ván mới nhé!';

  @override
  String get bingoWrongCell => 'Chưa đúng, thử ô khác nhé.';

  @override
  String playerNumber(String player) {
    return 'Người chơi $player';
  }

  @override
  String get computer => 'Máy';

  @override
  String get you => 'Bạn';

  @override
  String get bingoInstructions =>
      'Giải phép nhân, chọn kết quả trên bảng 5×5 và nối đủ 5 ô để Bingo.';

  @override
  String get onePlayerVsComputer => 'Một người chơi với máy';

  @override
  String get chooseYourBoardCell => 'Chọn ô trên bảng của bạn';

  @override
  String playerTurnNumber(String player) {
    return 'Đến lượt người chơi $player';
  }

  @override
  String get crosswordHintUsed => 'Đã gợi ý một ô.';

  @override
  String get fillPurpleCells => 'Hãy điền tất cả ô màu tím.';

  @override
  String get crosswordNoAttempts => 'Hết lượt. Hãy thử lại màn này.';

  @override
  String get crosswordEquationIncorrect =>
      'Có phép tính chưa đúng. Chạm ô đã điền để lấy số ra và sửa.';

  @override
  String get crosswordAllCorrect => 'Xuất sắc! Mọi phép tính đều đúng.';

  @override
  String levelCount(String level, String total) {
    return 'Cấp $level / $total';
  }

  @override
  String attemptCount(String count) {
    return '$count lượt';
  }

  @override
  String get nextLevel => 'Cấp tiếp theo';

  @override
  String get viewPath => 'Xem lộ trình';

  @override
  String playLevel(String level) {
    return 'CHƠI VÒNG $level';
  }

  @override
  String quickScoreRow(String correct, String accuracy) {
    return '$correct câu đúng · $accuracy% chính xác';
  }

  @override
  String get timeUp => 'Hết giờ!';

  @override
  String scoreSummary(String correct, String total) {
    return 'Bạn trả lời đúng $correct/$total câu.';
  }

  @override
  String get scoreNotSaved => 'Không lưu được thành tích.';

  @override
  String get dashboardLoadFailed => 'Không đọc được dữ liệu.';
}
