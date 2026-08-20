// UI 字符串常量 —— 集中管理所有硬编码文本

class AppStrings {
  AppStrings._();

  // ============ 首页 ============
  static const String homeTitle = '纪念日';
  static const String totalAnniversaries = '共有纪念日';
  static const String thisMonthAnniversaries = '本月纪念日';
  static const String allAnniversaries = '所有纪念日';
  static const String add = '添加';
  static const String noAnniversaries = '暂无纪念日';
  static const String today = '今天';

  // ============ 空状态 ============
  static const String welcomeTitle = '欢迎使用纪念日';
  static const String emptyHint = '点击右下角按钮，记录第一个重要日子';
  static const String onboardingHint = '可以先看看示例，或点击右下角按钮记录第一个重要日子';
  static const String startFromExample = '从示例开始';

  // ============ 添加/编辑页面 ============
  static const String addAnniversary = '添加纪念日';
  static const String editAnniversary = '编辑纪念日';
  static const String anniversaryName = '纪念日名称';
  static const String nameHint = '请输入纪念日名称';
  static const String date = '日期';
  static const String solar = '阳历';
  static const String lunar = '农历';
  static const String repeat = '重复';
  static const String yearly = '每年';
  static const String monthly = '每月';
  static const String noRepeat = '不重复';
  static const String category = '分类';
  static const String reminder = '提醒';
  static const String enableReminder = '开启提醒';
  static const String advanceReminder = '提前';
  static const String reminderUnit = '天提醒';
  static const String notes = '备注';
  static const String notesHint = '添加备注...';
  static const String save = '保存';
  static const String anniveraryAdded = '已添加纪念日';
  static const String anniveraryUpdated = '已更新纪念日';
  static const String pleaseEnterName = '请输入纪念日名称';

  // ============ 详情页面 ============
  static const String anniversaryInfo = '纪念日信息';
  static const String solarDate = '阳历日期';
  static const String lunarDate = '农历日期';
  static const String calendar = '历法';
  static const String displayMode = '显示模式';
  static const String repeatLabel = '重复';
  static const String timesPassed = '已过';
  static const String timesUnit = '次';
  static const String countdown = '倒计时';
  static const String totalDays = '总天数';
  static const String nextAnniversary = '距下次纪念日';
  static const String timePassed = '纪念日已过';
  static const String together = '在一起';
  static const String edit = '编辑纪念日';
  static const String delete = '删除纪念日';
  static const String deleteAnniversary = '删除纪念日';
  static const String confirmDelete = '确定要删除「{name}」吗？此操作不可撤销。';
  static const String deleteConfirm = '删除';
  static const String cancelled = '取消';
  static const String anniversaryDeleted = '已删除纪念日';
  static const String anniversaryNotFound = '纪念日不存在';
  static const String mayBeDeleted = '可能已被删除';
  static const String backToHome = '返回首页';
  static const String crossMonthHint = '原始 {originalDay} 日在目标月不存在，已适配到 {day} 日';
  static const String countdownOnly = '仅倒计时';
  static const String totalOnly = '仅总天数';
  static const String both = '两者都显示';

  // ============ 详情页 · 今日专属 ============
  static const String todayArrival = '✦ 如约而至';
  static const String todayHere = '就 · 在 · 今 · 天';
  static const String firstAnniversary = '共度 · 第 1 个纪念日';
  static const String nthAnniversary = '共度 · 第 {n} 年';
  static const String solarDateShort = '公历日期';
  static const String firstDate = '首次日期';
  static const String todayInProgress = '进行中';

  // ============ 列表 / 卡片 · 今日专属 ============
  static const String asYouWish = '如约';
  static const String firstNthAnniversary = '✦ 第 1 个纪念日';
  static const String nthAnniversaryShort = '✦ 第 {n} 年';

  // ============ 设置页面 ============
  static const String settings = '设置';
  static const String themeStyle = '主题风格';
  static const String notificationSettings = '通知设置';
  static const String systemNotification = '系统消息通知';
  static const String systemNotificationDesc = '接收应用更新和重要通知';
  static const String generalSettings = '通用设置';
  static const String defaultView = '默认视图';
  static const String list = '列表';
  static const String card = '卡片';
  static const String exportData = '数据导出';
  static const String importData = '数据导入';
  static const String syncToCloud = '数据同步到云端';
  static const String comingSoon = '即将上线';
  static const String about = '关于';
  static const String version = '时忆 v1.0.0';

