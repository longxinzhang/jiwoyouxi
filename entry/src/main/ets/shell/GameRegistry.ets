import { GameModule } from './GameModule';

function pocketModule(id: string, title: string, category: string, kind: string, subtitle: string): GameModule {
  return { id: id, title: title, subtitle: subtitle, tags: [category, kind], accent: '#34765D',
    icon: '✧', highScoreLabel: '最佳得分' };
}

export const STUDIO_MODULES: GameModule[] = [
  pocketModule('chickGolf', '鸡仔高尔夫', '3D', '迷你果岭', '拖动瞄准，借木边反弹，挑战九座果岭'),
  pocketModule('cushionKart', '鸡仔飞车', '3D', '坐垫竞速', '驾驶坐垫赛车，漂移过弯、收集闪电并冲线'),
  pocketModule('bubblePath', '鸡仔平衡大冒险', '3D', '平衡闯关', '控制透明球沿空中木道收星，越过机关'),
  pocketModule('lensGarden', '鸡仔的视角魔法', '3D', '空间解谜', '旋转微缩世界，对齐分离的平台找到回家路'),
  pocketModule('nightBistro', '鸡仔深夜食堂', '3D', '烹饪经营', '看订单掌握火候，制作热乎乎的夜宵'),
];

export function isStudioGame(id: string): boolean {
  return STUDIO_MODULES.some((game: GameModule) => game.id === id);
}

