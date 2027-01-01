import {
  AchievementDefinition,
  AchievementEventType,
  AchievementFactCondition,
  AchievementGroupDefinition,
  AchievementRule,
  GameAchievementProfile
} from './AchievementModule';

interface PocketAward {
  id: string;
  game: string;
  first: string;
  challenge: string;
  goal: string;
}

function award(id: string, game: string, first: string, challenge: string, goal: string): PocketAward {
  return { id: id, game: game, first: first, challenge: challenge, goal: goal };
}

const POCKET_MEDALS: PocketAward[] = [
  award('miniSudoku', '四季数独', '四季有序', '一笔不改', '填满数独，不改数、不擦除也不撤销。'),
  award('threadArt', '像素织画', '织锦巧手', '落针成画', '只涂图案需要的格子，不标空、不改动、不撤销。'),
  award('tentGrove', '林间露营', '林中安家', '营地规划师', '每顶帐篷一次放好，不收回、不撤销。'),
  award('floralCode', '花束配方', '花语行家', '花店常客', '最多试配五次就猜中整束。'),
  award('canalSpin', '风车水渠', '引水入田', '活水清渠', '在 45 次转动内接通全部田地。'),
  award('twentyFour', '巧算廿四', '心算达人', '巧用乘除', '算出 24 时使用两种以上的运算符。'),
  award('inkTrail', '一笔花径', '笔墨生花', '一路生花', '走完花径，全程不回退或撤销。'),
  award('barnPush', '仓库运粮', '满仓收获', '轻装入库', '在 30 步内让全部粮箱归位。'),
  award('iceGlide', '冰湖取星', '冰上寻星', '冰面飞驰', '滑行不超过 12 次，集齐星星并回窝。'),
  award('juiceSort', '果汁分杯', '分杯高手', '滴水不洒', '倒不超过 20 次，分好四种口味。'),
  award('ringTower', '三柱移塔', '高塔落成', '分毫不差', '用当前环数对应的最少步数移完全部彩环。'),
  award('tileTrail', '归位拼板', '井然有序', '归位能手', '移动不超过 18 步就拼好全部数字。'),
  award('fenceDuel', '圈地小院', '篱笆能手', '大院管家', '单局围住至少 6 个小院并获胜。'),
  award('flipPond', '黑白池塘', '反转胜局', '满池墨色', '胜局结束时，深色棋子至少有 19 枚。'),
  award('pegHill', '孔明跳珠', '独留一珠', '孤珠高手', '从至少 9 颗珠子开始，最后只剩一颗。'),
  award('twigTake', '最后一捆', '运筹帷幄', '速取树枝', '在自己的前 6 回合内赢下对局。'),
  award('seedSow', '播种棋', '颗粒归仓', '丰收时节', '获胜时比电脑多收至少 4 粒种子。'),
  award('queenRoost', '王后栖木', '五鸟安栖', '各安其位', '五次放下王后鸟就完成，不移动、不撤销。'),
  award('bambooLift', '竹楼叠叠', '平地高楼', '稳如磐石', '完成十二层，其中至少一层精准重合。'),
  award('meadowRun', '草坡飞跑', '草地飞毛腿', '一路飞奔', '在第 2 局或更高速度下越过全部石头。'),
  award('fruitRain', '落果小篮', '满篮果香', '一颗不漏', '接满 12 颗苹果时还保有两次机会。'),
  award('sproutSnake', '豆苗小蛇', '豆苗长大', '长蛇穿林', '在第 2 局或更高速度下吃够 10 粒豆。'),
  award('archeryBay', '海湾投篮', '空心入筐', '百步穿筐', '最多投出 7 球就命中 5 球。'),
  award('paddlePals', '桌上对拍', '最佳球手', '铜墙铁壁', '赢下五球并让电脑最多得 3 分。'),
  award('burrow', '萝卜地鼠', '守住菜园', '快手菜农', '前 16 轮内抓住 12 只地鼠。'),
  award('echoBeat', '回声小鼓', '过耳不忘', '鼓点入心', '通过五轮且至少还剩两次机会，允许重听。'),
  award('quickCount', '舒尔特表', '眼疾手快', '眼到手到', '60 秒内按顺序点完，最多点错一次。'),
  award('inkMatch', '彩墨快判', '慧眼识色', '心口如一', '结束时至少还剩 5 秒，含答错扣时。'),
  award('sonar', '寻宝罗盘', '发现宝藏', '三探定宝', '最多探测四次就找到宝箱。'),
  award('paintFlood', '彩田漫灌', '满园同色', '节水巧手', '染完全部田地后，至少还剩一步。'),
  award('riverBoat', '小船过河', '摆渡员', '顺水行舟', '九次航行内送全员过河。'),
  award('balanceFruit', '松果天平', '轻重有数', '心中有秤', '两次以内找到重松果。'),
  award('mirrorPath', '镜子花房', '向阳花', '一缕晨光', '不超过六次调整就照到花。'),
  award('waterJugs', '双壶量水', '分毫不差', '量水能手', '不超过 10 步量出目标。'),
  award('patchwork', '花布铺砖', '新衣裁成', '一气呵成', '不用撤销也不拆片完成铺设。'),
  award('magicSquare', '九宫和阵', '九宫圆满', '方寸有数', '不移动已放好的数字完成九宫。'),
  award('matchEquation', '火柴算式', '火花一闪', '眼明手稳', '第一次移火柴就成功。'),
  award('mentalDash', '口算小摊', '小小账房', '精打细算', '十道题里至多答错一次。'),
  award('changeShop', '找零铺子', '小掌柜', '零钱有方', '不取回硬币，一次交付成功。'),
  award('pieSlice', '分饼茶会', '分饼达人', '恰到好处', '六轮中最多调错一次。'),
  award('dropFour', '四子落棋', '四子同心', '先发制人', '自己落子不超过 12 次获胜。'),
  award('biscuit', '饼干争夺', '甜心胜手', '酥脆一口', '六口内赢下对局。'),
  award('dicePicnic', '骰子野餐', '开席啦', '丰盛野餐', '结算得到至少 45 点。'),
  award('frogSwap', '青蛙换岸', '换岸成功', '步步向前', '不用撤销完成换岸。'),
  award('hikeBag', '远足背包', '准备出发', '轻装上阵', '首次提交就达到最高价值。'),
  award('orchardLink', '果园连线', '牵线果农', '连线巧手', '无须提示就连完所有水果。'),
  award('teaTray', '茶点收纳', '一盘茶点', '留有余地', '收好茶点，盘中最多暂留五枚。'),
  award('quiltBlocks', '拼块清行', '织布能手', '双线齐收', '同一步消掉两条线并获胜。'),
  award('keyMaze', '钥匙迷宫', '找到出口', '认路高手', '走到终点时不超过最短路 8 步。'),
  award('catFence', '猫咪围栏', '猫咪留下', '围栏师傅', '六手以内围住小猫。'),
  award('paperKite', '纸鸢躲雨', '雨过天晴', '风筝高手', '过关时还剩至少两次机会。'),
  award('meteorGuard', '小岛守卫', '守护小岛', '水花连连', '漏接不超过一次并获胜。'),
  award('creekFish', '溪边钓鱼', '钓到啦', '稳稳收线', '钓起三条鱼且最多跑掉一条。'),
  award('timeSense', '心中秒表', '时间旅人', '准点到达', '一局中有一次误差不超过 0.3 秒。'),
  award('sunWheel', '风轮插旗', '彩旗飘扬', '迎风而立', '最多撞旗一次就插满风轮。'),
  award('chickGolf', '鸡仔高尔夫', '果岭开张', '精准小鸟', '三杆以内完成一洞。'),
  award('cushionKart', '鸡仔飞车', '第一圈', '领跑车手', '在一场比赛中拿到前两名。'),
  award('bubblePath', '鸡仔平衡大冒险', '云上初行', '平衡高手', '一次都不掉落就到达终点。'),
  award('lensGarden', '鸡仔的视角魔法', '借景生桥', '换个角度', '四次调整以内连通一座岛。'),
  award('nightBistro', '鸡仔深夜食堂', '夜摊开张', '趁热上桌', '完成营业且没有焦糊的食材。'),
];
const POCKET_SOURCES: string[] = POCKET_MEDALS.map((m: PocketAward) => m.id);