  // ============ 主题名称 ============
  static const String warmTheme = '温暖治愈';
  static const String warmDesc = '柔和珊瑚色调\n温暖安心的体验';
  static const String minimalTheme = '简约清新';
  static const String minimalDesc = '清新蓝绿色调\n干净极简的界面';
  static const String colorfulTheme = '活泼多彩';
  static const String colorfulDesc = '缤纷彩虹渐变\n充满活力的氛围';
  static const String darkTheme = '精致高级';
  static const String darkDesc = '深邃暗色基底\n金色点缀的质感';
  static const String themeSwitched = '已切换到「{name}」';

  // ============ 通用设置 ============
  static const String festivalCalibration = '节日数据校准';
  static const String festivalCalibrationDesc = '重新计算所有节日的日期数据';
  static const String clearUserData = '清除用户数据';
  static const String clearUserDataDesc = '清空所有纪念日数据';
  static const String clearConfirmTitle = '确认清空';
  static const String clearConfirmMessage = '确定要清空所有纪念日吗？此操作不可恢复。';
  static const String confirm = '确定';

  // ============ 数据导入/导出 ============
  static const String exportViaShare = '通过系统分享导出';
  static const String exportViaShareDesc = '分享到微信、AirDrop、邮件等';
  static const String exportToLocal = '保存到本地文件';
  static const String exportToLocalDesc = '保存到「文件」App';
  static const String exportHint = '导出的文件可用于数据备份或换机迁移';
  static const String exportShareSuccess = '已生成分享';
  static const String exportLocalSuccess = '已保存到文件';
  static const String exportFailed = '导出失败';

  static const String importFromFile = '从本地文件导入';
  static const String importFromFileDesc = '从「文件」App 选择 JSON 文件';
  static const String importFromText = '粘贴 JSON 导入';
  static const String importFromTextDesc = '粘贴导出的 JSON 文本';
  static const String importTextHint = '将导出的 JSON 数据粘贴到下方文本框中';
  static const String importTextPlaceholder = '{"anniversaries": [...], "settings": {...}}';
  static const String importTextEmpty = '请输入 JSON 数据';
  static const String importInvalidJson = 'JSON 格式无效或不是有效的备份文件';
  static const String importNoFileSelected = '未选择文件';
  static const String import = '导入';

  // ============ Toast 消息 ============
  static const String dataCleared = '用户数据已清除';
  static const String festivalCalibrated = '节日数据已校准';
  static const String importReplaced = '已替换，共导入 {count} 条';
  static const String importMerged = '已合并，新增 {count} 条';
  static const String importTitle = '导入数据';
  static const String importMessage = '检测到 {count} 条纪念日，请选择导入方式：合并仅新增不重复条目；替换会清空现有数据。';
  static const String mergeImport = '合并（保留现有）';
  static const String replaceImport = '替换（清空再导入）';

  // ============ 分类 ============
  static const String love = '恋爱';
  static const String birthday = '生日';
  static const String festival = '节日';
  static const String study = '学习';
  static const String work = '工作';
  static const String entertainment = '娱乐';
  static const String other = '其他';
  static const String all = '全部';

  // ============ 日期格式化 ============
  static const String yearMonthDay = '年';
  static const String monthDay = '月';
  static const String day = '日';
  static const String yearUnit = '年';
  static const String dayUnit = '天';
  static const String todayCountdown = '今天';

  // ============ 底部导航 ============
  static const String navHome = '首页';
  static const String navFestivals = '节日';
  static const String navPast = '过往';
  static const String navSettings = '设置';

  // ============ 节日筛选 ============
  static const String allFestivals = '全部';
  static const String legalFestivals = '法定节日';
  static const String traditionalFestivals = '传统节日';
  static const String intlFestivals = '国际节日';

  // ============ 过往页面 ============
  static const String pastTitle = '过往';
  static const String noPastAnniversaries = '暂无过往数据';
  static const String noPastAnniversariesHint = '注：此页面仅展示已过期的不重复纪念日';

  // ============ 设置 - 过往相关 ============
  static const String showPastData = '展示过往数据';
  static const String showPastDataDesc = '在底部导航新增"过往"标签页';
  static const String showPastConfirmTitle = '确认开启';
  static const String showPastConfirmMessage = '将显示 {count} 条已过期数据';
  static const String showPastNoDataTitle = '暂无已过期数据';
  static const String showPastNoDataMessage = '当前无数据，开启后将展示空页面';
  static const String continueEnable = '仍要开启';
  static const String enableConfirm = '继续开启';
}