export const POCKET_MODULES: GameModule[] = [
  pocketModule('miniSudoku', '四季数独', '数字', '填数', '让行、列和小宫里的数字各不相同'),
  pocketModule('threadArt', '像素织画', '观察', '数织', '按边上的数字织出小图案'),
  pocketModule('tentGrove', '林间露营', '推理', '扎营', '给每棵树留一顶帐篷'),
  pocketModule('floralCode', '花束配方', '推理', '推断', '用花店的反馈推断花材和顺序'),
  pocketModule('canalSpin', '风车水渠', '推理', '接水', '转动水渠，让清水流遍农田'),
  pocketModule('twentyFour', '巧算廿四', '数字', '算术', '用完四张牌，算出二十四'),
  pocketModule('inkTrail', '一笔花径', '巧移', '连线', '从脚印出发，一笔走遍花园'),
  pocketModule('barnPush', '仓库运粮', '巧移', '推箱', '把每一袋粮食推到标记上'),
  pocketModule('iceGlide', '冰湖取星', '巧移', '滑行', '借石头停下，收齐星星再登岸'),
  pocketModule('juiceSort', '果汁分杯', '巧移', '分类', '把混装的果汁倒回同色杯子'),
  pocketModule('ringTower', '三柱移塔', '巧移', '搬运', '把彩环依次移到右边的柱子'),
  pocketModule('tileTrail', '归位拼板', '巧移', '滑块', '借一个空位把数字排回原位'),
  pocketModule('fenceDuel', '圈地小院', '策略', '围地', '在圆点之间修篱笆，围出更多小院'),
  pocketModule('flipPond', '黑白池塘', '棋桌', '翻棋', '夹住对手的棋子，让池塘变色'),
  pocketModule('pegHill', '孔明跳珠', '棋桌', '跳子', '跳过相邻珠子，争取只留一颗'),
  pocketModule('twigTake', '最后一捆', '策略', '取枝', '从一堆里抽树枝，拿到最后一根'),
  pocketModule('seedSow', '播种棋', '棋桌', '播种', '沿小坑依次播种，争夺更多种子'),
  pocketModule('queenRoost', '王后栖木', '推理', '布阵', '让五只王后鸟彼此看不见'),
  pocketModule('bambooLift', '竹楼叠叠', '街机', '叠楼', '抓准时机，把竹屋一层层搭高'),
  pocketModule('meadowRun', '草坡飞跑', '街机', '跳跃', '小鸡跑呀跑，跳过沿途的石头'),
  pocketModule('fruitRain', '落果小篮', '街机', '接物', '拖动篮子接鲜果，闪开落石'),
  pocketModule('sproutSnake', '豆苗小蛇', '街机', '贪吃蛇', '绕开墙壁和尾巴，多吃几粒豆子'),
  pocketModule('archeryBay', '海湾投篮', '街机', '投球', '观察篮筐位置，选准力度抛球'),
  pocketModule('paddlePals', '桌上对拍', '街机', '接球', '移动球拍回击，抢先赢下五球'),
  pocketModule('burrow', '萝卜地鼠', '反应', '反应', '看准地鼠出洞，别点到小兔'),
  pocketModule('echoBeat', '回声小鼓', '观察', '听记', '看闪光听鼓点，按顺序敲回去'),
  pocketModule('quickCount', '舒尔特表', '反应', '找数', '从一数到二十五，看你有多快'),
  pocketModule('inkMatch', '彩墨快判', '反应', '辨色', '认准墨色和标记，别被文字迷惑'),
  pocketModule('sonar', '寻宝罗盘', '观察', '测距', '用距离提示推断宝箱的位置'),
  pocketModule('paintFlood', '彩田漫灌', '消除', '染色', '从左上角开始，把整片田染成一色'),
  pocketModule('riverBoat', '小船过河', '推理', '摆渡', '安全送过狐狸、小鸡和谷子'),
  pocketModule('balanceFruit', '松果天平', '推理', '称重', '三次称量找到更沉的松果'),
  pocketModule('mirrorPath', '镜子花房', '推理', '光路', '转动镜面，把阳光送到花朵'),
  pocketModule('waterJugs', '双壶量水', '数字', '量水', '用两个水壶量出指定水量'),
  pocketModule('patchwork', '花布铺砖', '巧移', '铺砖', '用双格布片盖满图案'),
  pocketModule('magicSquare', '九宫和阵', '数字', '幻方', '让每行、列和两条斜线都等于 15'),
  pocketModule('matchEquation', '火柴算式', '数字', '移火柴', '只动一根火柴让等式成立'),
  pocketModule('mentalDash', '口算小摊', '数字', '口算', '在沙漏流尽前算对十笔小账'),
  pocketModule('changeShop', '找零铺子', '数字', '零钱', '用最少硬币找回正确的零钱'),
  pocketModule('pieSlice', '分饼茶会', '数字', '分数', '把圆饼分到指定的比例'),
  pocketModule('dropFour', '四子落棋', '棋桌', '四连', '棋子自然下落，抢先连成四子'),
  pocketModule('biscuit', '饼干争夺', '策略', '策略', '咬掉饼干，让电脑留下苦角'),
  pocketModule('dicePicnic', '骰子野餐', '棋桌', '掷骰', '保留想要的点数，完成五张订单'),
  pocketModule('frogSwap', '青蛙换岸', '巧移', '换位', '让两队小青蛙交换河岸'),
  pocketModule('hikeBag', '远足背包', '策略', '取舍', '不超重地带走价值最高的物资'),
  pocketModule('orchardLink', '果园连线', '消除', '连连看', '两次转弯以内连起相同水果'),
  pocketModule('teaTray', '茶点收纳', '消除', '三消', '按顺序收茶点，三枚相同就打包'),
  pocketModule('quiltBlocks', '拼块清行', '消除', '拼放', '摆放布块，填满一整行或一整列'),
  pocketModule('keyMaze', '钥匙迷宫', '巧移', '探路', '先拿钥匙，再穿过迷宫回家'),
  pocketModule('catFence', '猫咪围栏', '策略', '围堵', '轮流放下围栏，阻止小猫逃到边缘'),
  pocketModule('paperKite', '纸鸢躲雨', '街机', '躲避', '拖动风筝躲开雨团，撑过十五秒'),
  pocketModule('meteorGuard', '小岛守卫', '街机', '拦截', '点击天空发射水珠，拦截落下的火种'),
  pocketModule('creekFish', '溪边钓鱼', '反应', '收线', '等浮漂下沉再收线，别让鱼线绷断'),
  pocketModule('timeSense', '心中秒表', '反应', '计时', '数字消失后凭感觉按停秒表'),
  pocketModule('sunWheel', '风轮插旗', '反应', '时机', '找准空档，插满旗子不相撞'),
];