function collectionGroups(): AchievementGroupDefinition[] {
  return POCKET_MEDALS.map((m: PocketAward): AchievementGroupDefinition => {
    return { id: 'pocket-' + m.id, title: m.game, gameId: m.id, placeholderSymbol: '✧' };
  });
}

function collectionProfiles(): GameAchievementProfile[] {
  return POCKET_SOURCES.map((id: string): GameAchievementProfile => {
    return { gameId: id, factKeys: ['won','score','mastered'], eventTypes: ['sessionEnd'] };
  });
}

function collectionMedals(): AchievementDefinition[] {
  const result: AchievementDefinition[] = [];
  POCKET_MEDALS.forEach((m: PocketAward) => {
    const base = 'app/achievements/ach_' + m.id.toLowerCase();
    const group = 'pocket-' + m.id;
    result.push({
      id: m.id+'.first', gameId: m.id, groupId: group, title: m.first, summary: '首次获胜',
      detail: '在「' + m.game + '」完成一次挑战目标。', placeholderSymbol: '✧',
      badgeAssetPath: base + '.svg', progressKind: 'none', target: 1, enabled: true, noticeLevel: 'normal',
      rule: { type: 'eventFact', eventType: 'sessionEnd', condition: { key: 'won', comparison: 'atLeast', value: 1 } }
    });
    result.push({
      id: m.id+'.trio', gameId: m.id, groupId: group, title: m.game+' · 三胜', summary: '累计获胜 3 局',
      detail: '在「'+m.game+'」累计完成三次挑战，不必连胜。已获得的首胜计一次。', placeholderSymbol: '✧',
      badgeAssetPath: base + '_trio.svg', progressKind: 'none', target: 3, enabled: true, noticeLevel: 'normal',
      rule: { type: 'sessionWins' }
    });
    result.push({
      id: m.id+'.master', gameId: m.id, groupId: group, title: m.challenge, summary: m.goal,
      detail: '在「'+m.game+'」获胜并达成以下条件。'+m.goal, placeholderSymbol: '✧',
      badgeAssetPath: base + '_master.svg', progressKind: 'none', target: 1, enabled: true, noticeLevel: 'highlight',
      rule: { type: 'eventAllFacts', eventType: 'sessionEnd', conditions: [
        { key: 'won', comparison: 'equals', value: 1 }, { key: 'mastered', comparison: 'equals', value: 1 }
      ] }
    });
  });
  return result;
}

