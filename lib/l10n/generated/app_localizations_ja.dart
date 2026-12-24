// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class L10nJa extends L10n {
  L10nJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Math Sprint';

  @override
  String get settings => '設定';

  @override
  String get profileSubtitle => 'プロフィールと設定';

  @override
  String get phoneLogin => '電話番号でログイン';

  @override
  String get verifyOtp => '確認コードで認証';

  @override
  String get pushNotifications => 'プッシュ通知';

  @override
  String get pushSubtitle => 'Math Sprintから通知を受け取る';

  @override
  String get learner => '学習者';

  @override
  String get editProfileHint => 'タップしてプロフィールを編集';

  @override
  String get sound => 'サウンド';

  @override
  String get language => '言語';

  @override
  String get chooseLanguage => '言語を選択';

  @override
  String get version => 'バージョン1.0';

  @override
  String get home => 'ホーム';

  @override
  String get games => 'ゲーム';

  @override
  String get statistics => '統計';

  @override
  String get hello => 'こんにちは、';

  @override
  String get chooseOperation => '計算を選択';

  @override
  String get addition => '足し算';

  @override
  String get subtraction => '引き算';

  @override
  String get multiplication => '掛け算';

  @override
  String get division => '割り算';

  @override
  String get suggestedLesson => 'おすすめのレッスン';

  @override
  String get tablePracticeTen => '九九を学んで10問練習';

  @override
  String get learnNow => '学習する';

  @override
  String get learningPath => '学習の進み具合';

  @override
  String get seeAll => 'すべて見る ›';

  @override
  String get todayTasks => '今日のタスク';

  @override
  String get dailyGoal => '今日の目標';

  @override
  String get learnTable => '九九を学ぶ';

  @override
  String get challengeTen => '10問チャレンジ';

  @override
  String get openGame => 'ゲームを開く';

  @override
  String get thisWeek => '今週';

  @override
  String get practiceHistoryEmpty => '練習記録がここに表示されます。';

  @override
  String get quickMath => '速算';

  @override
  String get mathCrossword => '数学クロスワード';

  @override
  String get multiplicationGameDescription => '60秒で掛け算を解こう';

  @override
  String get start => '開始';

  @override
  String get leaderboard => 'ランキング';

  @override
  String get close => '閉じる';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get correct => '正解';

  @override
  String get completed => '完了！';

  @override
  String get goHome => 'ホームへ';

  @override
  String get newGame => '新しいゲーム';

  @override
  String get centerBoard => '盤面を中央へ';

  @override
  String get chooseOpponent => '対戦相手を選択';

  @override
  String get chooseMode => 'ゲームモードを選択';

  @override
  String get gomoku => '五目並べ';

  @override
  String get continueLearning => '学習を続ける';

  @override
  String get languageVietnamese => 'ベトナム語';

  @override
  String get languageEnglish => '英語';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageChinese => '中国語';

  @override
  String get allGames => 'すべてのゲーム';

  @override
  String get chooseGameHint => 'ゲームを選んで始めましょう';

  @override
  String get statisticsSubtitle => '学習の進み具合を確認';

  @override
  String get settingsSubtitle => 'プロフィールと設定';

  @override
  String get practiceHistory => '練習履歴';

  @override
  String get noPracticeYet => 'まだ練習記録がありません。レッスンを始めましょう！';

  @override
  String practiceSummary(String correct, String total) {
    return '$total問中$correct問正解です。続けて練習しましょう！';
  }

  @override
  String get dailyTasks => '今日のタスク';

  @override
  String get yourProgress => '学習の進み具合';

  @override
  String get playMath => '数学ゲームで遊ぶ';

  @override
  String get gamesLink => 'ゲーム ›';

  @override
  String get sessionCount => '練習回数';

  @override
  String get accuracy => '正答率';

  @override
  String get today => '今日';

  @override
  String get learnTableTask => '九九を学ぶ';

  @override
  String get challengeTenTask => '10問チャレンジ';

  @override
  String get openGameTask => 'ゲームを開く';

  @override
  String get timeUnitDay => '日';

  @override
  String get bingo => 'ビンゴ';

  @override
  String get mathMaze => '数学迷路';

  @override
  String get answerSnake => '答えを探すヘビ';

  @override
  String get crossword => '数学クロスワード';

  @override
  String get crosswordDescription => '縦横の式に数字を入れよう';

  @override
  String get gomokuDescription => '正解して石を置こう';

  @override
  String get bingoDescription => 'ビンゴカードから答えを探そう';

  @override
  String get mazeDescription => '問題を解いて出口を見つけよう';

  @override
  String get snakeDescription => 'ヘビを動かして正解を食べよう';

  @override
  String get quickRace => '時間内に解こう';

  @override
  String get bingoGameDescription => 'AIか友達と対戦し、5マスをつなげよう。';

  @override
  String get crosswordGameDescription => '交差する計算式に数字を入れる全50レベル。';

  @override
  String get confirmOtp => '確認コードを認証';

  @override
  String get firebaseMissing =>
      'Firebaseが設定されていません。ソース内のFIREBASE_SETUP.mdを確認してください。';

  @override
  String get phoneLoginPrivacy => 'SMSで認証できます。Googleは不正防止のため電話番号を処理します。';

  @override
  String get phoneNumber => '電話番号';

  @override
  String get phoneNumberHint => '+84 または 0…';

  @override
  String get otpCode => '確認コード';

  @override
  String get processing => '処理中…';

  @override
  String get confirm => '確認';

  @override
  String get sendOtp => 'コードを送信';

  @override
  String get changePhoneOrResend => '番号を変更または再送信';

  @override
  String get playAgain => 'もう一度遊ぶ';

  @override
  String get writeAnswer => '答えを書く';

  @override
  String get drawingInstruction => '枠内に数字を書き、「数字を追加」をタップしてください。';

  @override
  String get clearDrawing => '描画を消去';

  @override
  String get addDigit => '数字を追加';

  @override
  String get useAnswer => 'この答えを使う';

  @override
  String get gomokuWinHint => '5つの石を一列に並べて勝とう。';

  @override
  String get chooseOpponentHint => '対戦相手を選んでゲームを始めましょう。';

  @override
  String get levelsCompleteTitle => '全50レベルをクリア！';

  @override
  String get levelsCompleteBody => 'すべての数学クロスワードをクリアしました。';

  @override
  String get mazeExplorer => 'Milo · 探検家';

  @override
  String get wrongTryAgain => 'まだ正解ではありません。もう一度！';

  @override
  String get drawingAutoCheck => '左から右へ答えを書いてください。自動で確認します。';

  @override
  String get recognitionModelMissing => '認識モデルを読み込めませんでした。もう一度お試しください。';

  @override
  String get editProfile => 'プロフィールを編集';

  @override
  String get profileEditDescription => '学習者プロフィールの表示名を設定してください。';

  @override
  String get displayName => '表示名';

  @override
  String get quizMode => '選択問題';

  @override
  String get drawMode => '書く';

  @override
  String get localRecords => 'この端末の記録';

  @override
  String get leaderboardLoadError => 'ランキングを読み込めませんでした。';

  @override
  String get playFirstToRecord => '1回プレイして最初の記録を作りましょう。';

  @override
  String get timeUnitSeconds => '秒';

  @override
  String get learnAction => '学ぶ';

  @override
  String get assessmentAction => 'テスト';

  @override
  String operationTableTitle(String operation, String number) {
    return '$numberの$operation';
  }

  @override
  String questionProgress(String current, String total) {
    return '問題 $current / $total';
  }

  @override
  String elapsedTime(String time) {
    return '経過時間 $time';
  }

  @override
  String get gameWon => '勝利！';

  @override
  String get gameNotWon => '今回は勝てませんでした';

  @override
  String get gameWonBody => 'ゲームクリア、おめでとう！';

  @override
  String get gameLostBody => 'もう一度挑戦しましょう！';

  @override
  String get practicePerfect => 'すばらしい！全問正解です。';

  @override
  String get practiceFinished => '練習を完了しました。';

  @override
  String get correctAnswers => '正解数';

  @override
  String get timeLabel => '時間';

  @override
  String get back => '戻る';

  @override
  String get correctNextQuestion => '正解！次の問題へ…';

  @override
  String get learningTime => '学習時間';

  @override
  String timeSpentToday(String minutes) {
    return '今日：$minutes分';
  }

  @override
  String timeSpentWeek(String minutes) {
    return '今週：$minutes分';
  }

  @override
  String get learningDays => '学習した日数';

  @override
  String get completedSessions => '完了したセッション';

  @override
  String get totalXp => '累計XP';

  @override
  String historyCorrectCount(String correct, String total) {
    return '$total問中$correct問正解';
  }

  @override
  String historyDateDuration(String date, String seconds) {
    return '$date • $seconds秒';
  }

  @override
  String get minutesShort => '分';

  @override
  String get answerLabel => '答え';

  @override
  String get writeNumberManually => '数字を手書き';

  @override
  String get drawDigitLarger => 'もう少し大きく数字を書いてください。';

  @override
  String recognizedDigitEditable(String digit) {
    return '数字 $digit と認識しました。下で修正できます。';
  }

  @override
  String get brushRainbow => 'レインボー';

  @override
  String get brushPencil => '鉛筆';

  @override
  String get brushInk => '青インク';

  @override
  String get brushNeon => 'ネオン';

  @override
  String get brushSparkle => 'きらきら';

  @override
  String get historySaveFailed => 'この端末に練習履歴を保存できませんでした。';

  @override
  String get invalidPhoneNumber => '電話番号が正しくありません。';

  @override
  String get invalidOtp => '確認コードが正しくありません。もう一度お試しください。';

  @override
  String get otpExpired => '確認コードの有効期限が切れました。再送信してください。';

  @override
  String get tooManyRequests => 'リクエストが多すぎます。しばらくしてからお試しください。';

  @override
  String get smsQuotaExceeded => 'FirebaseのSMS送信上限に達しました。';

  @override
  String get authenticationFailed => '認証できませんでした。もう一度お試しください。';

  @override
  String get connectionFailed => '接続できませんでした。もう一度お試しください。';

  @override
  String get enterValidPhone => '有効な電話番号を入力してください。';

  @override
  String get enterSixDigitOtp => '確認コードを6桁すべて入力してください。';

  @override
  String get fcmTokenCopied => 'FCMトークンをコピーしました。';

  @override
  String get fcmTokenUnavailable => 'FCMトークンを取得できません。接続と通知権限を確認してください。';

  @override
  String get firebaseSetupRequired =>
      '先にFIREBASE_SETUP.mdに従ってFirebaseを設定してください。';

  @override
  String get notificationPermissionRequired => '端末の設定で通知を許可してください。';

  @override
  String get notificationUpdateFailed => '通知設定を更新できませんでした。もう一度お試しください。';

  @override
  String get signOutQuestion => 'ログアウトしますか？';

  @override
  String get signOut => 'ログアウト';

  @override
  String get signOutFailed => 'ログアウトできませんでした。';

  @override
  String get androidIosOnly => 'AndroidとiOSで利用できます';

  @override
  String get copyTestToken => 'FCMトークンをコピー（テスト）';

  @override
  String get mazeDoorOpened => 'ドアが開きました！';

  @override
  String get mazeEscaped => '迷路を脱出！';

  @override
  String mazeGatesOpened(String count) {
    return '数学の扉を$count個開けました。';
  }

  @override
  String get snakeCorrect => '正解！';

  @override
  String get snakeWrongFood => '間違った答えを食べました。';

  @override
  String get snakeCollision => '衝突しました。ライフを失いました。';

  @override
  String get snakeVictory => 'ヘビの大活躍！';

  @override
  String get snakeOutOfLives => 'ライフがなくなりました！';

  @override
  String snakeScoreSummary(String wrong, String correct, String total) {
    return '$wrong正解を$correct/$total個食べました。';
  }

  @override
  String get resume => '続ける';

  @override
  String get pause => '一時停止';

  @override
  String get directionUp => '上';

  @override
  String get directionDown => '下';

  @override
  String get directionLeft => '左';

  @override
  String get directionRight => '右';

  @override
  String get snakeBoard => '答えを探すヘビの盤面';

  @override
  String doorsOpenedCount(String opened, String total) {
    return '開いたドア $opened/$total';
  }

  @override
  String get explorer => '探検家';

  @override
  String get mathDoor => '数学のドア';

  @override
  String get mazeExit => '出口';

  @override
  String get mazeBoard => '迷路の盤面';

  @override
  String get doorOpenedSuccessfully => 'ドアが開きました！';

  @override
  String get secretDoor => '秘密のドア';

  @override
  String get miloFoundTheWay => 'Miloが道を見つけました！';

  @override
  String get miloThinkingDoor => 'Miloが考えています…答えを選んでドアを開けましょう。';

  @override
  String get emptyCellHint => '空いているマスをタップしてXを置きます。';

  @override
  String get fiveStonesConnected => '5つ並びました！';

  @override
  String playerTurnMark(String mark) {
    return 'プレイヤー$markの番';
  }

  @override
  String get machineChoosingMove => 'コンピューターが考えています…';

  @override
  String get machineWonGomoku => 'コンピューターが5つ並べました。';

  @override
  String get yourTurn => 'あなたの番です';

  @override
  String gomokuPlayerWon(String mark) {
    return 'プレイヤー$markの勝ち！';
  }

  @override
  String get gomokuSubtitle => '拡張盤面 • 5つ並べて勝とう';

  @override
  String get boardLabel => '盤面';

  @override
  String stoneCount(String count) {
    return '$count個';
  }

  @override
  String get gomokuBoardHelp => 'ドラッグで移動、ピンチで拡大します。空きマスをタップして石を置きます。';

  @override
  String get playAgainstMachine => 'コンピューターと対戦';

  @override
  String get playerXMachineO => 'あなたはX、コンピューターはOです';

  @override
  String get twoPlayers => '2人でプレイ';

  @override
  String get takeTurnsSameDevice => '同じ端末で交互にプレイします';

  @override
  String playerWon(String player) {
    return 'プレイヤー$playerの勝ち！';
  }

  @override
  String get bingoFiveConnected => 'ビンゴのマスを5つつなげました。';

  @override
  String bingoRoundTime(String seconds, String round) {
    return '$seconds秒 • $round/25ターン目';
  }

  @override
  String get gameIllustration => 'ゲームのイラスト';

  @override
  String get machineBingo => 'コンピューターがビンゴ！';

  @override
  String get bingoNoQuestions => '問題がなくなりました。新しいゲームを始めましょう！';

  @override
  String get bingoWrongCell => 'まだ正解ではありません。別のマスを試してください。';

  @override
  String playerNumber(String player) {
    return 'プレイヤー$player';
  }

  @override
  String get computer => 'コンピューター';

  @override
  String get you => 'あなた';

  @override
  String get bingoInstructions => '掛け算を解き、5×5の盤面で答えを選び、5マスをつなげてビンゴを目指しましょう。';

  @override
  String get onePlayerVsComputer => '1人でコンピューターと対戦';

  @override
  String get chooseYourBoardCell => '自分の盤面からマスを選んでください';

  @override
  String playerTurnNumber(String player) {
    return 'プレイヤー$playerの番です';
  }

  @override
  String get crosswordHintUsed => 'マスのヒントを表示しました。';

  @override
  String get fillPurpleCells => '紫色のマスをすべて埋めてください。';

  @override
  String get crosswordNoAttempts => '挑戦回数がなくなりました。このレベルをもう一度試してください。';

  @override
  String get crosswordEquationIncorrect =>
      '間違った式があります。入力済みのマスをタップして数字を戻し、修正してください。';

  @override
  String get crosswordAllCorrect => 'すばらしい！すべての式が正解です。';

  @override
  String levelCount(String level, String total) {
    return 'レベル $level / $total';
  }

  @override
  String attemptCount(String count) {
    return '残り$count回';
  }

  @override
  String get nextLevel => '次のレベル';

  @override
  String get viewPath => 'レベル一覧を見る';

  @override
  String playLevel(String level) {
    return 'レベル$levelをプレイ';
  }

  @override
  String quickScoreRow(String correct, String accuracy) {
    return '正解 $correct問 · 正答率 $accuracy%';
  }

  @override
  String get timeUp => '時間切れ！';

  @override
  String scoreSummary(String correct, String total) {
    return '$total問中$correct問正解です。';
  }

  @override
  String get scoreNotSaved => '記録を保存できませんでした。';

  @override
  String get dashboardLoadFailed => 'データを読み込めませんでした。';
}