const POCKET_IDS: Set<string> = new Set<string>(POCKET_MODULES.map((g: GameModule) => g.id));

export function isPocketGame(id: string): boolean {
  return POCKET_IDS.has(id);
}

export const GAME_MODULES: GameModule[] = [
  {
    id: 'tangram',
    title: '七巧板',
    subtitle: '七巧小院 · 七块拼板，拼出一院小风景',
    icon: '△',
    tags: ['拼图', '图鉴', '休闲'],
    accent: '#779563',
    highScoreLabel: '收集作品'
  },
  {
    id: 'rps',
    title: '石头剪刀布大作战',
    subtitle: '三方自动追捕，机制全开也能离线玩',
    icon: '✊',
    tags: ['观战', '策略', '乱斗'],
    accent: '#2c8f7f',
    highScoreLabel: '最高存活数'
  },
  {
    id: 'freecellNext',
    title: '空当接龙',
    subtitle: '暖木牌室 · 纸牌归位、提示与轻柔音效',
    icon: '♣',
    tags: ['纸牌', '策略', '多屏'],
    accent: '#2C6B52',
    highScoreLabel: '最高分'
  },
  {
    id: 'freecell',
    title: '空当接龙',
    subtitle: '经典纸牌策略，红黑交替递减，四花色归位',
    icon: '♣',
    tags: ['纸牌', '策略', '竖屏'],
    accent: '#b46b2a',
    highScoreLabel: '最高分'
  },
  {
    id: 'minesweeperNext',
    title: '扫雷',
    subtitle: '庭院探雷，三档难度与轻柔音效',
    icon: '✹',
    tags: ['推理', '三档难度', '休闲'],
    accent: '#416B55',
    highScoreLabel: '最高得分'
  },
  {
    id: 'minesweeper',
    title: '扫雷',
    subtitle: '经典雷区推理，首点安全，支持插旗模式',
    icon: '✹',
    tags: ['推理', '棋盘', '休闲'],
    accent: '#4e6edb',
    highScoreLabel: '最高得分'
  },
  {
    id: 'chicken2048Next',
    title: '2048',
    subtitle: '暖光叠数，滑动合并与轻柔和弦',
    icon: '2',
    tags: ['合成', '数字', '休闲'],
    accent: '#34664D',
    highScoreLabel: '最高分'
  },
  {
    id: 'chicken2048',
    title: '2048',
    subtitle: '滑动数字块合成升级，冲到 2048',
    icon: '2',
    tags: ['合成', '棋盘', '轻松'],
    accent: '#f4a62a',
    highScoreLabel: '最高分'
  },
  {
    id: 'tetrisNext',
    title: '俄罗斯方块',
    subtitle: '方块工坊 · 暂存、落点预览与轻柔消行音效',
    icon: '▣',
    tags: ['消行', '暂存', '多屏'],
    accent: '#496e41',
    highScoreLabel: '最高分'
  },
  {
    id: 'tetris',
    title: '俄罗斯方块',
    subtitle: '10×20 网格、7 种方块、消行升级',
    icon: '▣',
    tags: ['下落', '消除', '长局'],
    accent: '#8b5cf6',
    highScoreLabel: '最高分'
  },
  {
    id: 'suikaNext',
    title: '鸡窝水果摊',
    subtitle: '鲜果合成 · 合并同类水果，攒出一颗大西瓜',
    icon: '◉',
    tags: ['合成', '物理', '休闲'],
    accent: '#779553',
    highScoreLabel: '最高瓜分'
  },
  {
    id: 'suika',
    title: '鸡窝水果摊',
    subtitle: '圆滚滚玩具水果落进木箱，相同碰撞合成',
    icon: '◉',
    tags: ['物理', '合成', '软弹'],
    accent: '#16a34a',
    highScoreLabel: '最高瓜分'
  },
  {
    id: 'rpsBattle',
    title: '石头剪刀布大作战',
    subtitle: '三方自动追捕，配置阵营和机制后开始乱斗',
    icon: '✊',
    tags: ['观战', '策略', '乱斗'],
    accent: '#2c8f7f',
    highScoreLabel: '最高存活数'
  },
  {
    id: 'rpsBattleNext',
    title: '石头剪刀布大作战',
    subtitle: '庭院擂台 · 三方转阵、据点指挥与八个挑战',
    icon: '✊',
    tags: ['乱斗', '指挥', '多屏'],
    accent: '#527342',
    highScoreLabel: '挑战星数'
  },
  {
    id: 'bloomLines',
    title: '五子连珠',
    subtitle: '花窗连珠 · 给彩珠找条小路，连成五颗开花',
    icon: '✿',
    tags: ['消除', '寻路', '休闲'],
    accent: '#4D7048',
    highScoreLabel: '最高分'
  },
  {
    id: 'memoryPairs',
    title: '记忆翻牌',
    subtitle: '庭院寻双 · 翻开小欢喜，记住每一次相遇',
    icon: '❀',
    tags: ['记忆', '配对', '休闲'],
    accent: '#28745D',
    highScoreLabel: '完成桌数'
  },
  {
    id: 'starPop',
    title: '消灭星星',
    subtitle: '星星小院 · 把相邻的小欢喜，收在一起',
    icon: '✦',
    tags: ['消除', '闯关', '休闲'],
    accent: '#497143',
    highScoreLabel: '最佳旅程'
  },
  {
    id: 'tenGarden',
    title: '凑十小院',
    subtitle: '凑成十，借一阵风 · 想好下一步再收下',
    icon: '✿',
    tags: ['凑十', '解谜', '休闲'],
    accent: '#28745D',
    highScoreLabel: '完成棋盘'
  },
  {
    id: 'oddYard',
    title: '小院不对劲',
    subtitle: '观察小院的细小变化，解开十八个谜题',
    icon: '◎',
    tags: ['观察', '解谜', '手账'],
    accent: '#28745D',
    highScoreLabel: '已解谜题'
  },
  ...POCKET_MODULES,
  ...STUDIO_MODULES
];