// Keep the original six-game badge stable as the collection grows.
export const ACHIEVEMENT_ORIGINAL_GAME_IDS: string[] = [
  'rpsBattle',
  'freecell',
  'minesweeper',
  'chicken2048',
  'tetris',
  'suika'
];

export const ACHIEVEMENT_PRIMARY_GAME_IDS: string[] = [
  ...ACHIEVEMENT_ORIGINAL_GAME_IDS, 'starPop', 'bloomLines', 'tangram', 'memoryPairs', 'tenGarden', 'oddYard', ...POCKET_SOURCES
];

// Source routes are separate from stable badge/storage IDs. Legacy games cannot report.
export const ACHIEVEMENT_SOURCE_GAME_IDS: string[] = [
  'starPop',
  'bloomLines',
  'tangram',
  'rpsBattleNext', 'freecellNext', 'minesweeperNext', 'chicken2048Next', 'tetrisNext', 'suikaNext', 'memoryPairs', 'tenGarden', 'oddYard', ...POCKET_SOURCES
];
export function isAchievementSourceGameId(gameId: string): boolean {
  return ACHIEVEMENT_SOURCE_GAME_IDS.includes(gameId);
}

const ACHIEVEMENT_BADGE_ASSET_DIRECTORY: string = 'app/achievements/';

export const ACHIEVEMENT_GROUPS: AchievementGroupDefinition[] = [
  {
    id: 'global',
    title: '合集里程碑',
    gameId: 'global',
    placeholderSymbol: '✦'
  },
  {
    id: 'rpsBattle',
    title: '鸡窝乱斗 · 庭院擂台',
    gameId: 'rpsBattle',
    placeholderSymbol: '✊'
  },
  {
    id: 'freecell',
    title: '空当接龙',
    gameId: 'freecell',
    placeholderSymbol: '♣'
  },
  {
    id: 'minesweeper',
    title: '扫雷',
    gameId: 'minesweeper',
    placeholderSymbol: '✹'
  },
  {
    id: 'chicken2048',
    title: '鸡窝 2048',
    gameId: 'chicken2048',
    placeholderSymbol: '◆'
  },
  {
    id: 'tetris',
    title: '俄罗斯方块 · 方块工坊',
    gameId: 'tetris',
    placeholderSymbol: '▣'
  },
  {
    id: 'suika',
    title: '鸡窝水果摊',
    gameId: 'suika',
    placeholderSymbol: '◉'
  },
  { id: 'tangram', title: '七巧板 · 七巧小院', gameId: 'tangram', placeholderSymbol: '△' },
  { id: 'bloomLines', title: '五子连珠 · 花窗连珠', gameId: 'bloomLines', placeholderSymbol: '✿' },
  { id: 'memoryPairs', title: '记忆翻牌 · 庭院寻双', gameId: 'memoryPairs', placeholderSymbol: '❀' },
  { id: 'starPop', title: '消灭星星 · 星星小院', gameId: 'starPop', placeholderSymbol: '✦' },
  { id: 'tenGarden', title: '凑十小院', gameId: 'tenGarden', placeholderSymbol: '✿' },
  { id: 'oddYard', title: '小院不对劲', gameId: 'oddYard', placeholderSymbol: '◎' },
  ...collectionGroups()
];

export const GAME_ACHIEVEMENT_PROFILES: GameAchievementProfile[] = [
  ...collectionProfiles(),
  { gameId: 'oddYard', factKeys: ['solved', 'gold'], eventTypes: ['sessionEnd'] },
  { gameId: 'tenGarden', factKeys: ['totalGroups', 'totalWins', 'stage', 'won'], eventTypes: ['milestone', 'sessionEnd'] },
  { gameId: 'starPop', factKeys: ['totalCleared', 'maxGroup', 'score'], eventTypes: ['milestone', 'sessionEnd'] },
  { gameId: 'memoryPairs', factKeys: ['totalPairs', 'totalTables', 'pairs', 'attempts'], eventTypes: ['milestone', 'sessionEnd'] },
  { gameId: 'bloomLines', factKeys: ['totalCleared', 'bestScore', 'score', 'moves'], eventTypes: ['milestone', 'sessionEnd'] },
  { gameId: 'tangram', factKeys: ['won', 'collected'], eventTypes: ['sessionEnd'] },
  {
    gameId: 'global',
    factKeys: ['favoriteCount'],
    eventTypes: ['milestone']
  },
  {
    gameId: 'rpsBattle',
    factKeys: ['won', 'supportWon', 'elapsedSec', 'conversions', 'score'],
    eventTypes: ['sessionEnd', 'milestone']
  },
  {
    gameId: 'freecell',
    factKeys: ['won', 'moves', 'elapsedSec', 'score'],
    eventTypes: ['sessionEnd', 'milestone']
  },
  {
    gameId: 'minesweeper',
    factKeys: ['won', 'elapsedSec', 'manualAllMinesFlagged', 'hasEverFlaggedNonMine'],
    eventTypes: ['sessionEnd', 'milestone']
  },
  {
    gameId: 'chicken2048',
    factKeys: ['maxTile', 'movesMade', 'score'],
    eventTypes: ['sessionEnd', 'milestone']
  },
  {
    gameId: 'tetris',
    factKeys: ['score', 'totalLines', 'level', 'maxClearedLines'],
    eventTypes: ['sessionEnd', 'milestone']
  },
  {
    gameId: 'suika',
    factKeys: ['score', 'droppedCount', 'highestMergeLevel', 'madeWatermelon', 'isFinalMerge'],
    eventTypes: ['sessionEnd', 'milestone']
  }
];

