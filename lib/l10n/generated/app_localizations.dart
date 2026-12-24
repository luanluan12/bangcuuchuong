import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('vi'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In vi, this message translates to:
  /// **'Math Sprint'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settings;

  /// No description provided for @profileSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ và tùy chọn của bạn'**
  String get profileSubtitle;

  /// No description provided for @phoneLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng số điện thoại'**
  String get phoneLogin;

  /// No description provided for @verifyOtp.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực bằng mã OTP'**
  String get verifyOtp;

  /// No description provided for @pushNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo đẩy'**
  String get pushNotifications;

  /// No description provided for @pushSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thông báo từ Math Sprint'**
  String get pushSubtitle;

  /// No description provided for @learner.
  ///
  /// In vi, this message translates to:
  /// **'Học viên'**
  String get learner;

  /// No description provided for @editProfileHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhấn để chỉnh sửa hồ sơ'**
  String get editProfileHint;

  /// No description provided for @sound.
  ///
  /// In vi, this message translates to:
  /// **'Âm thanh'**
  String get sound;

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ'**
  String get chooseLanguage;

  /// No description provided for @version.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản 1.0'**
  String get version;

  /// No description provided for @home.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get home;

  /// No description provided for @games.
  ///
  /// In vi, this message translates to:
  /// **'Trò chơi'**
  String get games;

  /// No description provided for @statistics.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê'**
  String get statistics;

  /// No description provided for @hello.
  ///
  /// In vi, this message translates to:
  /// **'Xin chào,'**
  String get hello;

  /// No description provided for @chooseOperation.
  ///
  /// In vi, this message translates to:
  /// **'Chọn phép tính'**
  String get chooseOperation;

  /// No description provided for @addition.
  ///
  /// In vi, this message translates to:
  /// **'Cộng'**
  String get addition;

  /// No description provided for @subtraction.
  ///
  /// In vi, this message translates to:
  /// **'Trừ'**
  String get subtraction;

  /// No description provided for @multiplication.
  ///
  /// In vi, this message translates to:
  /// **'Nhân'**
  String get multiplication;

  /// No description provided for @division.
  ///
  /// In vi, this message translates to:
  /// **'Chia'**
  String get division;

  /// No description provided for @suggestedLesson.
  ///
  /// In vi, this message translates to:
  /// **'Bài học gợi ý'**
  String get suggestedLesson;

  /// No description provided for @tablePracticeTen.
  ///
  /// In vi, this message translates to:
  /// **'Học bảng và luyện 10 câu'**
  String get tablePracticeTen;

  /// No description provided for @learnNow.
  ///
  /// In vi, this message translates to:
  /// **'Học ngay'**
  String get learnNow;

  /// No description provided for @learningPath.
  ///
  /// In vi, this message translates to:
  /// **'Hành trình học'**
  String get learningPath;

  /// No description provided for @seeAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả ›'**
  String get seeAll;

  /// No description provided for @todayTasks.
  ///
  /// In vi, this message translates to:
  /// **'Việc nhỏ hôm nay'**
  String get todayTasks;

  /// No description provided for @dailyGoal.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu trong ngày'**
  String get dailyGoal;

  /// No description provided for @learnTable.
  ///
  /// In vi, this message translates to:
  /// **'Học một bảng'**
  String get learnTable;

  /// No description provided for @challengeTen.
  ///
  /// In vi, this message translates to:
  /// **'Thử thách 10 câu'**
  String get challengeTen;

  /// No description provided for @openGame.
  ///
  /// In vi, this message translates to:
  /// **'Mở một trò chơi'**
  String get openGame;

  /// No description provided for @thisWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này'**
  String get thisWeek;

  /// No description provided for @practiceHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Các phiên học sẽ xuất hiện ở đây.'**
  String get practiceHistoryEmpty;

  /// No description provided for @quickMath.
  ///
  /// In vi, this message translates to:
  /// **'Tính nhanh'**
  String get quickMath;

  /// No description provided for @mathCrossword.
  ///
  /// In vi, this message translates to:
  /// **'Giải Toán Ô Chữ'**
  String get mathCrossword;

  /// No description provided for @multiplicationGameDescription.
  ///
  /// In vi, this message translates to:
  /// **'Giải phép nhân trong 60 giây'**
  String get multiplicationGameDescription;

  /// No description provided for @start.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get start;

  /// No description provided for @leaderboard.
  ///
  /// In vi, this message translates to:
  /// **'Bảng xếp hạng'**
  String get leaderboard;

  /// No description provided for @close.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @correct.
  ///
  /// In vi, this message translates to:
  /// **'Đúng'**
  String get correct;

  /// No description provided for @completed.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành!'**
  String get completed;

  /// No description provided for @goHome.
  ///
  /// In vi, this message translates to:
  /// **'Về trang chủ'**
  String get goHome;

  /// No description provided for @newGame.
  ///
  /// In vi, this message translates to:
  /// **'Ván mới'**
  String get newGame;

  /// No description provided for @centerBoard.
  ///
  /// In vi, this message translates to:
  /// **'Về giữa'**
  String get centerBoard;

  /// No description provided for @chooseOpponent.
  ///
  /// In vi, this message translates to:
  /// **'Chọn đối thủ'**
  String get chooseOpponent;

  /// No description provided for @chooseMode.
  ///
  /// In vi, this message translates to:
  /// **'Chọn chế độ chơi'**
  String get chooseMode;

  /// No description provided for @gomoku.
  ///
  /// In vi, this message translates to:
  /// **'Cờ Caro'**
  String get gomoku;

  /// No description provided for @continueLearning.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục học'**
  String get continueLearning;

  /// No description provided for @languageVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageJapanese.
  ///
  /// In vi, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @languageChinese.
  ///
  /// In vi, this message translates to:
  /// **'简体中文'**
  String get languageChinese;

  /// No description provided for @allGames.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả trò chơi'**
  String get allGames;

  /// No description provided for @chooseGameHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một trò để bắt đầu'**
  String get chooseGameHint;

  /// No description provided for @statisticsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi hành trình học của bạn'**
  String get statisticsSubtitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ và tùy chọn của bạn'**
  String get settingsSubtitle;

  /// No description provided for @practiceHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử luyện tập'**
  String get practiceHistory;

  /// No description provided for @noPracticeYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lượt luyện. Hãy bắt đầu một bài học nhé!'**
  String get noPracticeYet;

  /// No description provided for @practiceSummary.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã trả lời đúng {correct}/{total} câu. Tiếp tục luyện tập nhé!'**
  String practiceSummary(String correct, String total);

  /// No description provided for @dailyTasks.
  ///
  /// In vi, this message translates to:
  /// **'Việc nhỏ hôm nay'**
  String get dailyTasks;

  /// No description provided for @yourProgress.
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ của bạn'**
  String get yourProgress;

  /// No description provided for @playMath.
  ///
  /// In vi, this message translates to:
  /// **'Chơi cùng toán'**
  String get playMath;

  /// No description provided for @gamesLink.
  ///
  /// In vi, this message translates to:
  /// **'Trò chơi ›'**
  String get gamesLink;

  /// No description provided for @sessionCount.
  ///
  /// In vi, this message translates to:
  /// **'Phiên học'**
  String get sessionCount;

  /// No description provided for @accuracy.
  ///
  /// In vi, this message translates to:
  /// **'Chính xác'**
  String get accuracy;

  /// No description provided for @today.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get today;

  /// No description provided for @learnTableTask.
  ///
  /// In vi, this message translates to:
  /// **'Học một bảng'**
  String get learnTableTask;

  /// No description provided for @challengeTenTask.
  ///
  /// In vi, this message translates to:
  /// **'Thử thách 10 câu'**
  String get challengeTenTask;

  /// No description provided for @openGameTask.
  ///
  /// In vi, this message translates to:
  /// **'Mở một trò chơi'**
  String get openGameTask;

  /// No description provided for @timeUnitDay.
  ///
  /// In vi, this message translates to:
  /// **'ngày'**
  String get timeUnitDay;

  /// No description provided for @bingo.
  ///
  /// In vi, this message translates to:
  /// **'Bingo'**
  String get bingo;

  /// No description provided for @mathMaze.
  ///
  /// In vi, this message translates to:
  /// **'Mê cung toán học'**
  String get mathMaze;

  /// No description provided for @answerSnake.
  ///
  /// In vi, this message translates to:
  /// **'Rắn săn đáp án'**
  String get answerSnake;

  /// No description provided for @crossword.
  ///
  /// In vi, this message translates to:
  /// **'Ô chữ toán học'**
  String get crossword;

  /// No description provided for @crosswordDescription.
  ///
  /// In vi, this message translates to:
  /// **'Điền số theo hàng và cột'**
  String get crosswordDescription;

  /// No description provided for @gomokuDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tính đúng để đánh dấu'**
  String get gomokuDescription;

  /// No description provided for @bingoDescription.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kết quả trên bảng'**
  String get bingoDescription;

  /// No description provided for @mazeDescription.
  ///
  /// In vi, this message translates to:
  /// **'Giải toán để mở đường thoát'**
  String get mazeDescription;

  /// No description provided for @snakeDescription.
  ///
  /// In vi, this message translates to:
  /// **'Điều khiển rắn ăn số đúng'**
  String get snakeDescription;

  /// No description provided for @quickRace.
  ///
  /// In vi, this message translates to:
  /// **'Đua với thời gian'**
  String get quickRace;

  /// No description provided for @bingoGameDescription.
  ///
  /// In vi, this message translates to:
  /// **'Đấu máy hoặc hai người, nối đủ 5 ô.'**
  String get bingoGameDescription;

  /// No description provided for @crosswordGameDescription.
  ///
  /// In vi, this message translates to:
  /// **'50 cấp điền số vào các phép tính giao nhau.'**
  String get crosswordGameDescription;

  /// No description provided for @confirmOtp.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mã OTP'**
  String get confirmOtp;

  /// No description provided for @firebaseMissing.
  ///
  /// In vi, this message translates to:
  /// **'Firebase chưa được cấu hình. Xem hướng dẫn FIREBASE_SETUP.md trong source.'**
  String get firebaseMissing;

  /// No description provided for @phoneLoginPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh hoặc người dùng có thể xác thực bằng SMS. Google xử lý số điện thoại để ngăn lạm dụng.'**
  String get phoneLoginPrivacy;

  /// No description provided for @phoneNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get phoneNumber;

  /// No description provided for @phoneNumberHint.
  ///
  /// In vi, this message translates to:
  /// **'+84 hoặc 0…'**
  String get phoneNumberHint;

  /// No description provided for @otpCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP'**
  String get otpCode;

  /// No description provided for @processing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý…'**
  String get processing;

  /// No description provided for @confirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get confirm;

  /// No description provided for @sendOtp.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã OTP'**
  String get sendOtp;

  /// No description provided for @changePhoneOrResend.
  ///
  /// In vi, this message translates to:
  /// **'Đổi số hoặc gửi lại mã'**
  String get changePhoneOrResend;

  /// No description provided for @playAgain.
  ///
  /// In vi, this message translates to:
  /// **'Chơi lại'**
  String get playAgain;

  /// No description provided for @writeAnswer.
  ///
  /// In vi, this message translates to:
  /// **'Viết đáp án'**
  String get writeAnswer;

  /// No description provided for @drawingInstruction.
  ///
  /// In vi, this message translates to:
  /// **'Viết từng chữ số trong ô, rồi chọn Thêm số.'**
  String get drawingInstruction;

  /// No description provided for @clearDrawing.
  ///
  /// In vi, this message translates to:
  /// **'Xóa nét'**
  String get clearDrawing;

  /// No description provided for @addDigit.
  ///
  /// In vi, this message translates to:
  /// **'Thêm số'**
  String get addDigit;

  /// No description provided for @useAnswer.
  ///
  /// In vi, this message translates to:
  /// **'Dùng đáp án'**
  String get useAnswer;

  /// No description provided for @gomokuWinHint.
  ///
  /// In vi, this message translates to:
  /// **'Nối 5 quân liên tiếp để giành chiến thắng.'**
  String get gomokuWinHint;

  /// No description provided for @chooseOpponentHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn đối thủ để bắt đầu ván cờ.'**
  String get chooseOpponentHint;

  /// No description provided for @levelsCompleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành 50 cấp!'**
  String get levelsCompleteTitle;

  /// No description provided for @levelsCompleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã hoàn thành toàn bộ ô chữ toán học.'**
  String get levelsCompleteBody;

  /// No description provided for @mazeExplorer.
  ///
  /// In vi, this message translates to:
  /// **'Milo · Nhà thám hiểm'**
  String get mazeExplorer;

  /// No description provided for @wrongTryAgain.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đúng, thử lại nhé!'**
  String get wrongTryAgain;

  /// No description provided for @drawingAutoCheck.
  ///
  /// In vi, this message translates to:
  /// **'Vẽ đáp án từ trái sang phải. Hệ thống sẽ tự kiểm tra.'**
  String get drawingAutoCheck;

  /// No description provided for @recognitionModelMissing.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được mô hình nhận diện. Hãy thử lại.'**
  String get recognitionModelMissing;

  /// No description provided for @editProfile.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get editProfile;

  /// No description provided for @profileEditDescription.
  ///
  /// In vi, this message translates to:
  /// **'Đặt tên hiển thị cho hồ sơ học viên.'**
  String get profileEditDescription;

  /// No description provided for @displayName.
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get displayName;

  /// No description provided for @quizMode.
  ///
  /// In vi, this message translates to:
  /// **'Trắc nghiệm'**
  String get quizMode;

  /// No description provided for @drawMode.
  ///
  /// In vi, this message translates to:
  /// **'Vẽ'**
  String get drawMode;

  /// No description provided for @localRecords.
  ///
  /// In vi, this message translates to:
  /// **'Thành tích trên thiết bị này'**
  String get localRecords;

  /// No description provided for @leaderboardLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được bảng xếp hạng.'**
  String get leaderboardLoadError;

  /// No description provided for @playFirstToRecord.
  ///
  /// In vi, this message translates to:
  /// **'Chơi một lượt để có thành tích đầu tiên.'**
  String get playFirstToRecord;

  /// No description provided for @timeUnitSeconds.
  ///
  /// In vi, this message translates to:
  /// **'giây'**
  String get timeUnitSeconds;

  /// No description provided for @learnAction.
  ///
  /// In vi, this message translates to:
  /// **'Học'**
  String get learnAction;

  /// No description provided for @assessmentAction.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get assessmentAction;

  /// No description provided for @operationTableTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phép tính {operation} {number}'**
  String operationTableTitle(String operation, String number);

  /// No description provided for @questionProgress.
  ///
  /// In vi, this message translates to:
  /// **'Câu {current} / {total}'**
  String questionProgress(String current, String total);

  /// No description provided for @elapsedTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian {time}'**
  String elapsedTime(String time);

  /// No description provided for @gameWon.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã thắng!'**
  String get gameWon;

  /// No description provided for @gameNotWon.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thắng lần này'**
  String get gameNotWon;

  /// No description provided for @gameWonBody.
  ///
  /// In vi, this message translates to:
  /// **'Chúc mừng bạn đã hoàn thành!'**
  String get gameWonBody;

  /// No description provided for @gameLostBody.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại một ván nữa nhé!'**
  String get gameLostBody;

  /// No description provided for @practicePerfect.
  ///
  /// In vi, this message translates to:
  /// **'Tuyệt vời! Bạn đã trả lời đúng tất cả.'**
  String get practicePerfect;

  /// No description provided for @practiceFinished.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã hoàn thành lượt luyện tập.'**
  String get practiceFinished;

  /// No description provided for @correctAnswers.
  ///
  /// In vi, this message translates to:
  /// **'Câu đúng'**
  String get correctAnswers;

  /// No description provided for @timeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get timeLabel;

  /// No description provided for @back.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// No description provided for @correctNextQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Chính xác! Câu tiếp theo…'**
  String get correctNextQuestion;

  /// No description provided for @learningTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian học'**
  String get learningTime;

  /// No description provided for @timeSpentToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay: {minutes} phút'**
  String timeSpentToday(String minutes);

  /// No description provided for @timeSpentWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này: {minutes} phút'**
  String timeSpentWeek(String minutes);

  /// No description provided for @learningDays.
  ///
  /// In vi, this message translates to:
  /// **'Ngày có học'**
  String get learningDays;

  /// No description provided for @completedSessions.
  ///
  /// In vi, this message translates to:
  /// **'Phiên hoàn thành'**
  String get completedSessions;

  /// No description provided for @totalXp.
  ///
  /// In vi, this message translates to:
  /// **'XP tích lũy'**
  String get totalXp;

  /// No description provided for @historyCorrectCount.
  ///
  /// In vi, this message translates to:
  /// **'{correct}/{total} câu đúng'**
  String historyCorrectCount(String correct, String total);

  /// No description provided for @historyDateDuration.
  ///
  /// In vi, this message translates to:
  /// **'{date} • {seconds} giây'**
  String historyDateDuration(String date, String seconds);

  /// No description provided for @minutesShort.
  ///
  /// In vi, this message translates to:
  /// **'p'**
  String get minutesShort;

  /// No description provided for @answerLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đáp án'**
  String get answerLabel;

  /// No description provided for @writeNumberManually.
  ///
  /// In vi, this message translates to:
  /// **'Viết số bằng tay'**
  String get writeNumberManually;

  /// No description provided for @drawDigitLarger.
  ///
  /// In vi, this message translates to:
  /// **'Hãy viết chữ số lớn hơn.'**
  String get drawDigitLarger;

  /// No description provided for @recognizedDigitEditable.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhận số {digit}. Bạn có thể sửa bên dưới.'**
  String recognizedDigitEditable(String digit);

  /// No description provided for @brushRainbow.
  ///
  /// In vi, this message translates to:
  /// **'Cầu vồng'**
  String get brushRainbow;

  /// No description provided for @brushPencil.
  ///
  /// In vi, this message translates to:
  /// **'Bút chì'**
  String get brushPencil;

  /// No description provided for @brushInk.
  ///
  /// In vi, this message translates to:
  /// **'Mực xanh'**
  String get brushInk;

  /// No description provided for @brushNeon.
  ///
  /// In vi, this message translates to:
  /// **'Neon'**
  String get brushNeon;

  /// No description provided for @brushSparkle.
  ///
  /// In vi, this message translates to:
  /// **'Lấp lánh'**
  String get brushSparkle;

  /// No description provided for @historySaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được lịch sử trên thiết bị.'**
  String get historySaveFailed;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại không hợp lệ.'**
  String get invalidPhoneNumber;

  /// No description provided for @invalidOtp.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP chưa đúng. Vui lòng thử lại.'**
  String get invalidOtp;

  /// No description provided for @otpExpired.
  ///
  /// In vi, this message translates to:
  /// **'Mã đã hết hạn. Vui lòng gửi lại.'**
  String get otpExpired;

  /// No description provided for @tooManyRequests.
  ///
  /// In vi, this message translates to:
  /// **'Quá nhiều yêu cầu. Vui lòng thử lại sau.'**
  String get tooManyRequests;

  /// No description provided for @smsQuotaExceeded.
  ///
  /// In vi, this message translates to:
  /// **'Đã hết hạn mức SMS Firebase.'**
  String get smsQuotaExceeded;

  /// No description provided for @authenticationFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không xác thực được. Vui lòng thử lại.'**
  String get authenticationFailed;

  /// No description provided for @connectionFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được. Vui lòng thử lại.'**
  String get connectionFailed;

  /// No description provided for @enterValidPhone.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số điện thoại hợp lệ, ví dụ 0912345678.'**
  String get enterValidPhone;

  /// No description provided for @enterSixDigitOtp.
  ///
  /// In vi, this message translates to:
  /// **'Nhập đủ 6 chữ số của mã OTP.'**
  String get enterSixDigitOtp;

  /// No description provided for @fcmTokenCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép FCM token.'**
  String get fcmTokenCopied;

  /// No description provided for @fcmTokenUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lấy được FCM token. Kiểm tra kết nối và quyền thông báo.'**
  String get fcmTokenUnavailable;

  /// No description provided for @firebaseSetupRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hãy cấu hình Firebase theo FIREBASE_SETUP.md trước.'**
  String get firebaseSetupRequired;

  /// No description provided for @notificationPermissionRequired.
  ///
  /// In vi, this message translates to:
  /// **'Hãy cấp quyền thông báo trong Cài đặt thiết bị.'**
  String get notificationPermissionRequired;

  /// No description provided for @notificationUpdateFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không cập nhật được thông báo. Vui lòng thử lại.'**
  String get notificationUpdateFailed;

  /// No description provided for @signOutQuestion.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất?'**
  String get signOutQuestion;

  /// No description provided for @signOut.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get signOut;

  /// No description provided for @signOutFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đăng xuất được.'**
  String get signOutFailed;

  /// No description provided for @androidIosOnly.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ trên Android và iOS'**
  String get androidIosOnly;

  /// No description provided for @copyTestToken.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép FCM token (thử nghiệm)'**
  String get copyTestToken;

  /// No description provided for @mazeDoorOpened.
  ///
  /// In vi, this message translates to:
  /// **'Đã mở cửa!'**
  String get mazeDoorOpened;

  /// No description provided for @mazeEscaped.
  ///
  /// In vi, this message translates to:
  /// **'Thoát mê cung!'**
  String get mazeEscaped;

  /// No description provided for @mazeGatesOpened.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã mở {count} cổng toán học.'**
  String mazeGatesOpened(String count);

  /// No description provided for @snakeCorrect.
  ///
  /// In vi, this message translates to:
  /// **'Đúng rồi!'**
  String get snakeCorrect;

  /// No description provided for @snakeWrongFood.
  ///
  /// In vi, this message translates to:
  /// **'Ăn nhầm đáp án.'**
  String get snakeWrongFood;

  /// No description provided for @snakeCollision.
  ///
  /// In vi, this message translates to:
  /// **'Va chạm, mất một lượt.'**
  String get snakeCollision;

  /// No description provided for @snakeVictory.
  ///
  /// In vi, this message translates to:
  /// **'Rắn săn xuất sắc!'**
  String get snakeVictory;

  /// No description provided for @snakeOutOfLives.
  ///
  /// In vi, this message translates to:
  /// **'Hết lượt!'**
  String get snakeOutOfLives;

  /// No description provided for @snakeScoreSummary.
  ///
  /// In vi, this message translates to:
  /// **'{wrong}Bạn đã ăn đúng {correct}/{total} đáp án.'**
  String snakeScoreSummary(String wrong, String correct, String total);

  /// No description provided for @resume.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get resume;

  /// No description provided for @pause.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng'**
  String get pause;

  /// No description provided for @directionUp.
  ///
  /// In vi, this message translates to:
  /// **'Lên'**
  String get directionUp;

  /// No description provided for @directionDown.
  ///
  /// In vi, this message translates to:
  /// **'Xuống'**
  String get directionDown;

  /// No description provided for @directionLeft.
  ///
  /// In vi, this message translates to:
  /// **'Trái'**
  String get directionLeft;

  /// No description provided for @directionRight.
  ///
  /// In vi, this message translates to:
  /// **'Phải'**
  String get directionRight;

  /// No description provided for @snakeBoard.
  ///
  /// In vi, this message translates to:
  /// **'Bàn rắn săn đáp án'**
  String get snakeBoard;

  /// No description provided for @doorsOpenedCount.
  ///
  /// In vi, this message translates to:
  /// **'Cửa đã mở {opened}/{total}'**
  String doorsOpenedCount(String opened, String total);

  /// No description provided for @explorer.
  ///
  /// In vi, this message translates to:
  /// **'Thám hiểm'**
  String get explorer;

  /// No description provided for @mathDoor.
  ///
  /// In vi, this message translates to:
  /// **'Cửa toán'**
  String get mathDoor;

  /// No description provided for @mazeExit.
  ///
  /// In vi, this message translates to:
  /// **'Lối thoát'**
  String get mazeExit;

  /// No description provided for @mazeBoard.
  ///
  /// In vi, this message translates to:
  /// **'Bàn mê cung'**
  String get mazeBoard;

  /// No description provided for @doorOpenedSuccessfully.
  ///
  /// In vi, this message translates to:
  /// **'Mở cửa thành công!'**
  String get doorOpenedSuccessfully;

  /// No description provided for @secretDoor.
  ///
  /// In vi, this message translates to:
  /// **'Cánh cửa bí mật'**
  String get secretDoor;

  /// No description provided for @miloFoundTheWay.
  ///
  /// In vi, this message translates to:
  /// **'Milo đã tìm được đường đi!'**
  String get miloFoundTheWay;

  /// No description provided for @miloThinkingDoor.
  ///
  /// In vi, this message translates to:
  /// **'Milo đang suy nghĩ… Chọn đáp án để mở cửa.'**
  String get miloThinkingDoor;

  /// No description provided for @emptyCellHint.
  ///
  /// In vi, this message translates to:
  /// **'Chạm ô trống để đặt X.'**
  String get emptyCellHint;

  /// No description provided for @fiveStonesConnected.
  ///
  /// In vi, this message translates to:
  /// **'Đã nối 5 quân!'**
  String get fiveStonesConnected;

  /// No description provided for @playerTurnMark.
  ///
  /// In vi, this message translates to:
  /// **'Lượt người chơi {mark}'**
  String playerTurnMark(String mark);

  /// No description provided for @machineChoosingMove.
  ///
  /// In vi, this message translates to:
  /// **'Máy đang chọn ô…'**
  String get machineChoosingMove;

  /// No description provided for @machineWonGomoku.
  ///
  /// In vi, this message translates to:
  /// **'Máy đã nối 5 ô.'**
  String get machineWonGomoku;

  /// No description provided for @yourTurn.
  ///
  /// In vi, this message translates to:
  /// **'Lượt của bạn'**
  String get yourTurn;

  /// No description provided for @gomokuPlayerWon.
  ///
  /// In vi, this message translates to:
  /// **'Người chơi {mark} thắng!'**
  String gomokuPlayerWon(String mark);

  /// No description provided for @gomokuSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Bàn cờ mở rộng • Nối 5 quân liên tiếp'**
  String get gomokuSubtitle;

  /// No description provided for @boardLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bàn cờ'**
  String get boardLabel;

  /// No description provided for @stoneCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} quân'**
  String stoneCount(String count);

  /// No description provided for @gomokuBoardHelp.
  ///
  /// In vi, this message translates to:
  /// **'Kéo để di chuyển, chụm để phóng to. Chạm ô trống để đánh.'**
  String get gomokuBoardHelp;

  /// No description provided for @playAgainstMachine.
  ///
  /// In vi, this message translates to:
  /// **'Đấu máy'**
  String get playAgainstMachine;

  /// No description provided for @playerXMachineO.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đánh X, máy đánh O'**
  String get playerXMachineO;

  /// No description provided for @twoPlayers.
  ///
  /// In vi, this message translates to:
  /// **'Hai người chơi'**
  String get twoPlayers;

  /// No description provided for @takeTurnsSameDevice.
  ///
  /// In vi, this message translates to:
  /// **'Luân phiên đặt X và O trên cùng thiết bị'**
  String get takeTurnsSameDevice;

  /// No description provided for @playerWon.
  ///
  /// In vi, this message translates to:
  /// **'Người chơi {player} thắng!'**
  String playerWon(String player);

  /// No description provided for @bingoFiveConnected.
  ///
  /// In vi, this message translates to:
  /// **'Đã nối đủ 5 ô Bingo.'**
  String get bingoFiveConnected;

  /// No description provided for @bingoRoundTime.
  ///
  /// In vi, this message translates to:
  /// **'{seconds} giây • Lượt {round}/25'**
  String bingoRoundTime(String seconds, String round);

  /// No description provided for @gameIllustration.
  ///
  /// In vi, this message translates to:
  /// **'Minh họa trò chơi'**
  String get gameIllustration;

  /// No description provided for @machineBingo.
  ///
  /// In vi, this message translates to:
  /// **'Máy đã Bingo!'**
  String get machineBingo;

  /// No description provided for @bingoNoQuestions.
  ///
  /// In vi, this message translates to:
  /// **'Hết câu hỏi. Chơi ván mới nhé!'**
  String get bingoNoQuestions;

  /// No description provided for @bingoWrongCell.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đúng, thử ô khác nhé.'**
  String get bingoWrongCell;

  /// No description provided for @playerNumber.
  ///
  /// In vi, this message translates to:
  /// **'Người chơi {player}'**
  String playerNumber(String player);

  /// No description provided for @computer.
  ///
  /// In vi, this message translates to:
  /// **'Máy'**
  String get computer;

  /// No description provided for @you.
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get you;

  /// No description provided for @bingoInstructions.
  ///
  /// In vi, this message translates to:
  /// **'Giải phép nhân, chọn kết quả trên bảng 5×5 và nối đủ 5 ô để Bingo.'**
  String get bingoInstructions;

  /// No description provided for @onePlayerVsComputer.
  ///
  /// In vi, this message translates to:
  /// **'Một người chơi với máy'**
  String get onePlayerVsComputer;

  /// No description provided for @chooseYourBoardCell.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ô trên bảng của bạn'**
  String get chooseYourBoardCell;

  /// No description provided for @playerTurnNumber.
  ///
  /// In vi, this message translates to:
  /// **'Đến lượt người chơi {player}'**
  String playerTurnNumber(String player);

  /// No description provided for @crosswordHintUsed.
  ///
  /// In vi, this message translates to:
  /// **'Đã gợi ý một ô.'**
  String get crosswordHintUsed;

  /// No description provided for @fillPurpleCells.
  ///
  /// In vi, this message translates to:
  /// **'Hãy điền tất cả ô màu tím.'**
  String get fillPurpleCells;

  /// No description provided for @crosswordNoAttempts.
  ///
  /// In vi, this message translates to:
  /// **'Hết lượt. Hãy thử lại màn này.'**
  String get crosswordNoAttempts;

  /// No description provided for @crosswordEquationIncorrect.
  ///
  /// In vi, this message translates to:
  /// **'Có phép tính chưa đúng. Chạm ô đã điền để lấy số ra và sửa.'**
  String get crosswordEquationIncorrect;

  /// No description provided for @crosswordAllCorrect.
  ///
  /// In vi, this message translates to:
  /// **'Xuất sắc! Mọi phép tính đều đúng.'**
  String get crosswordAllCorrect;

  /// No description provided for @levelCount.
  ///
  /// In vi, this message translates to:
  /// **'Cấp {level} / {total}'**
  String levelCount(String level, String total);

  /// No description provided for @attemptCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} lượt'**
  String attemptCount(String count);

  /// No description provided for @nextLevel.
  ///
  /// In vi, this message translates to:
  /// **'Cấp tiếp theo'**
  String get nextLevel;

  /// No description provided for @viewPath.
  ///
  /// In vi, this message translates to:
  /// **'Xem lộ trình'**
  String get viewPath;

  /// No description provided for @playLevel.
  ///
  /// In vi, this message translates to:
  /// **'CHƠI VÒNG {level}'**
  String playLevel(String level);

  /// No description provided for @quickScoreRow.
  ///
  /// In vi, this message translates to:
  /// **'{correct} câu đúng · {accuracy}% chính xác'**
  String quickScoreRow(String correct, String accuracy);

  /// No description provided for @timeUp.
  ///
  /// In vi, this message translates to:
  /// **'Hết giờ!'**
  String get timeUp;

  /// No description provided for @scoreSummary.
  ///
  /// In vi, this message translates to:
  /// **'Bạn trả lời đúng {correct}/{total} câu.'**
  String scoreSummary(String correct, String total);

  /// No description provided for @scoreNotSaved.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được thành tích.'**
  String get scoreNotSaved;

  /// No description provided for @dashboardLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được dữ liệu.'**
  String get dashboardLoadFailed;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'vi', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'ja':
      return L10nJa();
    case 'vi':
      return L10nVi();
    case 'zh':
      return L10nZh();
  }

  throw FlutterError(
      'L10n.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