export function moduleById(id: string): GameModule {
  const found = GAME_MODULES.find((item: GameModule) => item.id === id);
  if (found !== undefined) {
    return found;
  }
  const fallback = GAME_MODULES.find((item: GameModule) => item.id === 'rpsBattle');
  return fallback === undefined ? GAME_MODULES[0] : fallback;
}

export function gameLogoPath(gameId: string): string {
  if (isStudioGame(gameId)) return 'gamesNext/yard3d/icons/' + gameId + '.svg';
  if (isPocketGame(gameId)) return 'gamesNext/pocket/logos/' + gameId + '.svg';
  if (gameId === 'oddYard') return 'gamesNext/oddYard/art/detective.svg';
  if (gameId === 'tenGarden') return 'gamesNext/tenGarden/scene/logo.svg';
  if (gameId === 'starPop') return 'gamesNext/starPop/scene/logo.svg';
  if (gameId === 'memoryPairs') return 'gamesNext/memoryGarden/scene/logo.svg';
  if (gameId === 'bloomLines') return 'gamesNext/bloomLines/scene/logo.svg';
  if (gameId === 'tangram') return 'gamesNext/tangramGarden/scene/logo.svg';
  // App shell identities only; game scenes own their artwork under rawfile/games/.
  if (gameId === 'suika' || gameId === 'suikaNext') {
    return 'app/game_logos/game_icon_suika.svg';
  }
  if (gameId === 'minesweeper' || gameId === 'minesweeperNext') {
    return 'gamesNext/minesweeper/scene/logo.svg';
  }
  if (gameId === 'tetris' || gameId === 'tetrisNext') {
    return 'app/game_logos/game_icon_tetris.svg';
  }
  if (gameId === 'chicken2048' || gameId === 'chicken2048Next') {
    return 'app/game_logos/game_icon_chicken2048.svg';
  }
  if (gameId === 'freecell' || gameId === 'freecellNext') {
    return 'gamesNext/warmFreecell/scene/logo.svg';
  }
  return 'app/game_logos/game_icon_rps.svg';
}