export const ACHIEVEMENT_DEFINITIONS: AchievementDefinition[] = [
  {
    id: 'bloomLines.first_flower', groupId: 'bloomLines', gameId: 'bloomLines', title: '第一朵花',
    summary: '消除第一组五颗彩珠', detail: '在花窗连珠消除第一组同色彩珠。轻松、经典均可，移动或新珠带来的消除都算。',
    placeholderSymbol: '✿', badgeAssetPath: 'app/achievements/ach_bloom_first_flower.svg',
    progressKind: 'none', target: 5,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalCleared', comparison: 'atLeast', value: 5 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'bloomLines.score_30', groupId: 'bloomLines', gameId: 'bloomLines', title: '花窗渐满',
    summary: '单局获得 30 分', detail: '在花窗连珠单局获得 30 分。每颗彩珠计 2 分，轻松、经典均可，没有时间限制。',
    placeholderSymbol: '✿', badgeAssetPath: 'app/achievements/ach_bloom_score_30.svg',
    progressKind: 'none', target: 30,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'bestScore', comparison: 'atLeast', value: 30 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'bloomLines.collector', groupId: 'bloomLines', gameId: 'bloomLines', title: '彩珠收藏家',
    summary: '累计消除 30 颗彩珠', detail: '在花窗连珠累计消除 30 颗彩珠，可分多局完成，两种模式共享进度。撤销后重做同一步不会重复累计。',
    placeholderSymbol: '✿', badgeAssetPath: 'app/achievements/ach_bloom_collector.svg',
    progressKind: 'none', target: 30,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalCleared', comparison: 'atLeast', value: 30 } },
    enabled: true, noticeLevel: 'highlight'
  },
  {
    id: 'tangram.first', groupId: 'tangram', gameId: 'tangram', title: '第一块小天地',
    summary: '完成任意一幅七巧板', detail: '在七巧小院拼好第一幅图。可以使用辅助线、提示和撤销，没有时间或步数限制。',
    placeholderSymbol: '△', badgeAssetPath: 'app/achievements/ach_tangram_first.svg',
    progressKind: 'none', target: 1,
    rule: { type: 'eventFact', eventType: 'sessionEnd', condition: { key: 'won', comparison: 'equals', value: 1 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'tangram.three', groupId: 'tangram', gameId: 'tangram', title: '三幅好风景',
    summary: '完成三幅不同的七巧板', detail: '在七巧小院的图鉴收集三幅不同作品。关卡都已开放，可以用辅助线、提示和撤销。',
    placeholderSymbol: '△', badgeAssetPath: 'app/achievements/ach_tangram_three.svg',
    progressKind: 'none', target: 3,
    rule: { type: 'eventFact', eventType: 'sessionEnd', condition: { key: 'collected', comparison: 'atLeast', value: 3 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'tangram.album', groupId: 'tangram', gameId: 'tangram', title: '小院收藏家',
    summary: '完成六幅不同的七巧板', detail: '收集七巧小院首批六幅作品。不要求连续完成，辅助线、提示、撤销均可使用。',
    placeholderSymbol: '△', badgeAssetPath: 'app/achievements/ach_tangram_album.svg',
    progressKind: 'none', target: 6,
    rule: { type: 'eventFact', eventType: 'sessionEnd', condition: { key: 'collected', comparison: 'atLeast', value: 6 } },
    enabled: true, noticeLevel: 'highlight'
  },
  {
    id: 'global.first_settlement',
    groupId: 'global',
    gameId: 'global',
    title: '鸡窝开张',
    summary: '首次完成一局游戏',
    detail: '在任意一款首页游戏中正常结束一局。胜负都算，主动退出和重开不计入；旧版不计入。',
    placeholderSymbol: '✦',
    badgeAssetPath: 'app/achievements/ach_global_first_settlement.svg',
    progressKind: 'totalSessions',
    target: 1,
    rule: { type: 'globalCompletedSessionsAtLeast', target: 1 },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'global.play_six_games',
    groupId: 'global',
    gameId: 'global',
    title: '六边形鸡仔',
    summary: '最初六款游戏各完成一局',
    detail: '鸡窝乱斗、空当接龙、扫雷、2048、俄罗斯方块和鸡窝水果摊各正常结束一局。同一款重复游玩只算一种；空当接龙需通关，旧版不计入。',
    placeholderSymbol: '✦',
    badgeAssetPath: 'app/achievements/ach_global_play_six_games.svg',
    progressKind: 'playedGames',
    target: 6,
    rule: { type: 'globalPlayedGamesAtLeast', target: 6 },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'global.favorite_three',
    groupId: 'global',
    gameId: 'global',
    title: '收藏家',
    summary: '收藏三款游戏',
    detail: '在首页收藏三款游戏，保存成功后解锁。旧版收藏不计入；达成后取消收藏，勋章仍会保留。',
    placeholderSymbol: '✦',
    badgeAssetPath: 'app/achievements/ach_global_favorite_three.svg',
    progressKind: 'favoriteCount',
    target: 3,
    rule: {
      type: 'eventFact',
      eventType: 'milestone',
      condition: { key: 'favoriteCount', comparison: 'atLeast', value: 3 }
    },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'global.complete_ten_sessions',
    groupId: 'global',
    gameId: 'global',
    title: '常驻鸡仔',
    summary: '累计完成十局游戏',
    detail: '在首页游戏中累计正常结束十局，可以重复游玩同一款。旧版、主动退出和重开不计入。',
    placeholderSymbol: '✦',
    badgeAssetPath: 'app/achievements/ach_global_complete_ten_sessions.svg',
    progressKind: 'totalSessions',
    target: 10,
    rule: { type: 'globalCompletedSessionsAtLeast', target: 10 },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'rpsBattle.first_battle',
    groupId: 'rpsBattle',
    gameId: 'rpsBattle',
    title: '庭院初见',
    summary: '完成一局庭院擂台',
    detail: '在新版庭院擂台正常结束一局，胜负都算。快速乱斗、据点、挑战和自定义事件局均可；主动退出和重开不计入。',
    placeholderSymbol: '✊',
    badgeAssetPath: 'app/achievements/ach_rps_battle_first_battle.svg',
    progressKind: 'none',
    target: 1,
    rule: { type: 'eventObserved', eventType: 'sessionEnd' },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'rpsBattle.supporter_wins',
    groupId: 'rpsBattle',
    gameId: 'rpsBattle',
    title: '小队首胜',
    summary: '自己的小队赢得一局',
    detail: '在新版庭院擂台获得一次胜利。不限模式、人数或庭院事件，也可以从第一关挑战开始。',
    placeholderSymbol: '✊',
    badgeAssetPath: 'app/achievements/ach_rps_battle_supporter_wins.svg',
    progressKind: 'none',
    target: 1,
    rule: {
      type: 'eventAllFacts',
      eventType: 'sessionEnd',
      conditions: [
        { key: 'won', comparison: 'equals', value: 1 },
        { key: 'supportWon', comparison: 'equals', value: 1 }
      ]
    },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'rpsBattle.conversion_storm',
    groupId: 'rpsBattle',
    gameId: 'rpsBattle',
    title: '热闹开场',
    summary: '一局发生 12 次转阵',
    detail: '正常结束一局新版庭院擂台，整场累计发生至少 12 次转阵。所有小队的转阵都算，自定义事件局也计入。',
    placeholderSymbol: '✊',
    badgeAssetPath: 'app/achievements/ach_rps_battle_conversion_storm.svg',
    progressKind: 'none',
    target: 12,
    rule: { type: 'eventFact', eventType: 'sessionEnd',
      condition: { key: 'conversions', comparison: 'atLeast', value: 12 } },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'freecell.complete_board',
    groupId: 'freecell',
    gameId: 'freecell',
    title: '纸牌归位',
    summary: '完成一局空当接龙',
    detail: '将四个花色全部整理到基础牌堆。',
    placeholderSymbol: '♣',
    badgeAssetPath: 'app/achievements/ach_freecell_complete_board.svg',
    progressKind: 'none',
    target: 1,
    rule: {
      type: 'eventFact',
      eventType: 'sessionEnd',
      condition: { key: 'won', comparison: 'equals', value: 1 }
    },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'freecell.efficient_win',
    groupId: 'freecell',
    gameId: 'freecell',
    title: '精打细算',
    summary: '200 步内完成一局',
    detail: '在 200 步以内将四个花色全部归位。以本局面板显示的步数为准，可以使用提示、撤销和自动整理。',
    placeholderSymbol: '♣',
    badgeAssetPath: 'app/achievements/ach_freecell_efficient_win.svg',
    progressKind: 'none',
    target: 1,
    rule: { type: 'eventAllFacts', eventType: 'sessionEnd', conditions: [
      { key: 'won', comparison: 'equals', value: 1 },
      { key: 'moves', comparison: 'atMost', value: 200 }
    ] },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'freecell.quick_win',
    groupId: 'freecell',
    gameId: 'freecell',
    title: '疾速清台',
    summary: '15 分钟内完成一局',
    detail: '在 15 分钟内将四个花色全部归位。可以使用自动整理，暂停和离开期间不计时。',
    placeholderSymbol: '♣',
    badgeAssetPath: 'app/achievements/ach_freecell_quick_win.svg',
    progressKind: 'none',
    target: 1,
    rule: { type: 'eventAllFacts', eventType: 'sessionEnd', conditions: [
      { key: 'won', comparison: 'equals', value: 1 },
      { key: 'elapsedSec', comparison: 'atMost', value: 900 }
    ] },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'minesweeper.first_clear',
    groupId: 'minesweeper',
    gameId: 'minesweeper',
    title: '平安出窝',
    summary: '首次成功排雷',
    detail: '在一局正式扫雷中成功打开所有安全格。',
    placeholderSymbol: '✹',
    badgeAssetPath: 'app/achievements/ach_minesweeper_first_clear.svg',
    progressKind: 'none',
    target: 1,
    rule: {
      type: 'eventFact',
      eventType: 'sessionEnd',
      condition: { key: 'won', comparison: 'equals', value: 1 }
    },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'minesweeper.quick_clear',
    groupId: 'minesweeper',
    gameId: 'minesweeper',
    title: '迅捷排雷',
    summary: '3 分钟内完成雷区',
    detail: '在任意难度的庭院探雷中，于 3 分钟内打开所有安全格。暂停期间不计时。',
    placeholderSymbol: '✹',
    badgeAssetPath: 'app/achievements/ach_minesweeper_quick_clear.svg',
    progressKind: 'none',
    target: 1,
    rule: {
      type: 'eventAllFacts',
      eventType: 'sessionEnd',
      conditions: [
        { key: 'won', comparison: 'equals', value: 1 },
        { key: 'elapsedSec', comparison: 'atMost', value: 180 }
      ]
    },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'minesweeper.perfect_flags',
    groupId: 'minesweeper',
    gameId: 'minesweeper',
    title: '旗开得胜',
    summary: '标出全部地雷并通关',
    detail: '在任意难度通关前，手动为所有地雷插旗。允许撤旗改正；通关后自动补上的旗不计入。',
    placeholderSymbol: '✹',
    badgeAssetPath: 'app/achievements/ach_minesweeper_perfect_flags.svg',
    progressKind: 'none',
    target: 1,
    rule: {
      type: 'eventAllFacts',
      eventType: 'sessionEnd',
      conditions: [
        { key: 'won', comparison: 'equals', value: 1 },
        { key: 'manualAllMinesFlagged', comparison: 'equals', value: 1 }
      ]
    },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'chicken2048.reach_256',
    groupId: 'chicken2048',
    gameId: 'chicken2048',
    title: '合成小能手',
    summary: '最大方块达到 256',
    detail: '在暖光叠数中合成 256 方块，达成时即可解锁，无需等到本局结束。',
    placeholderSymbol: '◆',
    badgeAssetPath: 'app/achievements/ach_chicken2048_reach_256.svg',
    progressKind: 'none',
    target: 256,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'maxTile', comparison: 'atLeast', value: 256 }
    },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    // Stable badge IDs preserve earned medals when the targets become gentler.
    id: 'chicken2048.reach_1024',
    groupId: 'chicken2048',
    gameId: 'chicken2048',
    title: '叠数渐佳',
    summary: '最大方块达到 512',
    detail: '在暖光叠数中合成 512 方块，达成时即可解锁。',
    placeholderSymbol: '◆',
    badgeAssetPath: 'app/achievements/ach_chicken2048_reach_1024.svg',
    progressKind: 'none',
    target: 512,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'maxTile', comparison: 'atLeast', value: 512 }
    },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'chicken2048.reach_2048',
    groupId: 'chicken2048',
    gameId: 'chicken2048',
    title: '千格暖光',
    summary: '最大方块达到 1024',
    detail: '在暖光叠数中合成 1024 方块，达成时即可解锁。继续挑战 2048 不影响领取勋章。',
    placeholderSymbol: '◆',
    badgeAssetPath: 'app/achievements/ach_chicken2048_reach_2048.svg',
    progressKind: 'none',
    target: 1024,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'maxTile', comparison: 'atLeast', value: 1024 }
    },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'tetris.first_tetris',
    groupId: 'tetris',
    gameId: 'tetris',
    title: '第一行光',
    summary: '消除第一行方块',
    detail: '在新版方块工坊中完成一次消行，消除一行即可，不必四消。',
    placeholderSymbol: '▣',
    badgeAssetPath: 'app/achievements/ach_tetris_first_tetris.svg',
    progressKind: 'none',
    target: 1,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'maxClearedLines', comparison: 'atLeast', value: 1 }
    },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'tetris.twenty_lines',
    groupId: 'tetris',
    gameId: 'tetris',
    title: '清行不停',
    summary: '单局累计消除 5 行',
    detail: '在同一局新版方块工坊中累计消除五行，可以逐行完成。',
    placeholderSymbol: '▣',
    badgeAssetPath: 'app/achievements/ach_tetris_twenty_lines.svg',
    progressKind: 'none',
    target: 5,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'totalLines', comparison: 'atLeast', value: 5 }
    },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'tetris.level_three',
    groupId: 'tetris',
    gameId: 'tetris',
    title: '方块进阶',
    summary: '单局累计消除 10 行',
    detail: '在同一局新版方块工坊中累计消除十行，无需达到高速等级。',
    placeholderSymbol: '▣',
    badgeAssetPath: 'app/achievements/ach_tetris_level_three.svg',
    progressKind: 'none',
    target: 10,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'totalLines', comparison: 'atLeast', value: 10 }
    },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'suika.score_600',
    groupId: 'suika',
    gameId: 'suika',
    title: '瓜摊开张',
    summary: '本局分数达到 100',
    detail: '在一局新版鸡窝水果摊中达到 100 分，达到时即可解锁。',
    placeholderSymbol: '◉',
    badgeAssetPath: 'app/achievements/ach_suika_score_600.svg',
    progressKind: 'none',
    target: 100,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'score', comparison: 'atLeast', value: 100 }
    },
    enabled: true,
    noticeLevel: 'normal'
  },
  {
    id: 'suika.make_watermelon',
    groupId: 'suika',
    gameId: 'suika',
    title: '小瓜到手',
    summary: '合成一颗小西瓜',
    detail: '在新版鸡窝水果摊将两颗哈密瓜合成小西瓜即可，也接受更高等级的合成。',
    placeholderSymbol: '◉',
    badgeAssetPath: 'app/achievements/ach_suika_make_watermelon.svg',
    progressKind: 'none',
    target: 6,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'highestMergeLevel', comparison: 'atLeast', value: 6 }
    },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'suika.final_merge',
    groupId: 'suika',
    gameId: 'suika',
    title: '西瓜上桌',
    summary: '合成一颗西瓜',
    detail: '在新版鸡窝水果摊将两颗小西瓜合成西瓜即可，无需完成最终合成。',
    placeholderSymbol: '◉',
    badgeAssetPath: 'app/achievements/ach_suika_final_merge.svg',
    progressKind: 'none',
    target: 7,
    rule: {
      type: 'eventFact',
      eventType: 'any',
      condition: { key: 'highestMergeLevel', comparison: 'atLeast', value: 7 }
    },
    enabled: true,
    noticeLevel: 'highlight'
  },
  {
    id: 'memoryPairs.first_pair', groupId: 'memoryPairs', gameId: 'memoryPairs', title: '找到你啦',
    summary: '完成第一次配对', detail: '在庭院寻双找到第一对相同图案，任何模式都可以。',
    placeholderSymbol: '❀', badgeAssetPath: 'app/achievements/ach_memory_first_pair.svg',
    progressKind: 'none', target: 1,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalPairs', comparison: 'atLeast', value: 1 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'memoryPairs.first_table', groupId: 'memoryPairs', gameId: 'memoryPairs', title: '一桌小欢喜',
    summary: '配完任意一桌', detail: '在庭院寻双找齐一桌所有配对。不限模式、翻牌次数与用时。',
    placeholderSymbol: '❀', badgeAssetPath: 'app/achievements/ach_memory_first_table.svg',
    progressKind: 'none', target: 1,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalTables', comparison: 'atLeast', value: 1 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'memoryPairs.collector', groupId: 'memoryPairs', gameId: 'memoryPairs', title: '庭院好记性',
    summary: '累计配对 30 对', detail: '在庭院寻双累计找到 30 对小伙伴，允许分多桌、多次游玩完成，所有模式共享进度。',
    placeholderSymbol: '❀', badgeAssetPath: 'app/achievements/ach_memory_collector.svg',
    progressKind: 'none', target: 30,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalPairs', comparison: 'atLeast', value: 30 } },
    enabled: true, noticeLevel: 'highlight'
  },
  {
    id: 'starPop.first', groupId: 'starPop', gameId: 'starPop', title: '星星见面礼',
    summary: '完成第一次消除', detail: '在星星小院消除第一组相邻同色彩块，轻松和经典模式都可以。',
    placeholderSymbol: '✦', badgeAssetPath: 'app/achievements/ach_star_first.svg',
    progressKind: 'none', target: 2,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalCleared', comparison: 'atLeast', value: 2 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'starPop.cluster', groupId: 'starPop', gameId: 'starPop', title: '一捧小星光',
    summary: '一次消除 8 块', detail: '在星星小院一次消除至少 8 块。可以使用提示和撤销，不限关卡。',
    placeholderSymbol: '✦', badgeAssetPath: 'app/achievements/ach_star_cluster.svg',
    progressKind: 'none', target: 8,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'maxGroup', comparison: 'atLeast', value: 8 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'starPop.collector', groupId: 'starPop', gameId: 'starPop', title: '装满星星罐',
    summary: '累计消除 100 块', detail: '在星星小院累计消除 100 块，两种模式共享进度，可分多次游玩完成。撤销后重走同一段不会重复累计。',
    placeholderSymbol: '✦', badgeAssetPath: 'app/achievements/ach_star_collector.svg',
    progressKind: 'none', target: 100,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalCleared', comparison: 'atLeast', value: 100 } },
    enabled: true, noticeLevel: 'highlight'
  },
  {
    id: 'tenGarden.first', groupId: 'tenGarden', gameId: 'tenGarden', title: '刚好是十',
    summary: '收下第一组十', detail: '在凑十小院把相邻数字凑成 10，收下第一组。入门关也算，可以使用提示。',
    placeholderSymbol: '✿', badgeAssetPath: 'app/achievements/ach_ten_first.svg',
    progressKind: 'none', target: 1,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalGroups', comparison: 'atLeast', value: 1 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'tenGarden.clear', groupId: 'tenGarden', gameId: 'tenGarden', title: '小院初晴',
    summary: '完成第一关', detail: '把任意一盘小院收空，入门关就能完成。不限用时，允许提示、撤销和重试。',
    placeholderSymbol: '✿', badgeAssetPath: 'app/achievements/ach_ten_clear.svg',
    progressKind: 'none', target: 1,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalWins', comparison: 'atLeast', value: 1 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'tenGarden.collector', groupId: 'tenGarden', gameId: 'tenGarden', title: '十全小花篮',
    summary: '累计收下 12 组', detail: '累计收下 12 组十，可分多次完成。每盘按到达的最深进度累计，撤销或重试后重走不会重复计数。',
    placeholderSymbol: '✿', badgeAssetPath: 'app/achievements/ach_ten_collector.svg',
    progressKind: 'none', target: 12,
    rule: { type: 'eventFact', eventType: 'any', condition: { key: 'totalGroups', comparison: 'atLeast', value: 12 } },
    enabled: true, noticeLevel: 'highlight'
  },
  {
    id: 'oddYard.start', groupId: 'oddYard', gameId: 'oddYard', title: '小院访客',
    summary: '解开第一题', detail: '解开小院里的第一道谜题，允许使用提示。', placeholderSymbol: '◎',
    badgeAssetPath: 'app/achievements/ach_odd_start.svg', progressKind: 'none', target: 1,
    rule: { type: 'eventFact', eventType: 'sessionEnd', condition: { key: 'solved', comparison: 'atLeast', value: 1 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'oddYard.gold', groupId: 'oddYard', gameId: 'oddYard', title: '火眼金睛',
    summary: '收获一枚金章', detail: '任意一题全程不用提示解开。', placeholderSymbol: '◎',
    badgeAssetPath: 'app/achievements/ach_odd_gold.svg', progressKind: 'none', target: 1,
    rule: { type: 'eventFact', eventType: 'sessionEnd', condition: { key: 'gold', comparison: 'atLeast', value: 1 } },
    enabled: true, noticeLevel: 'normal'
  },
  {
    id: 'oddYard.all', groupId: 'oddYard', gameId: 'oddYard', title: '侦探毕业',
    summary: '集齐 18 枚印章', detail: '解开三个章节的全部谜题，印章颜色不限。', placeholderSymbol: '◎',
    badgeAssetPath: 'app/achievements/ach_odd_all.svg', progressKind: 'none', target: 18,
    rule: { type: 'eventFact', eventType: 'sessionEnd', condition: { key: 'solved', comparison: 'atLeast', value: 18 } },
    enabled: true, noticeLevel: 'highlight'
  },
  ...collectionMedals()
];

export function achievementDefinitionFor(id: string): AchievementDefinition | undefined {
  return ACHIEVEMENT_DEFINITIONS.find((item: AchievementDefinition) => item.id === id);
}

export function achievementProfileFor(gameId: string): GameAchievementProfile | undefined {
  return GAME_ACHIEVEMENT_PROFILES.find((item: GameAchievementProfile) => item.gameId === gameId);
}

export function isAchievementFactKeyAllowed(gameId: string, factKey: string): boolean {
  const profile = achievementProfileFor(gameId);
  return profile !== undefined && profile.factKeys.includes(factKey);
}

export function isAchievementEventTypeAllowed(gameId: string, eventType: AchievementEventType): boolean {
  const profile = achievementProfileFor(gameId);
  return profile !== undefined && profile.eventTypes.includes(eventType);
}

export function achievementCanonicalGameId(gameId: string): string {
  if (gameId === 'rpsBattleNext') return 'rpsBattle';
  if (gameId === 'minesweeperNext') return 'minesweeper';
  if (gameId === 'chicken2048Next') return 'chicken2048';
  if (gameId === 'tetrisNext') return 'tetris';
  if (gameId === 'freecellNext') return 'freecell';
  return gameId === 'suikaNext' ? 'suika' : gameId;
}

export function achievementPrimaryFavoriteCount(gameIds: string[]): number {
  if (!Array.isArray(gameIds)) {
    return 0;
  }
  const favorites: string[] = [];
  gameIds.forEach((gameId: string) => {
    if (!isAchievementSourceGameId(gameId)) return;
    const canonicalId = achievementCanonicalGameId(gameId);
    if (ACHIEVEMENT_PRIMARY_GAME_IDS.includes(canonicalId) && !favorites.includes(canonicalId)) {
      favorites.push(canonicalId);
    }
  });
  return favorites.length;
}

export function isAchievementBadgeAssetPathValid(badgeAssetPath: string): boolean {
  if (badgeAssetPath.length === 0) {
    return true;
  }
  if (!badgeAssetPath.startsWith(ACHIEVEMENT_BADGE_ASSET_DIRECTORY)) {
    return false;
  }
  const fileName = badgeAssetPath.substring(ACHIEVEMENT_BADGE_ASSET_DIRECTORY.length);
  return /^[a-z0-9_]+\.(svg|png)$/.test(fileName);
}

function ruleFactKeys(rule: AchievementRule): string[] {
  if (rule.type === 'eventFact') {
    return [rule.condition.key];
  }
  if (rule.type === 'eventAllFacts') {
    const keys: string[] = [];
    rule.conditions.forEach((condition: AchievementFactCondition) => {
      if (!keys.includes(condition.key)) {
        keys.push(condition.key);
      }
    });
    return keys;
  }
  return [];
}

export function achievementRegistryIssues(): string[] {
  const issues: string[] = [];
  const ids: string[] = [];
  ACHIEVEMENT_DEFINITIONS.forEach((definition: AchievementDefinition) => {
    if (definition.id.length === 0 || ids.includes(definition.id)) {
      issues.push(`duplicate-or-empty-id:${definition.id}`);
    }
    ids.push(definition.id);
    if (!Number.isFinite(definition.target) || definition.target <= 0) {
      issues.push(`invalid-target:${definition.id}`);
    }
    if (achievementProfileFor(definition.gameId) === undefined) {
      issues.push(`missing-profile:${definition.id}`);
    }
    if (definition.enabled && definition.rule.type === 'disabled') {
      issues.push(`enabled-disabled-rule:${definition.id}`);
    }
    if (!definition.enabled && definition.rule.type !== 'disabled') {
      issues.push(`disabled-active-rule:${definition.id}`);
    }
    if (!isAchievementBadgeAssetPathValid(definition.badgeAssetPath)) {
      issues.push(`invalid-badge-asset-path:${definition.id}`);
    }
    ruleFactKeys(definition.rule).forEach((factKey: string) => {
      if (!isAchievementFactKeyAllowed(definition.gameId, factKey)) {
        issues.push(`unknown-rule-fact:${definition.id}:${factKey}`);
      }
    });
  });
  return issues;
}
