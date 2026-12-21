extends Control

# 簡化 神祕學調查 風格規則（原創實作，非規則書全文）
# 屬性: STR, CON, SIZ, DEX, APP, INT, POW, EDU, LUCK
# 檢定: 1d100 <= 目標值成功；<=1/2困難成功；<=1/5極限成功；1大成功；100大失敗

const ATTR_NAMES := ["STR", "CON", "SIZ", "DEX", "APP", "INT", "POW", "EDU", "LUCK"]
const ATTR_ZH := {
	"STR": "力量", "CON": "體質", "SIZ": "體型", "DEX": "敏捷",
	"APP": "外貌", "INT": "智力", "POW": "意志", "EDU": "教育", "LUCK": "幸運"
}

const OCCUPATIONS := [
	{
		"id": "detective",
		"name": "私家偵探",
		"desc": "擅長觀察、聆聽與交涉，適合追查線索。",
		"skill_points": "EDU*2+INT*2",
		"cr_min": 9, "cr_max": 30,
		"skills": {"偵查": 60, "聆聽": 55, "心理學": 50, "話術": 45, "圖書館使用": 40, "閃避": 35},
		"starting_items": ["magnifying_glass", "notebook_pencil", "camera"],
		"starting_weapons": ["revolver_32"]
	},
	{
		"id": "doctor",
		"name": "醫師",
		"desc": "受過醫學訓練，能治療傷勢並保持冷靜。",
		"skill_points": "EDU*4",
		"cr_min": 30, "cr_max": 80,
		"skills": {"急救": 70, "醫學": 60, "心理學": 50, "科學(生物學)": 45, "偵查": 35, "話術": 30},
		"starting_items": ["first_aid_kit", "antiseptic", "morphine", "smelling_salts"]
	},
	{
		"id": "journalist",
		"name": "記者",
		"desc": "善於訪談與蒐集資訊，在混亂中找到真相。",
		"skill_points": "EDU*2+APP*2",
		"cr_min": 9, "cr_max": 30,
		"skills": {"話術": 60, "心理學": 55, "偵查": 50, "圖書館使用": 50, "聆聽": 45, "閃避": 30},
		"starting_items": ["camera", "notebook_pencil", "lighter_matches"]
	},
	{
		"id": "professor",
		"name": "教授",
		"desc": "知識淵博，擅長研究古籍與神祕學見聞線索。",
		"skill_points": "EDU*4",
		"cr_min": 20, "cr_max": 70,
		"skills": {"圖書館使用": 70, "神祕學見聞": 55, "歷史": 55, "語言(拉丁文)": 45, "偵查": 35, "心理學": 30},
		"starting_items": ["notebook_pencil", "magnifying_glass", "pharmacology_manual"]
	},
	{
		"id": "soldier",
		"name": "退伍軍人",
		"desc": "體能強健，面對危險時較能保護自己。",
		"skill_points": "EDU*2+STR*2",
		"cr_min": 9, "cr_max": 30,
		"skills": {"格鬥(鬥毆)": 60, "射擊(手槍)": 55, "閃避": 50, "急救": 40, "偵查": 35, "聆聽": 30},
		"starting_items": ["first_aid_kit", "rope_grappling_hook"],
		"starting_weapons": ["auto_pistol_45"],
		"starting_armor": "heavy_leather_jacket"
	},
	{
		"id": "burglar",
		"name": "竊賊 / 飛賊",
		"desc": "專精夜間潛入、翻牆撬鎖與取得財物或機密，擅長避開警戒與陷阱。",
		"skill_points": "EDU*2+DEX*2",
		"cr_min": 5, "cr_max": 40,
		"skills": {"估價": 40, "攀爬": 60, "機械維修": 40, "聆聽": 50, "鎖匠": 60, "妙手": 50, "潛行": 60, "偵查": 50},
		"starting_items": ["lockpick_set", "crowbar", "rope_grappling_hook", "glass_cutter_suction"],
		"starting_weapons": ["small_knife"]
	}
]

const BASE_SKILLS := {
	# 調查與感知
	"偵查": 25, "圖書館使用": 20, "聆聽": 20, "追蹤": 10, "心理學": 10,
	# 社交與交涉
	"魅惑": 15, "話術": 5, "恐嚇": 15,
	# 戰鬥與防禦
	"閃避": 0, "格鬥(鬥毆)": 25, "格鬥(劍術)": 20, "格鬥(斧頭)": 15, "格鬥(鞭子)": 5, "格鬥(鏈鋸)": 10,
	"射擊(手槍)": 20, "射擊(步槍)": 25, "射擊(霰彈槍)": 25, "射擊(衝鋒槍)": 15, "射擊(弓箭)": 15, "投擲": 20,
	# 運動與潛行
	"攀爬": 20, "跳躍": 20, "潛行": 20, "游泳": 20, "騎術": 5,
	# 學術與知識
	"神祕學見聞": 0, "歷史": 5, "考古學": 1, "人類學": 1, "法律": 5,
	"會計": 5, "估價": 5, "自然學": 10,
	"科學(生物學)": 1, "科學(化學)": 1, "科學(物理學)": 1, "科學(天文學)": 1, "科學(地質學)": 1, "科學(藥學)": 1,
	"母語": 0, "語言(拉丁文)": 1, "外語(其他)": 1,
	# 醫療與技術
	"急救": 30, "醫學": 1, "精神分析": 1, "鎖匠": 1, "機械維修": 10, "電氣維修": 10,
	"汽車駕駛": 20, "操作重型機械": 1, "駕駛(飛行器)": 1, "駕駛(船隻)": 1, "導航": 10,
	"喬裝": 5, "妙手": 10, "技藝(手藝)": 5, "生存(荒野)": 10,
	# 現代
	"電腦使用": 5, "電子學": 1,
	# 專案既有
	"意志對抗": 0
}

# 原創怪物資料庫（簡化 神祕學調查 風格數值，非官方/非 wiki 內容複製）
const MONSTER_DATABASE := [
	{
		"id": "grave_ghoul",
		"name": "屍鬼",
		"type": "不死生物",
		"desc": "一種潛伏於墓穴與廢棄地底的蒼白人形生物。它們嗅覺敏銳，喜歡在黑暗中伏擊落單者，以利爪與撕咬攻擊獵物。被它們近距離直視時，理智會受到衝擊。",
		"stats": {"STR": 65, "CON": 60, "SIZ": 50, "DEX": 55, "POW": 45, "HP": 11},
		"armor": 0,
		"attacks": [
			{"name": "利爪", "skill": 45, "damage": "1d6+1", "desc": "以骯髒利爪猛抓"},
			{"name": "撕咬", "skill": 35, "damage": "1d4+1", "desc": "張口撕咬"}
		],
		"san_loss": "0/1d6",
		"skills": {"潛行": 60, "聆聽": 50, "偵查": 45},
		"behavior": "通常避開強光與群體，偏好伏擊；受傷後可能撤退。",
		"portrait": "res://assets/monsters/grave_ghoul.jpg"
	},
	{
		"id": "sea_kin",
		"name": "海之眷族",
		"type": "神話生物",
		"desc": "棲息於潮濕岩岸與近海暗礁的人形海裔，皮膚泛著灰藍濕光，指間有蹼，頸側有細密鰓褶。牠們在潮聲中低鳴交流，對陸上入侵者抱持強烈敵意，會以礁石漁叉與利爪守護巢穴。",
		"stats": {"STR": 60, "CON": 60, "SIZ": 65, "DEX": 55, "POW": 50, "HP": 12},
		"armor": 1,
		"attacks": [
			{"name": "蹼爪撕擊", "skill": 40, "damage": "1d6+db", "desc": "以濕滑蹼爪猛力撕裂"},
			{"name": "礁石魚叉", "skill": 35, "damage": "1d8+db", "desc": "以粗糙魚叉突刺", "damage_type": "physical"}
		],
		"san_loss": "0/1d6",
		"skills": {"游泳": 80, "潛行": 45, "聆聽": 50, "偵查": 40},
		"behavior": "常在水邊或潮濕洞穴伏擊，受傷時可能退入水中；對火光與響亮聲音較為警覺。",
		"portrait": "res://assets/monsters/sea_kin.jpg"
	},
	{
		"id": "cultist_zealot",
		"name": "靜謐之家狂熱信徒",
		"portrait": "res://assets/monsters/cultist_zealot.jpg",
		"type": "人類狂信者",
		"desc": "披著黃色長袍與深色風衣的靜謐之家教團成員，眼神狂熱而空洞，對痛覺反應遲鈍。長期微量服用蒼白之露使他們的動作協調卻詭異，會為了守護教團秘密而不惜攻擊入侵者。",
		"stats": {"STR": 55, "CON": 55, "SIZ": 60, "DEX": 50, "POW": 45, "HP": 11},
		"armor": 0,
		"attacks": [
			{"name": "鈍器猛擊", "skill": 45, "damage": "1d6+db", "desc": "以棍棒或硬物猛擊"},
			{"name": "瘋狂抓扯", "skill": 35, "damage": "1d4+db", "desc": "失去痛覺般地抓扯撕打"}
		],
		"san_loss": "0/1d3",
		"skills": {"潛行": 35, "聆聽": 40, "偵查": 35},
		"behavior": "狂熱服從教團命令，受傷也不易退縮；有時會在戰鬥中呼喚同夥。"
	},
	{
		"id": "cultist_pursuer",
		"name": "靜謐之家追捕者",
		"portrait": "res://assets/monsters/cultist_pursuer.jpg",
		"type": "人類狂信者",
		"desc": "受靜謐之家教團派遣的追捕者，身穿便於行動的黃色長袍與深色外套，眼神冷酷而警覺。腰間掛著一柄短劍，擅長在巷道中迅速逼近目標，將脫逃者逼回教團的控制之下。",
		"stats": {"STR": 60, "CON": 55, "SIZ": 55, "DEX": 60, "POW": 45, "HP": 11},
		"armor": 0,
		"attacks": [
			{"name": "短劍斬擊", "skill": 50, "damage": "1d6+db", "desc": "以短劍迅速斬擊"},
			{"name": "短劍突刺", "skill": 40, "damage": "1d4+2+db", "desc": "貼近後以短劍突刺要害"}
		],
		"san_loss": "0/1d3",
		"skills": {"潛行": 45, "聆聽": 45, "偵查": 50, "追蹤": 55},
		"behavior": "奉命追捕叛逃者與入侵者，行動迅速且冷靜；受傷後仍會優先完成抓捕任務。"
	},
	{
		"id": "prophet_marcus",
		"name": "先知馬庫斯·維爾",
		"type": "人類教團首領",
		"desc": "靜謐之家教團的領袖，前大學哲學教授。他穿著整潔的黃色長袍，眼神平靜卻帶著狂熱的確信。馬庫斯能以言語動搖他人意志，必要時也會以儀式短劍親自除掉阻礙「真理」的人。",
		"stats": {"STR": 60, "CON": 65, "SIZ": 55, "DEX": 55, "POW": 75, "HP": 12},
		"armor": 0,
		"attacks": [
			{"name": "儀式短劍", "skill": 55, "damage": "1d6+db", "desc": "以儀式短劍冷靜刺擊"},
			{"name": "狂熱衝擊", "skill": 45, "damage": "1d4+db", "desc": "以狂熱力量猛擊"}
		],
		"san_loss": "0/1d4",
		"skills": {"話術": 70, "說服": 65, "神祕學見聞": 60, "心理學": 55},
		"behavior": "會先以言語與儀式壓迫對手，戰鬥中冷靜而危險；被擊敗或壓制後，滿月儀式將失去核心主持者。"
	},
	{
		"id": "nightowl_patrol_officer",
		"name": "夜梟鎮巡警",
		"type": "人類敵人",
		"desc": "夜梟鎮警局的巡警，制服外罩著防風外套，腰間掛著警棍與手電筒。有人只是照命令辦事，有人則顯然對『靜謐之家』相關的事守口如瓶。",
		"stats": {"STR": 60, "CON": 60, "SIZ": 65, "DEX": 55, "INT": 50, "POW": 50, "HP": 12},
		"armor": 0,
		"attacks": [
			{"name": "警棍揮擊", "skill": 45, "damage": "1d6+db", "desc": "以制式警棍橫掃或下擊"},
			{"name": "徒手壓制", "skill": 40, "damage": "1d3+db", "desc": "試圖擒抱控制目標"}
		],
		"san_loss": "0/0",
		"skills": {"格鬥（鬥毆）": 45, "閃避": 30, "偵查": 45, "聆聽": 40, "心理學": 35, "手槍": 35},
		"behavior": "會先喝令停下並盤問；若受命掩護靜謐之家，可能直接動手或呼叫支援。"
	}
]

# 重要 NPC 資料庫（供資料庫畫面與擴充使用）
const NPC_DATABASE := [
	{
		"id": "evelyn_carter",
		"name": "艾琳·卡特",
		"role": "急診醫師 / 委託人 / 可同行醫療支援",
		"scenario": "暗巷低語：靜謐之藥",
		"portrait": "res://assets/portraits/evelyn_carter.jpg",
		"desc": "夜梟鎮立綜合醫院急診醫師，委託調查員追查「蒼白之露」與靜謐之家教團。疲憊但堅定，能提供醫療支援與患者線索。完成中和劑製作且為伊娜注射中和劑後，可加入隊伍同行（醫學/急救 95）。"
	},
	{
		"id": "ina_lane",
		"name": "伊娜·萊恩",
		"role": "失蹤者 / 潛在同行者",
		"scenario": "暗巷低語：靜謐之藥",
		"portrait": "res://assets/portraits/ina_lane.jpg",
		"desc": "曾接觸蒼白之露並被靜謐之家追捕的年輕女子。獲救後可同行、安置或接受中和劑；能提供教團暗號與據點情報。"
	},
	{
		"id": "doremy_sweet",
		"name": "哆來咪·蘇伊特",
		"role": "夢境引導者 / 委託者",
		"scenario": "古社幽夢",
		"portrait": "res://assets/portraits/doremy_sweet.jpg",
		"desc": "古社幽夢中的夢境嚮導。委託調查員收集神社信物以恢復結界，可交付信物、詢問進度、閒聊並有限次恢復 SAN。"
	},
	{
		"id": "tiny_black_market",
		"name": "泰妮（Tiny）",
		"role": "黑市商人 / 掮客（走私・銷贓）",
		"scenario": "暗巷低語：靜謐之藥",
		"portrait": "res://assets/portraits/tiny_black_market.jpg",
		"desc": "夜梟鎮黑市暗巷的女性商人，表面精明圓滑，實際擅長走私、銷贓與情報交換。曾混入靜謐之家接近蒼白之露交易鏈。能力（參考黑市商人/走私客模板）：STR 45 CON 50 SIZ 45 DEX 70 APP 65 INT 70 POW 55 EDU 60 LUCK 55；HP 9 SAN 55 DB 0 體格 0 MOV 9。信用評級 35（20~60）。本職技能：會計 55、估價 65、藝術/工藝（偽造） 50、歷史 40、圖書館使用 45、偵查 60、聆聽 55、心理學 50、妙手 45、潛行 50、話術 65（社交）；另可依劇情補駕駛/領航與一項任意專長。"
	}
]

# 武器資料庫（依使用者提供資料建立）
const WEAPON_DATABASE := [
	# 1. 近戰武器（多使用「格鬥：鬥毆」技能）
	{
		"id": "unarmed",
		"name": "徒手（拳腳）",
		"category": "melee",
		"skill": "格鬥(鬥毆)",
		"damage": "1D3+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"notes": ""
	},
	{
		"id": "small_knife",
		"name": "小型刀械（摺疊刀）",
		"category": "melee",
		"skill": "格鬥(鬥毆)",
		"damage": "1D4+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": true,
		"ammo": "",
		"malfunction": "",
		"notes": ""
	},
	{
		"id": "scalpel",
		"name": "手術刀",
		"category": "melee",
		"skill": "格鬥（鬥毆）",
		"damage": "1D4+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": true,
		"ammo": "",
		"malfunction": "",
		"notes": "等同小型刀具；極限成功可貫穿。刀身短且無護手，通常不可招架（只能閃避或反擊）。"
	},
	{
		"id": "large_knife",
		"name": "大型刀械（開山刀）",
		"category": "melee",
		"skill": "格鬥(鬥毆)",
		"damage": "1D8+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": true,
		"ammo": "",
		"malfunction": "",
		"notes": ""
	},
	{
		"id": "large_club",
		"name": "大型棍棒（球棒、鐵撬）",
		"category": "melee",
		"skill": "格鬥(鬥毆)",
		"damage": "1D8+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"notes": ""
	},
	{
		"id": "police_baton",
		"name": "警棍（小型棍狀物）",
		"category": "melee",
		"skill": "格鬥（鬥毆）",
		"damage": "1D6+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"notes": "鈍器；極限成功不貫穿（僅最大傷害+最大DB）。1920s $3 / 現代 $35。"
	},
	{
		"id": "stun_gun",
		"name": "防身電擊器（接觸式電擊器）",
		"category": "melee",
		"skill": "格鬥（鬥毆）",
		"damage": "1D3",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "視電力而定",
		"malfunction": "97",
		"notes": "不加DB；命中造成擊暈：目標1D6輪內無法行動（KP可允許每輪CON檢定掙脫）。僅對Build 2以下血肉生物有效；厚衣/護甲可能無效；不可招架。"
	},
	{
		"id": "chainsaw",
		"name": "電鋸（需「格鬥：鏈鋸」）",
		"category": "melee",
		"skill": "格鬥(鏈鋸)",
		"damage": "2D8",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": true,
		"ammo": "",
		"malfunction": "",
		"notes": "需「格鬥：鏈鋸」技能"
	},
	# 2. 槍械與遠程武器（使用對應「射擊」子技能）
	{
		"id": "revolver_38_9mm",
		"name": ".38 / 9mm 左輪手槍",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D10",
		"base_range": "15 碼",
		"attacks_per_round": "1 (3)",
		"penetration": false,
		"ammo": "6",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "auto_pistol_45",
		"name": ".45 自動手槍（如 M1911）",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D10+2",
		"base_range": "15 碼",
		"attacks_per_round": "1 (3)",
		"penetration": false,
		"ammo": "7",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "rifle_30_06",
		"name": ".30-06 栓動步槍",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "2D6+4",
		"base_range": "110 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "5",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "shotgun_12_pump",
		"name": "12 號口徑泵動霰彈槍",
		"category": "firearm",
		"skill": "射擊(霰彈槍)",
		"damage": "4D6 / 2D6 / 1D6",
		"base_range": "10 / 20 / 50 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "5",
		"malfunction": "100",
		"notes": "霰彈槍傷害隨距離遞減（10碼內 4D6、20碼內 2D6、50碼內 1D6），且因彈丸擴散無法造成貫穿。"
	},
	{
		"id": "tommy_gun",
		"name": "湯姆遜衝鋒槍（芝加哥打字機）",
		"category": "firearm",
		"skill": "射擊(衝鋒槍)",
		"damage": "1D10+2",
		"base_range": "20 碼",
		"attacks_per_round": "1 或全自動",
		"penetration": false,
		"ammo": "20 / 30 / 50",
		"malfunction": "96",
		"notes": ""
	},
	# 3. 爆裂物與特殊武器
	{
		"id": "molotov",
		"name": "燃燒瓶",
		"category": "explosive",
		"skill": "投擲",
		"damage": "2D6+燃燒",
		"base_range": "STR 碼",
		"attacks_per_round": "1/2",
		"penetration": false,
		"ammo": "一次性",
		"malfunction": "95",
		"notes": "殺傷半徑/效果依 GM 或簡化規則處理"
	},
	{
		"id": "hand_grenade",
		"name": "手榴彈",
		"category": "explosive",
		"skill": "投擲",
		"damage": "4D10 / 3 碼",
		"base_range": "STR 步",
		"attacks_per_round": "1/2",
		"penetration": false,
		"ammo": "一次性",
		"malfunction": "99",
		"notes": "殺傷半徑 3 碼"
	},
	{
		"id": "dynamite",
		"name": "土製炸藥（Dynamite）",
		"category": "explosive",
		"skill": "投擲",
		"damage": "4D10 / 3 碼",
		"base_range": "STR 步",
		"attacks_per_round": "1/2",
		"penetration": false,
		"ammo": "一次性",
		"malfunction": "99",
		"notes": "殺傷半徑 3 碼"
	}
,
	# --- 手槍類 ---
	{
		"id": "pistol_22_short",
		"name": ".22 短自動手槍 / 德林傑手槍",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D6",
		"base_range": "10 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "6",
		"malfunction": "100",
		"notes": "基本射程 3～10 碼"
	},
	{
		"id": "revolver_32",
		"name": ".32 左輪 / 自動手槍",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D8",
		"base_range": "15 碼",
		"attacks_per_round": "1 (3)",
		"penetration": false,
		"ammo": "6-8",
		"malfunction": "100",
		"notes": "故障值 100 / 99"
	},
	{
		"id": "revolver_357_magnum",
		"name": ".357 麥格農左輪手槍",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D8+1D4",
		"base_range": "15 碼",
		"attacks_per_round": "1 (3)",
		"penetration": false,
		"ammo": "6",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "revolver_44_magnum",
		"name": ".44 麥格農左輪手槍",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D10+1D4+2",
		"base_range": "15 碼",
		"attacks_per_round": "1 (3)",
		"penetration": false,
		"ammo": "6",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "desert_eagle_50ae",
		"name": "沙漠之鷹（.50 AE）",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "2D6+3",
		"base_range": "15 碼",
		"attacks_per_round": "1 (3)",
		"penetration": false,
		"ammo": "7",
		"malfunction": "94",
		"notes": ""
	},
	# --- 步槍類 ---
	{
		"id": "rifle_22_bolt",
		"name": ".22 栓動步槍",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "1D6+1",
		"base_range": "30 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "6",
		"malfunction": "99",
		"notes": ""
	},
	{
		"id": "winchester_m1894",
		"name": "溫徹斯特 M1894（.30 槓桿步槍）",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "2D6",
		"base_range": "50 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "6",
		"malfunction": "98",
		"notes": ""
	},
	{
		"id": "lee_enfield_303",
		"name": "Lee-Enfield .303 步槍",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "2D6+4",
		"base_range": "110 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "10",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "elephant_gun_585",
		"name": "獵象槍（雙管 .585）",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "3D6+4",
		"base_range": "100 碼",
		"attacks_per_round": "1 或 2",
		"penetration": false,
		"ammo": "2",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "m16a2",
		"name": "M16A2 / 突擊步槍（5.56mm）",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "2D6",
		"base_range": "110 碼",
		"attacks_per_round": "1(3) 或連發",
		"penetration": false,
		"ammo": "30",
		"malfunction": "97",
		"notes": ""
	},
	{
		"id": "ak47",
		"name": "AK-47 / AKM（7.62mm）",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "2D6+1",
		"base_range": "100 碼",
		"attacks_per_round": "1(2) 或連發",
		"penetration": false,
		"ammo": "30",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "barrett_m82",
		"name": "巴雷特 M82 反器材步槍（.50）",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "2D10+1D8+6",
		"base_range": "250 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "11",
		"malfunction": "96",
		"notes": ""
	},
	# --- 霰彈槍類 ---
	{
		"id": "shotgun_sawed_off_12",
		"name": "削短型雙管霰彈槍（12 口徑）",
		"category": "firearm",
		"skill": "射擊(霰彈槍)",
		"damage": "4D6 / 2D6 / 1D6",
		"base_range": "5 / 10 / 20 碼",
		"attacks_per_round": "1 或 2",
		"penetration": false,
		"ammo": "2",
		"malfunction": "100",
		"notes": "傷害隨距離遞減"
	},
	{
		"id": "shotgun_20",
		"name": "20 口徑霰彈槍",
		"category": "firearm",
		"skill": "射擊(霰彈槍)",
		"damage": "2D6 / 1D6 / 1D3",
		"base_range": "10 / 20 / 50 碼",
		"attacks_per_round": "1 或 2",
		"penetration": false,
		"ammo": "2",
		"malfunction": "100",
		"notes": "傷害隨距離遞減"
	},
	{
		"id": "shotgun_16",
		"name": "16 口徑霰彈槍",
		"category": "firearm",
		"skill": "射擊(霰彈槍)",
		"damage": "2D6+2 / 1D6+1 / 1D4",
		"base_range": "10 / 20 / 50 碼",
		"attacks_per_round": "1 或 2",
		"penetration": false,
		"ammo": "2",
		"malfunction": "100",
		"notes": "傷害隨距離遞減"
	},
	{
		"id": "shotgun_10",
		"name": "10 口徑霰彈槍",
		"category": "firearm",
		"skill": "射擊(霰彈槍)",
		"damage": "4D6+2 / 2D6+1 / 1D4",
		"base_range": "10 / 20 / 50 碼",
		"attacks_per_round": "1 或 2",
		"penetration": false,
		"ammo": "2",
		"malfunction": "100",
		"notes": "傷害隨距離遞減"
	},
	{
		"id": "benelli_m3",
		"name": "貝奈利 M3 戰鬥霰彈槍",
		"category": "firearm",
		"skill": "射擊(霰彈槍)",
		"damage": "4D6 / 2D6 / 1D6",
		"base_range": "10 / 20 / 50 碼",
		"attacks_per_round": "1(2)",
		"penetration": false,
		"ammo": "7",
		"malfunction": "100",
		"notes": "傷害隨距離遞減"
	},
	# --- 衝鋒槍與機槍類 ---
	{
		"id": "mp5",
		"name": "MP5 衝鋒槍（9mm）",
		"category": "firearm",
		"skill": "射擊(衝鋒槍)",
		"damage": "1D10",
		"base_range": "20 碼",
		"attacks_per_round": "1(2) 或連發",
		"penetration": false,
		"ammo": "15 / 30",
		"malfunction": "97",
		"notes": ""
	},
	{
		"id": "uzi",
		"name": "烏茲衝鋒槍（9mm）",
		"category": "firearm",
		"skill": "射擊(衝鋒槍)",
		"damage": "1D10",
		"base_range": "20 碼",
		"attacks_per_round": "1(2) 或連發",
		"penetration": false,
		"ammo": "32",
		"malfunction": "98",
		"notes": ""
	},
	{
		"id": "bar",
		"name": "白朗寧自動步槍 BAR（.30-06）",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "2D6+4",
		"base_range": "90 碼",
		"attacks_per_round": "1(2) 或連發",
		"penetration": false,
		"ammo": "20",
		"malfunction": "100",
		"notes": ""
	},
	{
		"id": "browning_m1917a1",
		"name": "白朗寧 M1917A1 重機槍",
		"category": "firearm",
		"skill": "射擊(機槍)",
		"damage": "2D6+4",
		"base_range": "150 碼",
		"attacks_per_round": "連發",
		"penetration": false,
		"ammo": "250 彈鏈",
		"malfunction": "96",
		"notes": "重機槍"
	},
	{
		"id": "gatling_1882",
		"name": "蓋特林機槍（1882 型）",
		"category": "firearm",
		"skill": "射擊(機槍)",
		"damage": "2D6+4",
		"base_range": "100 碼",
		"attacks_per_round": "連發",
		"penetration": false,
		"ammo": "200 彈鼓",
		"malfunction": "96",
		"notes": ""
	},
	# --- 冷兵器、投擲與特殊武器 ---
	{
		"id": "bow",
		"name": "弓箭",
		"category": "ranged",
		"skill": "射擊(弓)",
		"damage": "1D6+半DB",
		"base_range": "30 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "箭矢",
		"malfunction": "97",
		"notes": "需雙手使用，可加一半傷害加值（DB）"
	},
	{
		"id": "crossbow",
		"name": "十字弓（弩）",
		"category": "ranged",
		"skill": "射擊(弓)",
		"damage": "1D8+2",
		"base_range": "50 碼",
		"attacks_per_round": "1/2",
		"penetration": false,
		"ammo": "弩箭",
		"malfunction": "96",
		"notes": "每兩輪1發，上弦耗時，不吃力量傷害加值"
	},
	{
		"id": "throwing_knife",
		"name": "投擲短刀 / 飛鏢",
		"category": "throwing",
		"skill": "投擲",
		"damage": "1D4+半DB",
		"base_range": "STR/5 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "單次",
		"malfunction": "",
		"notes": "射程取決於使用者力量（STR）"
	},
	{
		"id": "throwing_spear",
		"name": "投擲長矛",
		"category": "throwing",
		"skill": "投擲",
		"damage": "1D8+半DB",
		"base_range": "STR/5 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "單次",
		"malfunction": "",
		"notes": "射程取決於使用者力量（STR）"
	},
	{
		"id": "flamethrower",
		"name": "火焰噴射器",
		"category": "special",
		"skill": "射擊(火焰噴射器)",
		"damage": "2D6+燃燒",
		"base_range": "25 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "油箱",
		"malfunction": "93",
		"notes": "目標需過幸運或著火，油箱中彈會爆炸"
	},
	{
		"id": "law_rpg7",
		"name": "火箭筒（LAW / RPG-7）",
		"category": "special",
		"skill": "射擊(重武器)",
		"damage": "8D10 / 2 碼",
		"base_range": "150 碼",
		"attacks_per_round": "1/3",
		"penetration": false,
		"ammo": "1",
		"malfunction": "98",
		"notes": "屬於重武器技能，爆炸範圍內傷害隨距離遞減"
	}
,
	# --- 補齊武器（由武器資料.txt 匯入） ---
	{
		"id": "brass_knuckles",
		"name": "黃銅指虎（Brass Knuckles）",
		"category": "melee",
		"skill": "格鬥(鬥毆)",
		"damage": "1D3+1+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"price": "$1",
		"notes": "CoC 7e 核心武器：鈍器，不貫穿。"
	},
	{
		"id": "bullwhip",
		"name": "長鞭（Bullwhip）",
		"category": "melee",
		"skill": "格鬥(鞭子)",
		"damage": "1D3+半DB",
		"base_range": "3 碼（10 英尺）",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"price": "$5",
		"notes": "CoC 7e 核心武器：可及 10 英尺（約 3 碼／2 格），傷害加一半DB；可用於纏繞或繳械（KP 裁定）。"
	},
	{
		"id": "burning_torch",
		"name": "燃燒火把（Burning Torch）",
		"category": "melee",
		"skill": "格鬥(鬥毆)",
		"damage": "1D6+燃燒",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"burn": true,
		"price": "$0.05",
		"notes": "CoC 7e 核心武器：命中後目標需過 LUCK 檢定避免著火，後續每回合受燃燒傷害並倍增直到熄滅。"
	},
	{
		"id": "blackjack",
		"name": "短棍／皮棍（Blackjack / Cosh）",
		"category": "melee",
		"skill": "格鬥(鬥毆)",
		"damage": "1D8+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"price": "$2",
		"notes": "CoC 7e 核心武器：鈍器，不貫穿；常見於偷襲或制伏。"
	},
	{
		"id": "hatchet_sickle",
		"name": "手斧／鐮刀（Hatchet / Sickle）",
		"category": "melee",
		"skill": "格鬥(斧頭)",
		"damage": "1D6+1+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": true,
		"impaling": true,
		"ammo": "",
		"malfunction": "",
		"price": "$3",
		"notes": "CoC 7e 核心武器：可貫穿，極限成功追加一組傷害骰。"
	},
	{
		"id": "knife_medium",
		"name": "中型刀械（雕刻刀等）",
		"category": "melee",
		"skill": "格鬥(鬥毆)",
		"damage": "1D4+2+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": true,
		"impaling": true,
		"ammo": "",
		"malfunction": "",
		"price": "$2",
		"notes": "CoC 7e 核心武器：可貫穿；介於小型刀與大型刀之間。"
	},
	{
		"id": "garrote",
		"name": "絞索（Garrote）",
		"category": "melee",
		"skill": "格鬥(絞索)",
		"damage": "1D6+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"price": "$0.50",
		"notes": "CoC 7e 核心武器：命中後目標須以格鬥戰技檢定掙脫，否則每回合持續受 1D6 傷害；僅對人類或類似生物有效。"
	},
	{
		"id": "nunchaku",
		"name": "雙節棍（Nunchaku）",
		"category": "melee",
		"skill": "格鬥(連枷)",
		"damage": "1D8+DB",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "",
		"malfunction": "",
		"price": "$1",
		"notes": "CoC 7e 核心武器：鈍器，不貫穿。"
	},
	{
		"id": "spear",
		"name": "長矛／騎兵矛（Spear）",
		"category": "melee",
		"skill": "格鬥(矛)",
		"damage": "1D8+1",
		"base_range": "接觸",
		"attacks_per_round": "1",
		"penetration": true,
		"impaling": true,
		"ammo": "",
		"malfunction": "",
		"price": "$25",
		"notes": "CoC 7e 核心武器：不加DB，可貫穿；騎兵長矛可用於衝鋒（KP 裁定）。"
	},
	{
		"id": "thrown_rock",
		"name": "投擲石塊",
		"category": "throwing",
		"skill": "投擲",
		"damage": "1D4+半DB",
		"base_range": "STR/5 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "投擲後可拾回",
		"malfunction": "",
		"notes": "CoC 7e：隨手撿起的石塊，投擲技能，傷害 1D4+半DB，射程 STR/5 碼；鈍器不貫穿，極限成功造成最大傷害。"
	},
	{
		"id": "shuriken",
		"name": "手裏劍",
		"category": "throwing",
		"skill": "投擲",
		"damage": "1D3+半DB",
		"base_range": "STR/5 碼",
		"attacks_per_round": "2",
		"penetration": false,
		"impaling": true,
		"ammo": "一次性",
		"malfunction": "100",
		"notes": "CoC 7e：投擲技能，傷害 1D3+半DB，射程 STR/5 碼，每回合最多 2 枚；One Use，擲出後消耗。"
	},
	{
		"id": "derringer_25",
		"name": ".25 掌心雷（Derringer，1 管）",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D6",
		"base_range": "3 碼",
		"attacks_per_round": "1",
		"penetration": false,
		"ammo": "1",
		"malfunction": "100",
		"price": "$12",
		"notes": "CoC 7e 核心武器：袖珍隱藏用單發手槍，射程僅 3 碼；裝填慢。"
	},
	{
		"id": "luger_p08",
		"name": "P08 魯格手槍（9mm）",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D10",
		"base_range": "15 碼",
		"attacks_per_round": "1 (3)",
		"penetration": false,
		"ammo": "8",
		"malfunction": "99",
		"price": "$75",
		"notes": "CoC 7e 核心武器：德國軍用手槍，彈匣 8 發，故障值 99。"
	},
	{
		"id": "revolver_45",
		"name": ".45 左輪手槍",
		"category": "firearm",
		"skill": "射擊(手槍)",
		"damage": "1D10+2",
		"base_range": "15 碼",
		"attacks_per_round": "1 (3)",
		"penetration": false,
		"ammo": "6",
		"malfunction": "100",
		"price": "$30",
		"notes": "CoC 7e 核心武器：六發轉輪，威力大、可靠度高。"
	},
	{
		"id": "martini_henry_45",
		"name": ".45 馬提尼-亨利步槍",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "1D8+1D6+3",
		"base_range": "80 碼",
		"attacks_per_round": "1/3",
		"penetration": false,
		"ammo": "1",
		"malfunction": "100",
		"price": "$20",
		"notes": "CoC 7e 核心武器：單發裝填，每 3 回合可精準射擊 1 次。"
	},
	{
		"id": "moran_air_rifle",
		"name": "莫蘭上校氣步槍（Col. Moran's Air Rifle）",
		"category": "firearm",
		"skill": "射擊(步槍)",
		"damage": "2D6+1",
		"base_range": "20 碼",
		"attacks_per_round": "1/3",
		"penetration": false,
		"ammo": "1",
		"malfunction": "88",
		"price": "$200",
		"notes": "CoC 7e 核心武器：壓縮空氣推進，射擊近乎無聲；每 3 回合 1 發，故障值 88。"
	},
	{
		"id": "shotgun_12_2b",
		"name": "12 號口徑雙管霰彈槍（2 管）",
		"category": "firearm",
		"skill": "射擊(霰彈槍)",
		"damage": "4D6 / 2D6 / 1D6",
		"base_range": "10 / 20 / 50 碼",
		"attacks_per_round": "1 或 2",
		"penetration": false,
		"ammo": "2",
		"malfunction": "100",
		"price": "$40",
		"notes": "CoC 7e 核心武器：雙管可同回合各射 1 發；對同一目標第二發不承受懲罰骰，對不同目標則承受 1 顆懲罰骰。"
	},
	{
		"id": "bergmann_mp18",
		"name": "伯格曼 MP18 / MP28 衝鋒槍",
		"category": "firearm",
		"skill": "射擊(衝鋒槍)",
		"damage": "1D10",
		"base_range": "20 碼",
		"attacks_per_round": "1 (2) 或全自動",
		"penetration": false,
		"ammo": "20 / 30 / 32",
		"malfunction": "96",
		"price": "$1,000",
		"notes": "CoC 7e 核心武器：一戰德軍衝鋒槍，彈匣 20/30/32 發。"
	},
	{
		"id": "bren_gun",
		"name": "布倫輕機槍（Bren Gun）",
		"category": "firearm",
		"skill": "射擊(機槍)",
		"damage": "2D6+4",
		"base_range": "110 碼",
		"attacks_per_round": "1 或全自動",
		"penetration": false,
		"ammo": "30 / 100",
		"malfunction": "96",
		"price": "$3,000",
		"notes": "CoC 7e 核心武器：彈匣 30 發或彈鼓 100 發，可單發或全自動。"
	},
	{
		"id": "lewis_gun",
		"name": "路易士機槍（Mark I Lewis Gun）",
		"category": "firearm",
		"skill": "射擊(機槍)",
		"damage": "2D6+4",
		"base_range": "110 碼",
		"attacks_per_round": "全自動",
		"penetration": false,
		"ammo": "47 / 97 彈盤",
		"malfunction": "96",
		"price": "$3,000",
		"notes": "CoC 7e 核心武器：頂置彈盤 47 或 97 發，全自動射擊。"
	},
	{
		"id": "vickers_303",
		"name": "維克斯 .303 機槍（Vickers .303）",
		"category": "firearm",
		"skill": "射擊(機槍)",
		"damage": "2D6+4",
		"base_range": "110 碼",
		"attacks_per_round": "全自動",
		"penetration": false,
		"ammo": "250 彈鏈",
		"malfunction": "100",
		"price": "N/A",
		"notes": "CoC 7e 核心武器：一戰英軍制式重機槍，250 發彈鏈；原表故障值標為 N/A（此處以 100 代替）。"
	}
]

const ARMOR_DATABASE := [
	{"id":"thick_winter_coat","name":"厚重冬衣 / 皮夾克","armor":1,"type":"body","notes":"日常防護，幾乎無副作用；無法抵擋子彈（僅防鈍擊/抓咬）。"},
	{"id":"heavy_leather_jacket","name":"騎警/特技用重型皮衣","armor":2,"type":"body","notes":"可防刀割與一般物理打擊，但仍難以防禦火器。"},
	{"id":"stab_vest","name":"防刺背心","armor":3,"type":"body","notes":"對刀劍、爪擊有效；對子彈防護極低（通常僅1點）。"},
	{"id":"concealed_vest","name":"隱蔽式防彈背心（凱夫勒）","armor":4,"type":"body","notes":"僅限軀幹；若敵人瞄準四肢或頭部則無效。"},
	{"id":"heavy_tactical_armor","name":"重型防彈衣 / 戰術護甲","armor":8,"type":"body","notes":"含陶瓷插板的重型軀幹護甲；對敏捷與潛行檢定施加懲罰，極易引起注意。頭部需另行配戴頭盔。"},
	{"id":"riot_shield","name":"鎮暴盾牌","armor":6,"type":"shield","notes":"需單手持有（無法使用雙手武器），提供掩體；一般視為軀幹/掩體防護。"},
	{"id":"chainmail_cuirass","name":"鎖子甲 / 鐵製胸甲","armor":5,"type":"body","notes":"極重，游泳、潛行與攀爬檢定通常施加懲罰骰。"},
	{"id":"safety_helmet","name":"安全帽 / 自行車頭盔","armor":2,"type":"head","notes":"僅限頭部生效；主要防鈍擊與墜落，無法有效防彈。"},
	{"id":"ww1_helmet","name":"鋼盔","armor":5,"type":"head","notes":"僅限頭部生效；主要防彈片與流彈，對直射子彈有限。"},
	{"id":"modern_tactical_helmet","name":"戰術防彈頭盔","armor":6,"type":"head","notes":"僅限頭部生效；可能影響聆聽與偵查。"}
]

const GEAR_DATABASE := [
	{"id":"flashlight","name":"手電筒","type":"light","price":30,"notes":"黑暗中調查/搜索必備；無光源可能受懲罰。"},
	{"id":"kerosene_lamp","name":"煤油燈 / 提燈","type":"light","notes":"照明範圍較廣，但容易打破並引發火災。"},
	{"id":"lantern","name":"舊燈籠","type":"light","notes":"可提供照明。"},
	{"id":"lighter_matches","name":"打火機 / 火柴","type":"light","notes":"提供微弱照明；也可點燃可燃物、燒毀邪教文件或製造煙霧。"},
	{"id":"crowbar","name":"撬棍","type":"tool","price":25,"notes":"力量檢定撬門/木箱可獲獎勵；也可作鈍器（1D8+DB）。"},
	{"id":"lockpick_set","name":"開鎖工具組","type":"tool","price":250,"notes":"使用鎖匠技能必備。"},
	{"id":"camera","name":"相機","type":"tool","notes":"記錄線索或作為證據。"},
	{"id":"first_aid_kit","name":"急救箱","type":"medical","notes":"進行急救/醫學檢定時的必備物品。"},
	{"id":"notebook_pencil","name":"筆記本與鉛筆","type":"investigation","notes":"紀錄NPC名字、暗號、地圖；潮濕或低溫環境也不會斷水。"},
	{"id":"magnifying_glass","name":"放大鏡","type":"investigation","notes":"偵查微小物證、指紋或細小字跡時可獲協助。"},
	{"id":"chalk_tape","name":"粉筆 / 彩色膠帶","type":"investigation","notes":"在迷宮、下水道或大型建築做記號，防止迷路或確認門縫是否被動過。"},
	{"id":"glass_cutter_suction","name":"玻璃刀與吸盤","type":"infiltration","notes":"安靜切割玻璃潛入，避免破窗巨響。"},
	{"id":"mirror_periscope","name":"小型手鏡 / 潛望鏡","type":"infiltration","notes":"偷看轉角或門縫下方，避免直接暴露或直視危險存在。"},
	{"id":"rope_grappling_hook","name":"繩索與攀岩鉤","type":"survival","notes":"下井、逃離窗戶、攀爬或束縛失控對象時非常實用。"},
	{"id":"whiskey_flask","name":"烈酒（威士忌酒壺）","type":"survival","notes":"可安撫恐慌、緊急消毒傷口，或作為簡易燃燒物材料。"},
	{"id":"rifle_scope","name":"步槍狙擊鏡","type":"weapon_mod","notes":"瞄準1輪後基本射程加倍。"},
	{"id":"laser_sight","name":"雷射瞄準器","type":"weapon_mod","notes":"基本射程內射擊可獲獎勵骰，但易暴露位置。"},
	{"id":"suppressor","name":"消音器","type":"weapon_mod","notes":"降低槍聲，可能略減射程/傷害。"},
	# 急救與治療類藥品
	{"id":"morphine","name":"嗎啡安瓿與注射器","type":"medical","notes":"強力止痛；重傷劇痛、休克或無法行動時可緩解並穩定狀態（劇情輔助）。"},
	{"id":"adrenaline","name":"腎上腺素","type":"medical","notes":"急救強心針；瀕死或驟停時配合急救/醫學可爭取搶救時間（劇情輔助）。"},
	{"id":"quinine_antibiotics","name":"奎寧與抗生素","type":"medical","notes":"治療瘧疾、感染或發燒等疾病（劇情輔助）。"},
	{"id":"antiseptic","name":"消毒酒精 / 碘酒 / 雙氧水","type":"medical","notes":"清理傷口防止感染；緊急時高濃度酒精可作助燃劑（劇情輔助）。"},
	# 控制與潛入類藥品
	{"id":"ether_chloroform","name":"乙醚 / 氯仿","type":"chemical","notes":"吸入式麻醉劑；配合潛行/格鬥可使目標昏迷（劇情輔助）。"},
	{"id":"chloral_hydrate","name":"水合氯醛","type":"chemical","notes":"液態安眠藥/迷藥；可混入飲品使目標昏睡（劇情輔助）。"},
	{"id":"sedatives","name":"鎮靜劑 / 巴比妥類藥物","type":"medical","notes":"可讓恐慌或失控目標冷靜/睡著，避免暴露（劇情輔助）。"},
	{"id":"smelling_salts","name":"嗅鹽","type":"medical","notes":"刺激性氨氣；可喚醒昏迷、暈厥或精神恍惚者（劇情輔助）。"},
	{"id":"bandage","name":"繃帶","type":"medical","notes":"可用於簡易包紮，暫時止血或處理輕傷。"},
	# 毒物與特殊藥劑
	{"id":"strychnine_arsenic","name":"士的寧 / 砒霜","type":"chemical","notes":"致命毒物；可辨識或在極端情況下使用（劇情輔助，高風險）。"},
	{"id":"ipecac_charcoal","name":"吐根糖漿 / 活性炭","type":"medical","notes":"催吐與吸附；誤食毒物時可降低毒素傷害（劇情輔助）。"},
	{"id":"acid_alkali","name":"強酸 / 強鹼試劑","type":"chemical","notes":"可腐蝕鎖頭、毀滅證據或近距離防身（劇情輔助）。"},
	# 鑑識與調配工具組
	{"id":"chemistry_kit","name":"可攜式化學/藥學分析箱","type":"tool","notes":"進行藥學/化學化驗所需工具；缺乏工具可能無法檢定或受懲罰。"},
	{"id":"pharmacology_manual","name":"《藥典》或《毒物學手冊》","type":"tool","notes":"查閱可在藥學/毒物相關檢定提供協助（劇情輔助）。"},
	{"id":"empty_vials","name":"空膠囊與小玻璃瓶","type":"tool","notes":"採集、分裝神秘液體或藥粉樣本（劇情輔助）。"},
	{"id":"mysterious_tome","name":"殘破神祕學筆記","type":"tome","notes":"記載禁忌知識與零散法術符號；可用於研讀並嘗試學習法術（高風險）。"},
	{"id":"evelyn_research_backup","name":"艾琳的研究資料副本","type":"document","key_item":true,"notes":"艾琳藏在公寓天花板暗格中的研究副本。裡面整理了蒼白之露樣本觀察、受害者症狀、失蹤者時間線與靜謐之家可能據點的交叉比對，是她留給你繼續追查的後手。"},
	{"id":"shrine_relic_gohei","name":"泛黃的舊御幣（祓除之杖）","type":"relic","key_item":true,"notes":"木柄受潮發黑、粗糙乾澀，紙垂邊緣泛黃捲曲，積著薄灰，但仍維持完整形狀。古社幽夢主線信物。"},
	{"id":"shrine_relic_shimenawa","name":"鬆脫的注連繩結（境界的標記）","type":"relic","key_item":true,"notes":"稻草粗繩乾枯鬆散、草屑脫落，中央夾著佈滿青苔、表面風化的灰白石塊。古社幽夢主線信物。"},
	{"id":"shrine_relic_ema","name":"積灰的賽錢箱木牌（信仰的錨點）","type":"relic","key_item":true,"notes":"巴掌大的古老木牌，邊角磨損圓滑，表面乾裂細紋，上面刻著幾乎看不清的古老神紋。古社幽夢主線信物。"},
	{"id":"shrine_relic_ribbon","name":"褪色蝴蝶結（巫女的記憶）","type":"relic","key_item":true,"notes":"紅白布料褪色成暗紅與灰白，有些許蟲蛀小洞與抽絲，但摺痕整齊，曾被妥善保管過。古社幽夢主線信物。"},
	{"id":"shrine_relic_sake_cup","name":"缺口的素燒酒盞（宴會的餘溫）","type":"relic","key_item":true,"notes":"樸素的紅陶小酒杯，杯沿缺了一個小角，表面佈滿細小裂紋與乾涸酒漬。古社幽夢主線信物。"},
	{"id":"shrine_relic_sakura_petal","name":"陳舊的御守(願望的象徵)","type":"relic","key_item":true,"notes":"一枚陳舊褪色的御守，布面磨損、繫繩鬆散，卻仍被小心收在樹洞深處。它承載著某個早已說不出口的願望，在夜色中彷彿還留著一絲微弱的暖意。古社幽夢主線信物。"},
	{"id":"shrine_relic_spirit_tablet","name":"無名的焦黑神主牌（遺忘的信仰）","type":"relic","key_item":true,"notes":"沒有刻任何文字的木牌，表面留有雷火燒灼的焦黑痕跡與天然木紋，沉甸甸地散發淡淡焦木香。古社幽夢主線信物。"},
	{"id":"shrine_relic_yin_yang_orb","name":"失去光澤的陰陽玉（鎮社之寶）","type":"relic","key_item":true,"notes":"紅白相間的寶玉覆蓋水垢與泥沙，光芒黯淡無光，表面還有一道細微裂痕。古社幽夢主線信物。"}
]

const SPELL_DATABASE := [
	{
		"id": "ward_sign",
		"name": "護身印記",
		"category": "防護/驅逐",
		"desc": "以意志刻畫簡易防護印記，短暫削弱神祕存在的惡意影響。",
		"mp_cost": 2,
		"san_cost": "1",
		"pow_cost": 0,
		"cast_time_minutes": 1,
		"cast_time_label": "1 輪",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "粉筆或可書寫媒介",
		"push_backfire": "印記反噬，你失去 1D4 HP 並額外損失 1 SAN。",
		"side_effect": "施法後你感到頭痛，接下來一次非戰鬥檢定承受 -5 目標值（劇情簡化）。"
	},
	{
		"id": "wither_limb",
		"name": "萎縮詛咒",
		"category": "戰鬥/詛咒",
		"desc": "扭曲目標肢體的生命力，造成痛苦與衰弱。即使成功，施法者也可能感到反噬。",
		"mp_cost": 4,
		"san_cost": "1d4",
		"pow_cost": 0,
		"cast_time_minutes": 1,
		"cast_time_label": "1 輪",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "可見目標",
		"push_backfire": "詛咒反噬自身，你受到 1D6 傷害並額外損失 1D3 SAN。",
		"side_effect": "施法者手臂短暫麻痺，本場戰鬥下一次攻擊檢定 -10。"
	},
	{
		"id": "dominate_mind",
		"name": "心靈壓制",
		"category": "戰鬥/詛咒",
		"desc": "以意志壓迫目標心智，使其短暫遲疑或服從簡單指令。",
		"mp_cost": 5,
		"san_cost": "1d6",
		"pow_cost": 0,
		"cast_time_minutes": 1,
		"cast_time_label": "1 輪",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "目標可被你感知",
		"push_backfire": "心智連結崩潰，你失去 1D6 SAN 並陷入短暫震懾（本回合無法攻擊）。",
		"side_effect": "你感到強烈噁心與精神疲憊。"
	},
	{
		"id": "banish_entity",
		"name": "驅逐異物",
		"category": "防護/驅逐",
		"desc": "迫使不屬於此地的存在退散。對普通人類效果有限。",
		"mp_cost": 6,
		"san_cost": "1d6",
		"pow_cost": 0,
		"cast_time_minutes": 10,
		"cast_time_label": "10 分鐘（儀式）",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "驅逐符號、專注儀式",
		"push_backfire": "驅逐失控，你失去 1D8 SAN 並受到 1D4 HP 傷害。",
		"side_effect": "儀式後你精神恍惚，SAN 額外 -1。"
	},
	{
		"id": "contact_whisper",
		"name": "低語接觸",
		"category": "接觸術",
		"desc": "嘗試接觸不可名狀的低語意志以獲取片段資訊。極度危險。",
		"mp_cost": 4,
		"san_cost": "1d6",
		"pow_cost": 0,
		"cast_time_minutes": 60,
		"cast_time_label": "1 小時（儀式）",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "安靜場所、儀式專注",
		"push_backfire": "異界回應淹沒你的心智，你失去 2D6 SAN。",
		"side_effect": "即使成功，你也會聽到殘留低語，SAN 額外 -1。"
	},
	{
		"id": "wither_blast",
		"name": "枯骨萎縮咒",
		"category": "戰鬥/詛咒",
		"desc": "強行抽離目標肢體的生命力，使其在劇痛中萎縮受創。威力強大但代價沉重。",
		"mp_cost": 8,
		"san_cost": "1d6",
		"pow_cost": 0,
		"cast_time_minutes": 1,
		"cast_time_label": "1 輪",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "可見目標",
		"push_backfire": "萎縮之力反噬，你失去 1D8 HP 並額外損失 1D6 SAN。",
		"side_effect": "施法後你的手掌短暫發黑發麻。"
	},
	{
		"id": "revealing_powder",
		"name": "顯形靈粉",
		"category": "防禦/輔助",
		"desc": "撒出特製靈粉，使隱形或虛化的存在短暫顯形，讓其可被感知與攻擊。",
		"mp_cost": 3,
		"san_cost": "1",
		"pow_cost": 0,
		"cast_time_minutes": 1,
		"cast_time_label": "1 輪",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "靈粉/礦灰混合物",
		"push_backfire": "靈粉爆散入你眼鼻，你失去 1D4 HP 並暫時視線模糊。",
		"side_effect": "空氣中殘留刺鼻粉塵。"
	},
	{
		"id": "guardian_seal",
		"name": "守護結界印",
		"category": "防護/驅逐",
		"desc": "刻畫守護印記並注入意志，形成阻擋異界惡意的結界。極少數不直接傷害心智的守護法術。",
		"mp_cost": 5,
		"san_cost": "0",
		"pow_cost": 5,
		"cast_time_minutes": 30,
		"cast_time_label": "30 分鐘（儀式）",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "印記媒介、注入意志",
		"push_backfire": "結界崩裂反噬，你失去 1D4 SAN 並受到 1D4 傷害。",
		"side_effect": "結界穩定後，你感到一陣空虛疲憊。"
	},
	{
		"id": "flame_wraith",
		"name": "召喚焰靈",
		"category": "召喚/束縛",
		"desc": "召喚短暫現世的焰靈灼燒目標。力量狂暴，難以完全控制。",
		"mp_cost": 8,
		"san_cost": "1d8",
		"pow_cost": 0,
		"cast_time_minutes": 1,
		"cast_time_label": "1 輪",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "火源、召喚符號",
		"push_backfire": "焰靈失控反撲，你受到 2D6 傷害並失去 1D6 SAN。",
		"side_effect": "周圍溫度驟升，空氣焦灼。"
	},
	{
		"id": "will_domination",
		"name": "意志支配",
		"category": "控制/精神",
		"desc": "以意志對抗壓制目標，迫使其服從一個簡單命令。",
		"mp_cost": 1,
		"san_cost": "1d4",
		"pow_cost": 0,
		"cast_time_minutes": 1,
		"cast_time_label": "1 輪",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "可見目標",
		"push_backfire": "反噬使你短暫失神，失去 1D6 SAN 並本回合無法行動。",
		"side_effect": "你感到鼻腔溫熱與精神刺痛。"
	},
	{
		"id": "memory_mist",
		"name": "記憶迷霧",
		"category": "控制/精神",
		"desc": "模糊目標對特定近期事件的記憶，使其難以清晰回想。",
		"mp_cost": 4,
		"san_cost": "1d3",
		"pow_cost": 0,
		"cast_time_minutes": 5,
		"cast_time_label": "5 分鐘",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "與目標對話或接觸",
		"push_backfire": "記憶反衝，你自己失去一段短暫記憶並損失 1D4 SAN。",
		"side_effect": "你感到短暫恍神。"
	},
	{
		"id": "mind_suggestion",
		"name": "心念植入",
		"category": "控制/精神",
		"desc": "將一個看似合理的念頭植入目標心中，使其以為是自己的決定。",
		"mp_cost": 3,
		"san_cost": "1d3",
		"pow_cost": 0,
		"cast_time_minutes": 5,
		"cast_time_label": "5 分鐘",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "與目標交談",
		"push_backfire": "植入失敗並反噬，你失去 1D4 SAN，且目標對你起疑。",
		"side_effect": "你感到輕微偏頭痛。"
	},
	{
		"id": "void_contact",
		"name": "虛界接觸",
		"category": "召喚/接觸",
		"desc": "嘗試與虛界存在建立短暫接觸。回應極度危險，可能帶來知識或瘋狂。",
		"mp_cost": 6,
		"san_cost": "1d10",
		"pow_cost": 0,
		"cast_time_minutes": 60,
		"cast_time_label": "1 小時（儀式）",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "儀式空間、獻祭或象徵物",
		"push_backfire": "虛界回應撕裂心智，你失去 2D10 SAN。",
		"side_effect": "即使成功，你也會長時間感到被注視。"
	},
	{
		"id": "night_wing_bind",
		"name": "夜翼束縛",
		"category": "召喚/束縛",
		"desc": "召喚並束縛一隻夜翼異獸作為短暫協助。召喚儀式危險且消耗巨大。",
		"mp_cost": 10,
		"san_cost": "2d6",
		"pow_cost": 1,
		"cast_time_minutes": 30,
		"cast_time_label": "30 分鐘（儀式）",
		"first_cast": "hard_pow",
		"opposed": "POW",
		"materials": "召喚符號、儀式呼喚",
		"push_backfire": "夜翼異獸掙脫束縛撲向你，你失去 2D6 SAN 並受到 1D8 傷害。",
		"side_effect": "儀式後空氣中殘留腐臭與冷風。"
	},
	{
		"id": "rift_gate",
		"name": "開啟隙門",
		"category": "召喚/傳送",
		"desc": "撕開空間裂隙形成短暫隙門。需要永久消耗意志，極度危險。",
		"mp_cost": 7,
		"san_cost": "1d8",
		"pow_cost": 5,
		"cast_time_minutes": 60,
		"cast_time_label": "1 小時（儀式）",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "空間錨點、儀式刻畫",
		"push_backfire": "隙門崩塌，你失去 2D6 SAN 並受到 1D6 傷害。",
		"side_effect": "隙門關閉後，你感到身體被拉扯過。"
	},
	{
		"id": "flesh_ward",
		"name": "肉身護幕",
		"category": "防禦/輔助",
		"desc": "消耗魔力在身體表面形成無形護幕，短暫吸收傷害。",
		"mp_cost": 4,
		"san_cost": "1",
		"pow_cost": 0,
		"cast_time_minutes": 1,
		"cast_time_label": "1 輪",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "無",
		"push_backfire": "護幕反噬，你失去 1D4 HP 並感到全身灼痛。",
		"side_effect": "護幕消散時你會短暫虛弱。"
	},
	{
		"id": "rift_sense",
		"name": "隙門感應",
		"category": "防禦/輔助",
		"desc": "感應附近是否存在隱藏的空間裂隙或異常通道。",
		"mp_cost": 2,
		"san_cost": "1",
		"pow_cost": 0,
		"cast_time_minutes": 5,
		"cast_time_label": "5 分鐘",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "安靜專注",
		"push_backfire": "感應過載，你失去 1D4 SAN 並頭痛欲裂。",
		"side_effect": "你短暫感到方向感混亂。"
	},
	{
		"id": "weapon_imbue",
		"name": "武器附靈",
		"category": "防禦/輔助",
		"desc": "將意志灌注武器，使其短暫獲得對異常存在的傷害能力。",
		"mp_cost": 6,
		"san_cost": "1d4",
		"pow_cost": 2,
		"cast_time_minutes": 30,
		"cast_time_label": "30 分鐘（儀式）",
		"first_cast": "hard_pow",
		"opposed": "",
		"materials": "武器、儀式刻印",
		"push_backfire": "附靈失敗，武器反噬，你失去 1D6 SAN 並受到 1D4 傷害。",
		"side_effect": "武器散發不祥寒意。"
	}
]

func _get_spell(spell_id: String) -> Dictionary:
	for s in SPELL_DATABASE:
		if str(s.get("id", "")) == spell_id:
			return s
	return {}

func _known_spells() -> Array:
	if investigator.is_empty():
		return []
	var arr: Array = investigator.get("known_spells", [])
	return arr

func _knows_spell(spell_id: String) -> bool:
	return _known_spells().has(spell_id)

func _spell_cast_state(spell_id: String) -> Dictionary:
	var m: Dictionary = investigator.get("spell_mastery", {})
	var st = m.get(spell_id, {})
	if st is Dictionary:
		return st
	return {}

func _spell_has_cast_success(spell_id: String) -> bool:
	return bool(_spell_cast_state(spell_id).get("cast_success", false))

func _mark_spell_cast_success(spell_id: String) -> void:
	var m: Dictionary = investigator.get("spell_mastery", {})
	var st: Dictionary = _spell_cast_state(spell_id).duplicate(true)
	st["cast_success"] = true
	m[spell_id] = st
	investigator["spell_mastery"] = m

func _spell_cost_text(sp: Dictionary) -> String:
	return "MP %d / SAN %s%s / %s" % [
		int(sp.get("mp_cost", 0)),
		str(sp.get("san_cost", "0")),
		(" / POW 永久 %d" % int(sp.get("pow_cost", 0))) if int(sp.get("pow_cost", 0)) > 0 else "",
		str(sp.get("cast_time_label", ""))
	]

func _parse_san_cost(expr: String) -> int:
	var s := expr.strip_edges().to_lower()
	if s == "":
		return 0
	if s.find("d") == -1:
		return maxi(0, int(s))
	var parts := s.split("d")
	var n := maxi(1, int(parts[0]))
	var rest := parts[1]
	var sides := 6
	var bonus := 0
	if "+" in rest:
		var p2 := rest.split("+")
		sides = maxi(2, int(p2[0]))
		bonus = int(p2[1])
	elif "-" in rest:
		var p2 := rest.split("-")
		sides = maxi(2, int(p2[0]))
		bonus = -int(p2[1])
	else:
		sides = maxi(2, int(rest))
	var total := bonus
	for _i in range(n):
		total += rng.randi_range(1, sides)
	return maxi(0, total)

func _can_attempt_spell_learning() -> bool:
	if investigator.is_empty():
		return false
	for it in investigator.get("items", []):
		if str(it) == "mysterious_tome":
			return true
		var d := _get_gear(str(it))
		if not d.is_empty() and str(d.get("type", "")) == "tome":
			return true
	return false

func _learn_spell(spell_id: String, source: String = "研讀") -> void:
	if investigator.is_empty():
		return
	var sp := _get_spell(spell_id)
	if sp.is_empty():
		_log("找不到法術資料：%s" % spell_id)
		return
	if _knows_spell(spell_id):
		_log("你已經學會法術「%s」。" % str(sp.get("name", spell_id)))
		return
	var san_cost := rng.randi_range(1, 4)
	var hours := rng.randi_range(2, 12)
	_advance_game_time(hours * 60, "理解法術原理")
	_lose_san(san_cost, "理解法術「%s」的禁忌原理" % str(sp.get("name", spell_id)))
	if _check_end():
		return
	var myth := _skill_value("神祕學見聞")
	var hard_target := clampi(int(floor(myth / 2.0)), 1, 99)
	var roll := _roll_d100()
	var ok := roll <= hard_target
	_log("[b]法術學習檢定（神祕學見聞 困難）[/b]：%s 擲出 %d / 目標 %d → %s" % [str(sp.get("name","")), roll, hard_target, "成功" if ok else "失敗"])
	if ok:
		var arr := _known_spells().duplicate()
		arr.append(spell_id)
		investigator["known_spells"] = arr
		_log("[color=#90be6d]你成功理解並學會法術「%s」[/color]（來源：%s）。" % [str(sp.get("name","")), source])
	else:
		_log("你未能完全理解「%s」的原理，法術尚未學會。你可以在安全時再嘗試。" % str(sp.get("name","")))
	_update_status()

func _show_spell_learning_menu() -> void:
	if not _can_attempt_spell_learning():
		_log("[color=#f4a261]你缺乏研讀法術的基礎（需要殘破神祕學筆記，或神祕學見聞 >= 5）。[/color]")
		_show_house_map()
		return
	_clear_choices()
	_log("[b]研讀與學習法術[/b]\n你嘗試理解禁忌知識。學習會消耗時間並造成理智損失，且需要通過困難神祕學見聞檢定。")
	for sp in SPELL_DATABASE:
		var sid := str(sp.get("id",""))
		var nm := str(sp.get("name",""))
		if _knows_spell(sid):
			_add_choice("%s（已學會）" % nm, func(): _show_spell_learning_menu(), true)
		else:
			_add_choice("學習：%s［%s｜%s］" % [nm, str(sp.get("category","")), _spell_cost_text(sp)], func(id=sid):
				_learn_spell(id, "殘破神祕學筆記/研讀")
				if not _check_end() and not bool(combat_state.get("active", false)):
					_show_spell_learning_menu()
			)
	_add_choice("返回原來的介面", _show_house_map)

func _show_spell_cast_menu(combat_mode: bool = false) -> void:
	var known := _known_spells()
	_clear_choices()
	if known.is_empty():
		_log("你尚未學會任何法術。")
		if combat_mode:
			_combat_round()
		else:
			_show_house_map()
		return
	_log("[b]施放法術[/b]\n選擇要施放的法術。首次施法通常需要困難 POW 檢定；失敗仍會支付代價。")
	for sid_v in known:
		var sid := str(sid_v)
		var sp := _get_spell(sid)
		if sp.is_empty():
			continue
		var nm := str(sp.get("name", sid))
		var mastered := _spell_has_cast_success(sid)
		var label := "%s%s［%s］" % [nm, "（已熟練）" if mastered else "（首次施法需困難POW）", _spell_cost_text(sp)]
		_add_choice(label, func(id=sid, cm=combat_mode): _begin_cast_spell(id, cm))
	if combat_mode:
		_add_choice("返回戰鬥行動", _combat_round)
	else:
		_add_choice("返回原來的介面", _show_house_map)

func _begin_cast_spell(spell_id: String, combat_mode: bool = false) -> void:
	var sp := _get_spell(spell_id)
	if sp.is_empty():
		return
	if bool(investigator.get("unconscious", false)) or int(investigator.get("hp",0)) <= 0:
		_log("[color=#f4a261]你目前無法施法。[/color]")
		if combat_mode: _after_player_combat_action()
		else: _show_house_map()
		return
	var minutes := int(sp.get("cast_time_minutes", 1))
	if combat_mode and minutes > 1:
		_log("[color=#f4a261]「%s」需要 %s，無法在戰鬥回合中快速施放。[/color]" % [str(sp.get("name", spell_id)), str(sp.get("cast_time_label","較長時間"))])
		_combat_round()
		return
	if minutes > 0:
		_advance_game_time(minutes, "施法：%s" % str(sp.get("name", spell_id)))
		if _check_end():
			return
	var first_needs := str(sp.get("first_cast", "")) == "hard_pow" and not _spell_has_cast_success(spell_id)
	var pow := int(investigator.get("attrs", {}).get("POW", 50))
	var hard_pow := clampi(int(floor(pow / 2.0)), 1, 99)
	if first_needs:
		var roll := _roll_d100()
		var ok := roll <= hard_pow
		_log("[b]首次施法困難 POW 檢定[/b]：%s 擲出 %d / 目標 %d → %s" % [str(sp.get("name","")), roll, hard_pow, "成功" if ok else "失敗"])
		if not ok:
			_apply_spell_costs(sp, "施法失敗：%s" % str(sp.get("name","")))
			if _check_end():
				return
			_clear_choices()
			_log("[color=#f4a261]法術未能成形，但代價已被支付。你可以選擇推動檢定（孤注一擲）。[/color]")
			_add_choice("推動檢定（再次困難POW，失敗將災難反噬）", func(id=spell_id, cm=combat_mode): _push_cast_spell(id, cm))
			_add_choice("接受失敗", func(cm=combat_mode):
				if cm: _after_player_combat_action()
				else: _show_house_map()
			)
			return
		_mark_spell_cast_success(spell_id)
	_apply_spell_costs(sp, "施法：%s" % str(sp.get("name","")))
	if _check_end():
		return
	_resolve_spell_effect(spell_id, combat_mode, false)

func _push_cast_spell(spell_id: String, combat_mode: bool = false) -> void:
	var sp := _get_spell(spell_id)
	if sp.is_empty():
		return
	var pow := int(investigator.get("attrs", {}).get("POW", 50))
	var hard_pow := clampi(int(floor(pow / 2.0)), 1, 99)
	var roll := _roll_d100()
	var ok := roll <= hard_pow
	_log("[b]推動施法檢定（困難 POW）[/b]：%s 擲出 %d / 目標 %d → %s" % [str(sp.get("name","")), roll, hard_pow, "成功" if ok else "失敗"])
	if ok:
		_mark_spell_cast_success(spell_id)
		_log("[color=#90be6d]你勉強穩住意志，法術最終成形。[/color]")
		_resolve_spell_effect(spell_id, combat_mode, false)
		return
	var bf := str(sp.get("push_backfire", "法術失控，造成嚴重反噬。"))
	_log("[color=#ff4d4f]推動失敗：%s[/color]" % bf)
	_lose_san(rng.randi_range(1,6), "推動施法失控：%s" % str(sp.get("name","")))
	if not _check_end():
		_lose_hp(rng.randi_range(1,4), "法術反噬：%s" % str(sp.get("name","")), "magic")
	if _check_end():
		return
	if combat_mode:
		_after_player_combat_action()
	else:
		_show_house_map()

func _apply_spell_costs(sp: Dictionary, reason: String) -> void:
	var mp_cost := int(sp.get("mp_cost", 0))
	var san_cost := _parse_san_cost(str(sp.get("san_cost", "0")))
	var pow_cost := int(sp.get("pow_cost", 0))
	if mp_cost > 0:
		_spend_mp(mp_cost, reason, true)
	if _check_end():
		return
	if san_cost > 0:
		_lose_san(san_cost, reason)
	if _check_end():
		return
	if pow_cost > 0:
		_apply_pow_permanent_change(-pow_cost, "施法永久代價：%s" % str(sp.get("name","")))

func _resolve_spell_effect(spell_id: String, combat_mode: bool = false, pushed: bool = false) -> void:
	var sp := _get_spell(spell_id)
	if sp.is_empty():
		return
	var nm := str(sp.get("name", spell_id))
	_log("[color=#8ecae6]你施放了法術「%s」！[/color]" % nm)
	if rng.randf() < 0.35:
		_log("[color=#f4a261]副作用：%s[/color]" % str(sp.get("side_effect", "你感到精神疲憊。")))
	match spell_id:
		"ward_sign":
			investigator["ward_sign_active"] = 3
			_log("護身印記在你周圍成形，短暫減輕神祕威脅（3 次觸發內生效，簡化）。")
		"wither_limb":
			if combat_mode and bool(combat_state.get("active", false)):
				var m := _get_monster(str(combat_state.get("monster_id","")))
				var target_pow := int(m.get("stats", {}).get("POW", 50))
				var opp := _opposed_pow_check(int(investigator.get("attrs",{}).get("POW",50)), target_pow)
				if opp.get("success", false):
					var dmg := rng.randi_range(2, 8)
					combat_state["hp"] = maxi(0, int(combat_state.get("hp",0)) - dmg)
					_combat_sync_top_level_to_enemy()
					_log("[color=#90be6d]萎縮詛咒命中！%s 受到 %d 點傷害。[/color]" % [str(combat_state.get("name","敵人")), dmg])
				else:
					_log("[color=#f4a261]目標抵抗了萎縮詛咒。[/color]")
			else:
				_log("萎縮詛咒需要在戰鬥或有明確目標時才能發揮完整效果。你浪費了部分力量。")
		"dominate_mind":
			if combat_mode and bool(combat_state.get("active", false)):
				var m2 := _get_monster(str(combat_state.get("monster_id","")))
				var tpow := int(m2.get("stats", {}).get("POW", 50))
				var opp2 := _opposed_pow_check(int(investigator.get("attrs",{}).get("POW",50)), tpow)
				if opp2.get("success", false):
					combat_state["enemy_stunned"] = 1
					_combat_sync_top_level_to_enemy()
					_log("[color=#90be6d]心靈壓制成功！%s 下回合行動受阻。[/color]" % str(combat_state.get("name","敵人")))
				else:
					_log("[color=#f4a261]目標意志強硬，心靈壓制失敗。[/color]")
			else:
				_log("你對周圍施加心靈壓力，但沒有明確目標。效果微弱。")
		"banish_entity":
			if combat_mode and bool(combat_state.get("active", false)):
				var m3 := _get_monster(str(combat_state.get("monster_id","")))
				var tpow3 := int(m3.get("stats", {}).get("POW", 50))
				var opp3 := _opposed_pow_check(int(investigator.get("attrs",{}).get("POW",50)), tpow3)
				if opp3.get("success", false):
					_log("[color=#90be6d]驅逐異物生效！%s 被迫退散。[/color]" % str(combat_state.get("name","敵人")))
					combat_state["hp"] = 0
					_combat_sync_top_level_to_enemy()
				else:
					_log("[color=#f4a261]驅逐失敗，異物仍然盤踞。[/color]")
			else:
				_log("驅逐儀式完成，周圍的惡意短暫退卻。")
				investigator["ward_sign_active"] = maxi(int(investigator.get("ward_sign_active",0)), 2)
		"contact_whisper":
			var roll_info := _roll_d100()
			if roll_info <= clampi(_skill_value("神祕學見聞") + 20, 5, 95):
				_log("[color=#90be6d]低語中浮現片段訊息：你感覺到此地深處仍有未解之物。[/color]")
				investigator["san"] = maxi(0, int(investigator.get("san",0)) - 1)
			else:
				_log("[color=#f4a261]低語只帶來混亂與恐懼。[/color]")
				_lose_san(rng.randi_range(1,4), "低語接觸的混亂回響")
		"wither_blast":
			if combat_mode and bool(combat_state.get("active", false)):
				var m := _get_monster(str(combat_state.get("monster_id","")))
				var tpow := int(m.get("stats", {}).get("POW", 50))
				var opp := _opposed_pow_check(int(investigator.get("attrs",{}).get("POW",50)), tpow)
				if opp.get("success", false):
					var dmg := rng.randi_range(4, 12)
					combat_state["hp"] = maxi(0, int(combat_state.get("hp",0)) - dmg)
					_combat_sync_top_level_to_enemy()
					combat_state["enemy_stunned"] = maxi(int(combat_state.get("enemy_stunned",0)), 1)
					_combat_sync_top_level_to_enemy()
					_log("[color=#90be6d]枯骨萎縮咒命中！%s 肢體劇烈萎縮，受到 %d 點傷害並暫時行動受阻。[/color]" % [str(combat_state.get("name","敵人")), dmg])
				else:
					_log("[color=#f4a261]目標抵抗了枯骨萎縮咒。[/color]")
			else:
				_log("枯骨萎縮咒需要明確目標。你感到一股惡意在空中消散。")
		"revealing_powder":
			investigator["revealed_hidden"] = 3
			_log("[color=#90be6d]顯形靈粉灑出，周圍隱匿的異象短暫顯形（3 次事件/戰鬥觸發內有效，簡化）。[/color]")
			if combat_mode and bool(combat_state.get("active", false)):
				combat_state["enemy_revealed"] = true
				_combat_sync_top_level_to_enemy()
				_log("敵人的輪廓被靈粉標記，接下來更難躲避你的攻擊。")
		"guardian_seal":
			investigator["guardian_seal_active"] = 5
			_log("[color=#90be6d]守護結界印成形，形成短暫保護屏障（5 次觸發內減輕傷害/異象衝擊，簡化）。[/color]")
		"flame_wraith":
			if combat_mode and bool(combat_state.get("active", false)):
				var m3 := _get_monster(str(combat_state.get("monster_id","")))
				var tpow3 := int(m3.get("stats", {}).get("POW", 50))
				var opp3 := _opposed_pow_check(int(investigator.get("attrs",{}).get("POW",50)), tpow3)
				var dmg3 := rng.randi_range(6, 14)
				if opp3.get("success", false):
					dmg3 += 2
				combat_state["hp"] = maxi(0, int(combat_state.get("hp",0)) - dmg3)
				_combat_sync_top_level_to_enemy()
				_log("[color=#ff6b6b]焰靈呼嘯而出！%s 受到 %d 點灼燒傷害。[/color]" % [str(combat_state.get("name","敵人")), dmg3])
			else:
				_log("焰靈在空氣中咆哮後消散，周圍留下焦痕。")
		"will_domination":
			if combat_mode and bool(combat_state.get("active", false)):
				var m4 := _get_monster(str(combat_state.get("monster_id","")))
				var tpow4 := int(m4.get("stats", {}).get("POW", 50))
				var opp4 := _opposed_pow_check(int(investigator.get("attrs",{}).get("POW",50)), tpow4)
				if opp4.get("success", false):
					combat_state["enemy_stunned"] = maxi(int(combat_state.get("enemy_stunned",0)), 1)
					_combat_sync_top_level_to_enemy()
					_log("[color=#90be6d]意志支配成功！你迫使 %s 服從簡單命令，本回合失去行動。[/color]" % str(combat_state.get("name","敵人")))
				else:
					_log("[color=#f4a261]目標意志對抗成功，支配失敗。[/color]")
			else:
				_log("你試圖施加意志支配，但此處沒有合適目標。")
		"memory_mist":
			_log("[color=#90be6d]記憶迷霧擴散，目標對近期事件的記憶變得模糊（劇情效果）。[/color]")
			investigator["whd_clue"] = int(investigator.get("whd_clue",0)) # no-op keep state
		"mind_suggestion":
			_log("[color=#90be6d]你將一個看似合理的念頭植入目標心中（劇情效果）。[/color]")
		"void_contact":
			var vc_roll := _roll_d100()
			if vc_roll <= clampi(_skill_value("神祕學見聞") + 10, 5, 90):
				_log("[color=#90be6d]虛界回應了你的呼喚，你獲得一段破碎但有用的啟示。[/color]")
				investigator["whd_clue"] = int(investigator.get("whd_clue",0)) + 1
				_lose_san(rng.randi_range(1,4), "虛界接觸的真相衝擊")
			else:
				_log("[color=#f4a261]虛界只回以混亂與惡意。[/color]")
				_lose_san(rng.randi_range(2,8), "虛界接觸失控")
		"night_wing_bind":
			if combat_mode and bool(combat_state.get("active", false)):
				var m5 := _get_monster(str(combat_state.get("monster_id","")))
				var tpow5 := int(m5.get("stats", {}).get("POW", 50))
				var opp5 := _opposed_pow_check(int(investigator.get("attrs",{}).get("POW",50)), tpow5)
				if opp5.get("success", false):
					var dmg5 := rng.randi_range(4, 10)
					combat_state["hp"] = maxi(0, int(combat_state.get("hp",0)) - dmg5)
					_combat_sync_top_level_to_enemy()
					_log("[color=#90be6d]夜翼異獸受你束縛，俯衝攻擊 %s 造成 %d 傷害後消散。[/color]" % [str(combat_state.get("name","敵人")), dmg5])
				else:
					_log("[color=#f4a261]夜翼異獸抗拒束縛，僅造成混亂便消失。[/color]")
			else:
				investigator["night_wing_aid"] = 1
				_log("[color=#90be6d]夜翼異獸短暫受你束縛，可在危急時協助你一次（簡化）。[/color]")
		"rift_gate":
			investigator["rift_gate_ready"] = true
			_log("[color=#90be6d]隙門短暫成形又穩定下來。你感覺到一條危險但可用的逃脫路徑（劇情簡化）。[/color]")
		"flesh_ward":
			var ward_hp := rng.randi_range(1,6) + rng.randi_range(1,6)
			investigator["flesh_ward_hp"] = int(investigator.get("flesh_ward_hp",0)) + ward_hp
			_log("[color=#90be6d]肉身護幕覆蓋全身，獲得 %d 點臨時護幕值。[/color]" % ward_hp)
		"rift_sense":
			var found := false
			if _is_map_scenario() and not house_map_state.is_empty():
				var cur_id := str(house_map_state.get("current",""))
				var lm: Dictionary = house_map_state.get("landmarks", {})
				var cur: Dictionary = lm.get(cur_id, {})
				if cur.has("stairs_to") or cur_id.find("stair") != -1 or cur_id == _house_map_escape_landmark():
					found = true
			if found:
				_log("[color=#90be6d]隙門感應捕捉到附近異常通道/樓梯/出口的波動。[/color]")
			else:
				_log("你感應到微弱空間波動，但附近沒有明顯的隙門。")
		"weapon_imbue":
			investigator["weapon_imbue_turns"] = 5
			_log("[color=#90be6d]武器附靈完成！你的武器在接下來 5 次攻擊/回合內獲得附靈加成（簡化）。[/color]")
		_:
			_log("法術生效，但沒有明顯效果。")

	if _check_end():
		return
	if combat_mode and bool(combat_state.get("active", false)):
		if int(combat_state.get("hp", 0)) <= 0:
			_combat_win()
		else:
			_after_player_combat_action()
	elif combat_mode:
		pass
	else:
		_show_house_map()

func _opposed_pow_check(player_pow: int, target_pow: int) -> Dictionary:
	var p_roll := _roll_d100()
	var t_roll := _roll_d100()
	var p_succ := p_roll <= clampi(player_pow, 1, 99)
	var t_succ := t_roll <= clampi(target_pow, 1, 99)
	_log("意志對抗：你 %d/%d(%s) vs 目標 %d/%d(%s)" % [p_roll, clampi(player_pow,1,99), "成功" if p_succ else "失敗", t_roll, clampi(target_pow,1,99), "成功" if t_succ else "失敗"])
	if p_succ and not t_succ:
		return {"success": true}
	if not p_succ and t_succ:
		return {"success": false}
	if p_succ and t_succ:
		return {"success": player_pow >= target_pow}
	return {"success": false}


func _get_armor(armor_id: String) -> Dictionary:
	for a in ARMOR_DATABASE:
		if str(a.get("id","")) == armor_id:
			return a
	return {}

func _get_gear(gear_id: String) -> Dictionary:
	for g in GEAR_DATABASE:
		if str(g.get("id","")) == gear_id:
			return g
	return {}

func _has_light_source() -> bool:
	if bool(investigator.get("house_has_lantern", false)):
		return true
	var items: Array = investigator.get("items", [])
	for it in items:
		var sid := str(it)
		if sid in ["手電筒","煤油燈 / 提燈","舊燈籠","flashlight","kerosene_lamp","lantern"]:
			return true
		# also check by gear id/name stored as dict? keep simple
		var g := _get_gear(sid)
		if not g.is_empty() and str(g.get("type","")) == "light":
			return true
	# check equipment slots? no light slot, but items enough
	return false

func _equipped_armor_id(slot: String) -> String:
	_ensure_inventory_state()
	var eq: Dictionary = investigator.get("equipment", {})
	if slot == "head":
		return str(eq.get("armor_head", ""))
	return str(eq.get("armor_body", ""))

func _current_armor_value(damage_type: String = "physical", hit_location: String = "body") -> int:
	_ensure_inventory_state()
	var slot := "armor_head" if hit_location == "head" else "armor_body"
	var armor_id := _equipped_armor_id("head" if hit_location == "head" else "body")
	if armor_id == "":
		return 0
	var a := _get_armor(armor_id)
	if a.is_empty():
		return 0
	var val := int(a.get("armor", 0))
	# simple rule: stab vest weak vs bullets
	if armor_id == "stab_vest" and damage_type == "bullet":
		val = 1
	# thick coat can't stop bullets
	if armor_id == "thick_winter_coat" and damage_type == "bullet":
		val = 0
	# safety/bike helmet not effective vs bullets
	if armor_id == "safety_helmet" and damage_type == "bullet":
		val = 0
	return maxi(0, val)

func _armor_skill_penalty(skill_or_attr: String) -> int:
	_ensure_inventory_state()
	var s := skill_or_attr
	var penalty := 0
	# body/shield slot
	var body_id := _equipped_armor_id("body")
	match body_id:
		"heavy_tactical_armor":
			if s in ["閃避", "潛行", "攀爬", "游泳", "跳躍", "鎖匠", "妙手"]:
				penalty += 20
			elif s in ["取悅", "話術", "恐嚇", "魅惑"]:
				penalty += 10
		"chainmail_cuirass":
			if s in ["潛行", "攀爬", "游泳"]:
				penalty += 20
			elif s in ["閃避", "跳躍"]:
				penalty += 10
		"riot_shield":
			if s in ["閃避", "潛行", "攀爬", "游泳"]:
				penalty += 10
		"heavy_leather_jacket":
			if s in ["游泳"]:
				penalty += 5
	# head slot
	var head_id := _equipped_armor_id("head")
	match head_id:
		"modern_tactical_helmet":
			if s in ["聆聽", "偵查"]:
				penalty += 10
			elif s in ["取悅", "話術", "恐嚇", "魅惑"]:
				penalty += 5
		"ww1_helmet":
			if s in ["聆聽", "偵查"]:
				penalty += 5
		"safety_helmet":
			if s in ["聆聽"]:
				penalty += 5
	return mini(penalty, 40)

func _armor_display_name(armor_id: String) -> String:
	var a := _get_armor(armor_id)
	if a.is_empty():
		return armor_id
	return str(a.get("name", armor_id))

func _gear_display_name(gear_id: String) -> String:
	var g := _get_gear(gear_id)
	if g.is_empty():
		return gear_id
	return str(g.get("name", gear_id))

func _add_inventory_item(item_id: String) -> bool:
	_ensure_inventory_state()
	var items: Array = investigator.get("items", [])
	var max_slots := int(investigator.get("max_item_slots", 12))
	if items.size() >= max_slots:
		_log("[color=#f4a261]道具欄已滿（%d/%d），無法取得 %s。[/color]" % [items.size(), max_slots, _gear_display_name(item_id)])
		return false
	# 防止關鍵/唯一道具重複取得（也檢查倉庫）
	var gid := str(item_id)
	var g := _get_gear(gid)
	var is_key := (not g.is_empty() and bool(g.get("key_item", false))) or _is_key_progress_item(gid)
	if is_key and _has_item(gid):
		return false
	items.append(gid)
	investigator["items"] = items
	return true

func _has_item(item_id: String) -> bool:
	_ensure_inventory_state()
	var items: Array = investigator.get("items", [])
	if items.has(item_id):
		return true
	var g := _get_gear(item_id)
	var target_name := str(g.get("name", item_id)) if not g.is_empty() else item_id
	for it in items:
		if str(it) == target_name:
			return true
	# 也檢查倉庫（避免放入倉庫後被判定遺失而重複取得）
	var wh: Array = investigator.get("warehouse", [])
	if wh.has(item_id):
		return true
	for it in wh:
		if str(it) == target_name:
			return true
	return false

func _is_key_progress_item(item_id: String) -> bool:
	# 通關所需的關鍵物品不可丟棄（依劇本/旗標判定）
	var sid := str(item_id)
	if sid == "":
		return false
	var g := _get_gear(sid)
	if not g.is_empty() and bool(g.get("key_item", false)):
		return true
	var key_ids := ["quest_key", "seal_key", "barrier_key"]
	if sid in key_ids:
		return true
	# 夜梟舊屋：目前關鍵進度以旗標保存，無必丟不可的道具；保留機制供未來劇本使用
	return false

func _clear_unused_scenario_key_items() -> void:
	_ensure_inventory_state()
	var removed: Array[String] = []
	for container_key in ["items", "warehouse"]:
		var arr: Array = investigator.get(container_key, [])
		var kept: Array = []
		for raw in arr:
			var iid := str(raw)
			var g := _get_gear(iid)
			var is_key := (not g.is_empty() and bool(g.get("key_item", false))) or _is_key_progress_item(iid)
			if is_key:
				if not removed.has(_gear_display_name(iid)):
					removed.append(_gear_display_name(iid))
			else:
				kept.append(iid)
		investigator[container_key] = kept
	if not removed.is_empty():
		_log("[color=#adb5bd]劇本完成，已自動清除未使用的關鍵道具：%s[/color]" % "、".join(removed))

func _grant_gear(gear_id: String) -> bool:
	var g := _get_gear(gear_id)
	if g.is_empty():
		return false
	if _add_inventory_item(gear_id):
		_log("[color=#90be6d]獲得裝備/道具：%s[/color]（%s）" % [str(g.get("name", gear_id)), str(g.get("notes", ""))])
		return true
	return false

func _grant_weapon(weapon_id: String) -> bool:
	if weapon_id == "" or weapon_id == "unarmed":
		return false
	var w := _get_weapon(weapon_id)
	if w.is_empty():
		return false
	_ensure_weapon_state()
	var ws: Array = investigator.get("weapons", [])
	if ws.has(weapon_id):
		return false
	ws.append(weapon_id)
	investigator["weapons"] = ws
	_log("[color=#90be6d]獲得武器：%s[/color]（技能：%s，傷害：%s）" % [str(w.get("name", weapon_id)), str(w.get("skill", "")), str(w.get("damage", ""))])
	return true

func _grant_armor(armor_id: String, auto_equip: bool = false) -> bool:
	if armor_id == "":
		return false
	var a := _get_armor(armor_id)
	if a.is_empty():
		return false
	_ensure_inventory_state()
	var ars: Array = investigator.get("armors", [])
	if not ars.has(armor_id):
		ars.append(armor_id)
		investigator["armors"] = ars
		_log("[color=#90be6d]獲得防具：%s[/color]（護甲 %d，%s）" % [str(a.get("name", armor_id)), int(a.get("armor", 0)), str(a.get("notes", ""))])
	if auto_equip:
		var eq: Dictionary = investigator.get("equipment", {})
		var atype := str(a.get("type", "body"))
		var slot_key := "armor_head" if atype == "head" else "armor_body"
		if str(eq.get(slot_key, "")) == "":
			eq[slot_key] = armor_id
			investigator["equipment"] = eq
	return true

func _apply_occupation_starting_gear() -> void:
	if investigator.is_empty():
		return
	_ensure_inventory_state()
	var occ_id := str(investigator.get("occupation", ""))
	var occ: Dictionary = {}
	for o in OCCUPATIONS:
		if str(o.get("id", "")) == occ_id:
			occ = o
			break
	if occ.is_empty():
		return
	var starting_items = occ.get("starting_items", [])
	if starting_items is Array:
		for it in starting_items:
			var sid := str(it)
			if sid != "" and not _has_item(sid):
				_grant_gear(sid)
	var starting_weapons = occ.get("starting_weapons", [])
	if starting_weapons is Array:
		for wid in starting_weapons:
			var swid := str(wid)
			if swid != "":
				_grant_weapon(swid)
	var starting_armor = occ.get("starting_armor", "")
	if starting_armor is Array:
		for aid in starting_armor:
			_grant_armor(str(aid), true)
	elif str(starting_armor) != "":
		_grant_armor(str(starting_armor), true)

func _grant_random_armor() -> Dictionary:
	_ensure_inventory_state()
	var owned: Array = investigator.get("armors", [])
	var pool: Array = []
	for a in ARMOR_DATABASE:
		var aid := str(a.get("id", ""))
		if not owned.has(aid):
			pool.append(a)
	if pool.is_empty():
		for a in ARMOR_DATABASE:
			pool.append(a)
	if pool.is_empty():
		return {}
	var picked: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
	var aid2 := str(picked.get("id", ""))
	if not owned.has(aid2):
		owned.append(aid2)
		investigator["armors"] = owned
	_log("[color=#90be6d]獲得防具：%s[/color]（護甲 %d，%s）" % [str(picked.get("name", "")), int(picked.get("armor", 0)), str(picked.get("notes", ""))])
	return picked

func _maybe_grant_random_armor(chance: float = 0.25) -> void:
	if investigator.is_empty():
		return
	if rng.randf() <= chance:
		_grant_random_armor()

func _maybe_grant_random_gear(chance: float = 0.35) -> void:
	if investigator.is_empty():
		return
	if rng.randf() > chance:
		return
	var pool: Array = []
	for g in GEAR_DATABASE:
		pool.append(str(g.get("id", "")))
	if pool.is_empty():
		return
	_grant_gear(str(pool[rng.randi_range(0, pool.size() - 1)]))

func _get_weapon(weapon_id: String) -> Dictionary:
	for w in WEAPON_DATABASE:
		if str(w.get("id", "")) == weapon_id:
			return w
	return {}

func _ensure_weapon_state() -> void:
	_ensure_inventory_state()

func _ensure_inventory_state() -> void:
	if investigator.is_empty():
		return
	if not investigator.has("gender"):
		investigator["gender"] = "male"
	# weapons
	if not investigator.has("weapons"):
		investigator["weapons"] = ["unarmed"]
	var ws: Array = investigator.get("weapons", [])
	if not ws.has("unarmed"):
		ws.insert(0, "unarmed")
	investigator["weapons"] = ws
	if str(investigator.get("equipped_weapon", "")) == "":
		investigator["equipped_weapon"] = "unarmed"
	if _get_weapon(str(investigator.get("equipped_weapon", "unarmed"))).is_empty():
		investigator["equipped_weapon"] = "unarmed"
	# armors
	if not investigator.has("armors"):
		investigator["armors"] = []
	var ars: Array = investigator.get("armors", [])
	# equipment slots
	var eq: Dictionary = investigator.get("equipment", {})
	if not eq.has("weapon"): eq["weapon"] = str(investigator.get("equipped_weapon", "unarmed"))
	if not eq.has("armor_head"): eq["armor_head"] = ""
	if not eq.has("armor_body"): eq["armor_body"] = ""
	if not eq.has("accessory"): eq["accessory"] = ""
	# migrate legacy single armor slot
	if eq.has("armor"):
		var legacy_armor := str(eq.get("armor", ""))
		if legacy_armor != "":
			var la := _get_armor(legacy_armor)
			var ltype := str(la.get("type", "body")) if not la.is_empty() else "body"
			if ltype == "head" and str(eq.get("armor_head", "")) == "":
				eq["armor_head"] = legacy_armor
			elif str(eq.get("armor_body", "")) == "":
				eq["armor_body"] = legacy_armor
		eq.erase("armor")
	# keep weapon slot synced
	eq["weapon"] = str(investigator.get("equipped_weapon", "unarmed"))
	# validate armor slots
	for slot_key in ["armor_head", "armor_body"]:
		var aid := str(eq.get(slot_key, ""))
		if aid == "":
			continue
		var ad := _get_armor(aid)
		if ad.is_empty():
			eq[slot_key] = ""
			continue
		var atype := str(ad.get("type", "body"))
		if slot_key == "armor_head" and atype != "head":
			eq[slot_key] = ""
		elif slot_key == "armor_body" and atype not in ["body", "shield"]:
			eq[slot_key] = ""
	investigator["equipment"] = eq
	investigator["armors"] = ars
	# item slots
	if not investigator.has("items"):
		investigator["items"] = []
	if not investigator.has("max_item_slots"):
		investigator["max_item_slots"] = 12
	# warehouse
	if not investigator.has("warehouse"):
		investigator["warehouse"] = []
	if not (investigator.get("warehouse") is Array):
		investigator["warehouse"] = []
	var wh: Array = investigator.get("warehouse", [])
	if wh.size() > MAX_WAREHOUSE_SLOTS:
		wh = wh.slice(0, MAX_WAREHOUSE_SLOTS)
	investigator["warehouse"] = wh

	# 去重：關鍵/劇情道具只保留一份（修正舊存檔重複取得）
	var seen_keys: Array[String] = []
	for container_key in ["items", "warehouse"]:
		var arr: Array = investigator.get(container_key, [])
		var kept: Array = []
		for raw in arr:
			var iid := str(raw)
			var g := _get_gear(iid)
			var is_key := (not g.is_empty() and bool(g.get("key_item", false))) or _is_key_progress_item(iid)
			if is_key:
				if seen_keys.has(iid):
					continue
				seen_keys.append(iid)
			kept.append(iid)
		investigator[container_key] = kept
	if not investigator.has("interest_alloc"):
		investigator["interest_alloc"] = {}
	# Magic / MP
	var _mpm := _mp_max_from_pow(int(investigator.get("attrs", {}).get("POW", 50)))
	if not investigator.has("max_mp"):
		investigator["max_mp"] = _mpm
	if not investigator.has("mp"):
		investigator["mp"] = _mpm
	# keep max_mp in sync with POW if missing/stale
	if int(investigator.get("max_mp", 0)) != _mpm and not bool(investigator.get("creation_complete", false)) == false:
		# do not force during normal play except missing; handled by recalc flows
		pass
	if not investigator.has("mp_exhausted"):
		investigator["mp_exhausted"] = int(investigator.get("mp", 0)) <= 0
	if not investigator.has("shock_unconscious"):
		investigator["shock_unconscious"] = false
	if not investigator.has("known_spells"):
		investigator["known_spells"] = []
	if not investigator.has("spell_mastery"):
		investigator["spell_mastery"] = {}
	_sync_mp_exhaustion_state()

func _equipped_weapon() -> Dictionary:
	_ensure_weapon_state()
	return _get_weapon(str(investigator.get("equipped_weapon", "unarmed")))

func _weapon_display_name(weapon_id: String) -> String:
	var w := _get_weapon(weapon_id)
	if w.is_empty():
		return weapon_id
	return str(w.get("name", weapon_id))

func _weapon_range_yards(weapon: Dictionary, actor: Dictionary = {}) -> int:
	var r := str(weapon.get("base_range", "接觸")).strip_edges()
	if r == "接觸":
		return 1
	if r.find("STR") != -1:
		var a: Dictionary = actor if not actor.is_empty() else investigator
		var attrs: Dictionary = a.get("attrs", {})
		return maxi(1, int(floor(int(attrs.get("STR", 50)) / 5.0)))
	# take first number in string
	var digits := ""
	var found := false
	for ch in r:
		if ch >= "0" and ch <= "9":
			digits += ch
			found = true
		elif found:
			break
	if digits != "":
		return maxi(1, int(digits))
	return 1

func _damage_bonus(actor: Dictionary = {}) -> Dictionary:
	# 簡化 DB/Build：依 STR+SIZ
	var a: Dictionary = actor if not actor.is_empty() else investigator
	var attrs: Dictionary = a.get("attrs", {})
	var total := int(attrs.get("STR", 50)) + int(attrs.get("SIZ", 50))
	if total < 65:
		return {"dice": -2, "flat": 0, "text": "-2"}
	elif total < 85:
		return {"dice": -1, "flat": 0, "text": "-1"}
	elif total < 125:
		return {"dice": 0, "flat": 0, "text": "0"}
	elif total < 165:
		return {"dice": 0, "flat": 1, "text": "+1D4"}
	elif total < 205:
		return {"dice": 0, "flat": 2, "text": "+1D6"}
	return {"dice": 0, "flat": 3, "text": "+2D6"}

func _roll_damage_expr(expr: String, actor: Dictionary = {}) -> int:
	var s := expr.to_upper().replace(" ", "")
	var bonus := 0
	# handle +DB
	if s.find("+DB") != -1:
		s = s.replace("+DB", "")
		var db := _damage_bonus(actor)
		# simplified: -2/-1 as flat, +1D4 -> 1d4, +1D6 -> 1d6, +2D6 -> 2d6, 0 none
		var dbt := str(db.get("text", "0"))
		if dbt == "-2":
			bonus -= 2
		elif dbt == "-1":
			bonus -= 1
		elif dbt == "+1D4":
			bonus += rng.randi_range(1,4)
		elif dbt == "+1D6":
			bonus += rng.randi_range(1,6)
		elif dbt == "+2D6":
			bonus += rng.randi_range(1,6) + rng.randi_range(1,6)
	# handle +燃燒 as small extra
	if s.find("+燃燒") != -1:
		s = s.replace("+燃燒", "")
		bonus += rng.randi_range(1, 6)
	# range damage like 4D6/2D6/1D6 - take first for simplicity
	if s.find("/") != -1:
		s = s.split("/")[0]
	# flat bonus/penalty
	var sign := 1
	var base := s
	if "+" in s:
		var parts := s.split("+")
		base = parts[0]
		bonus += int(parts[1])
	elif "-" in s and s.find("-") > 0:
		var parts2 := s.split("-")
		base = parts2[0]
		bonus -= int(parts2[1])
	var n := 1
	var die := 6
	if "D" in base:
		var dp := base.split("D")
		n = maxi(1, int(dp[0])) if dp[0] != "" else 1
		die = maxi(2, int(dp[1])) if dp.size() > 1 and dp[1] != "" else 6
	else:
		return maxi(0, int(base) + bonus)
	var total := bonus
	for i in range(n):
		total += rng.randi_range(1, die)
	return maxi(0, total)

func _grant_random_weapon() -> Dictionary:
	# grant a random non-unarmed weapon not already owned if possible
	var pool: Array = []
	var owned: Array = []
	if not investigator.is_empty():
		_ensure_weapon_state()
		owned = investigator.get("weapons", [])
	for w in WEAPON_DATABASE:
		var wid := str(w.get("id", ""))
		if wid == "unarmed":
			continue
		if not owned.has(wid):
			pool.append(w)
	if pool.is_empty():
		for w in WEAPON_DATABASE:
			if str(w.get("id","")) != "unarmed":
				pool.append(w)
	if pool.is_empty():
		return {}
	var picked: Dictionary = pool[rng.randi_range(0, pool.size()-1)]
	var wid2 := str(picked.get("id",""))
	_ensure_weapon_state()
	var ws2: Array = investigator.get("weapons", [])
	if not ws2.has(wid2):
		ws2.append(wid2)
	investigator["weapons"] = ws2
	_log("[color=#90be6d]獲得武器：%s[/color]（技能：%s，傷害：%s）" % [str(picked.get("name","")), str(picked.get("skill","")), str(picked.get("damage",""))])
	return picked

func _maybe_grant_random_weapon(chance: float = 0.35) -> void:
	if investigator.is_empty():
		return
	if rng.randf() <= chance:
		_grant_random_weapon()

var rng := RandomNumberGenerator.new()
var move_sfx_player: AudioStreamPlayer
var move_sfx_remaining := 0
const SAVE_PATH := "user://coc_investigators.json"
const SUSPEND_SAVE_PATH := "user://coc_suspend.json"
const ACHIEVEMENTS_PATH := "user://coc_achievements.json"
const MAX_SLOTS := 50
const GRAVEYARD_MAX := 50
const ASYLUM_MAX := 50
const MAX_WAREHOUSE_SLOTS := 100

# UI
var title_label: Label
var status_label: Label
var hud_party_box: HBoxContainer = null
var log_box: RichTextLabel
var choices_box: VBoxContainer

# Combat map (50x50 yards, real distance)
const COMBAT_FIELD_YARDS := 50.0
const COMBAT_SCALE_BASE := 12.0
const COMBAT_TOKEN_RADIUS_YARDS := 1.2
const COMBAT_TOKEN_COLLISION_YARDS := 0.4
const COMBAT_MIN_ZOOM := 0.5
const COMBAT_MAX_ZOOM := 3.75

var combat_overlay: Control = null
var combat_field: Control = null
var _combat_tex_cache: Dictionary = {}
var combat_banner_label: Label = null
var combat_turn_portrait: TextureRect = null
var combat_sub_label: Label = null
var combat_order_box: VBoxContainer = null
var combat_combat_log: RichTextLabel = null
var combat_party_status_box: HBoxContainer = null
var combat_hint_label: Label = null
var _combat_hover_pos: Vector2 = Vector2(-1, -1)
var _combat_zoom: float = COMBAT_MAX_ZOOM
var _combat_pan: Vector2 = Vector2.ZERO
var _combat_dragging: bool = false
var _combat_drag_moved: bool = false
var _combat_drag_press_global: Vector2 = Vector2.ZERO
var _combat_drag_start_pan: Vector2 = Vector2.ZERO

var creation_panel: PanelContainer
var creation_action_bar: HBoxContainer
var creation_name: LineEdit
var creation_gender: OptionButton
var creation_occ: OptionButton
var creation_stats_box: VBoxContainer
var creation_skills_box: VBoxContainer
var creation_points_label: Label
var creation_info_label: Label
var start_game_btn: Button
var inspect_btn: Button
var weapon_btn: Button
var sheet_window: Window
var sheet_text: RichTextLabel
var sheet_tab_bar: HBoxContainer
var sheet_page: int = 0
var equip_window: Window
var equip_content: VBoxContainer
var equip_panel_tab: String = "player"
var warehouse_window: Window
var warehouse_content: VBoxContainer
var map_window: Window
var map_text: RichTextLabel
var map_panel: PanelContainer
var map_display: Control
var map_clip: Control
var location_panel: PanelContainer
var location_display: RichTextLabel
var _map_dragging := false
var _map_drag_origin := Vector2.ZERO
var _map_display_origin := Vector2.ZERO
var _map_pending_center: Variant = null
var main_v: VBoxContainer
var title_screen: Control
var title_menu_box: VBoxContainer
var title_sub_label: Label
var title_big_label: Label
var title_rule_sep: HSeparator
var doc_screen: Control
var doc_title_label: Label
var doc_body: RichTextLabel
var doc_back_button: Button
var doc_back_action: Callable = Callable()
var creation_screen: Control
var creation_actions_box: HBoxContainer
var intro_overlay: Control
var intro_bg: ColorRect
var intro_image: TextureRect
var intro_dialog_panel: PanelContainer
var intro_dialog_text: RichTextLabel
var intro_hint_label: Label
var intro_segments: Array = []
var intro_segment_index: int = 0
var intro_segments_quote_split: bool = false
var intro_image_index: int = 0
var intro_busy: bool = false
var intro_auto_timer: float = 0.0
var intro_finish_mode: String = ""
var intro_image_paths: Dictionary = {}
var intro_whiteout: ColorRect

# Game state
enum Phase { TITLE, CREATION, PLAY, END, SELECT_INV, SELECT_SCENARIO, SETTINGS, INTERLUDE, DOCS }
var phase: int = Phase.TITLE
var investigator: Dictionary = {}
var adjust_pool := 20
var current_event_index := 0
var event_queue: Array = []
var escaped := false
var current_event_id := ""
var selected_scenario_id := "ancient_shrine_dream"
var saved_investigators: Array = []
var graveyard_records: Array = []
var asylum_records: Array = []
var achievements_data: Dictionary = {"unlocked": {}}
var settings := {"show_rule_hints": true, "fast_text": false}
var companion: Dictionary = {} # primary/compat (selected companion)
var companions: Array = [] # max 3 companions
var companion_selected_index: int = 0
var combat_state: Dictionary = {}
var interlude_state: Dictionary = {}
var game_minutes: int = 480  # Day 1 08:00
var house_map_state: Dictionary = {}
var current_shop_location_id: String = ""

func _ready() -> void:
	rng.randomize()
	_load_saved_investigators()
	_load_achievements()
	_build_ui()
	_setup_move_sfx()
	_show_title()

func _setup_move_sfx() -> void:
	move_sfx_player = AudioStreamPlayer.new()
	move_sfx_player.name = "MoveSfxPlayer"
	add_child(move_sfx_player)
	var stream = load("res://assets/audio/footstep_move.mp3")
	if stream is AudioStream:
		move_sfx_player.stream = stream
	move_sfx_player.finished.connect(_on_move_sfx_finished)

func _play_move_sfx(times: int = 3) -> void:
	if move_sfx_player == null or move_sfx_player.stream == null:
		return
	move_sfx_remaining = maxi(0, times)
	if move_sfx_remaining <= 0:
		return
	move_sfx_remaining -= 1
	move_sfx_player.play()

func _on_move_sfx_finished() -> void:
	if move_sfx_remaining <= 0:
		return
	move_sfx_remaining -= 1
	if move_sfx_player != null:
		move_sfx_player.play()

func _process(delta: float) -> void:
	if intro_overlay == null or not intro_overlay.visible:
		intro_auto_timer = 0.0
		return
	if not Input.is_key_pressed(KEY_CTRL):
		intro_auto_timer = 0.0
		return
	intro_auto_timer += delta
	if intro_auto_timer >= 0.12:
		intro_auto_timer = 0.0
		_advance_intro_overlay()

func _scenario_list() -> Array:
	return [
		{
			"id": "ancient_shrine_dream",
			"name": "古社幽夢",
			"desc": "你在夢境中穿過一條幽暗的森林小徑，小徑的盡頭是一間老舊的日式神社，此時一個神祕的聲音在你腦海中響起。"
		},
		{
			"id": "fog_harbor_house",
			"name": "詭屋異夢",
			"desc": "一棟被濃霧包圍的廢棄舊屋。入口與窗戶被結界封鎖，調查異象、找到破除結界的方法，並在不死亡、不陷入瘋狂的情況下安全逃離。"
		},
		{
			"id": "tomb_robber_case",
			"name": "盜墓者的蹤跡",
			"desc": "你受委託追查盜墓賊，在濃霧籠罩的小鎮中調查線索。探索圖書館、醫院、酒吧、墓園等地點，揭開靜謐之家教團與墓穴異象的真相，並在理智與生命耗盡前安全離開。"
		},
		{
			"id": "fog_harbor_mystery",
			"name": "夜梟疑雲",
			"desc": "濃霧籠罩的夜梟鎮接連發生失蹤與怪異事件。你受託調查港口、燈塔、酒館等地點，揭開疑雲背後的真相，並在危險吞沒你之前安全離開。"
		},
		{
			"id": "whispers_fogport_drug",
			"name": "暗巷低語：靜謐之藥",
			"desc": "夜梟鎮接連出現記憶空白與夢囈患者。艾琳·卡特醫生委託你追查名為「蒼白之露」的非法藥物與一名可能與藥物有關的患者的下落，這一切或許與當地謎樣宗教團體的活動有關。"
		},
		{
			"id": "combat_test_range",
			"name": "戰鬥測試場",
			"desc": "測試用劇本：開場自帶 3 名隊友，可重複戰鬥，提供免費武器商/道具商與恢復場所。"
		}
	]

func _is_map_scenario(sid: String = "") -> bool:
	var id := sid
	if id == "":
		id = selected_scenario_id
	return id in ["fog_harbor_house", "tomb_robber_case", "fog_harbor_mystery", "ancient_shrine_dream", "whispers_fogport_drug", "combat_test_range"]

func _house_map_title() -> String:
	if selected_scenario_id == "tomb_robber_case":
		return "迷霧小鎮"
	if selected_scenario_id == "fog_harbor_mystery":
		return "夜梟鎮"
	if selected_scenario_id == "ancient_shrine_dream":
		return "幽林古社"
	if selected_scenario_id == "whispers_fogport_drug":
		return "夜梟鎮"
	if selected_scenario_id == "combat_test_range":
		return "測試場"
	return "舊屋"

func _house_map_total_events() -> int:
	var lm: Dictionary = house_map_state.get("landmarks", {})
	var total := 0
	for id in lm.keys():
		total += (lm[id].get("events", []) as Array).size()
	return total

func _house_map_escape_landmark() -> String:
	if selected_scenario_id == "tomb_robber_case":
		return "town_gate"
	if selected_scenario_id == "fog_harbor_mystery":
		return "harbor_pier"
	if selected_scenario_id == "ancient_shrine_dream":
		return "torii_gate"
	if selected_scenario_id == "whispers_fogport_drug":
		return ""
	if selected_scenario_id == "combat_test_range":
		return "test_entry"
	return "entrance_hall"

func _get_scenario() -> Dictionary:
	for s in _scenario_list():
		if str(s.get("id", "")) == selected_scenario_id:
			return s
	return _scenario_list()[0]

func _load_saved_investigators() -> void:
	saved_investigators = []
	graveyard_records = []
	asylum_records = []
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var text := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(text)
	if parsed is Array:
		saved_investigators = parsed
	elif parsed is Dictionary:
		if parsed.has("slots"):
			var slots = parsed.get("slots", [])
			if slots is Array:
				saved_investigators = slots
		var gy = parsed.get("graveyard", [])
		if gy is Array:
			graveyard_records = gy
		var ay = parsed.get("asylum", [])
		if ay is Array:
			asylum_records = ay
	# normalize size/cap
	if saved_investigators.size() > MAX_SLOTS:
		saved_investigators = saved_investigators.slice(0, MAX_SLOTS)
	for i in range(saved_investigators.size()):
		var it = saved_investigators[i]
		if it is Dictionary:
			_normalize_investigator_credit_rating(it as Dictionary)
			_normalize_legacy_skills(it as Dictionary)
			_normalize_investigator_finances(it as Dictionary)
			saved_investigators[i] = it
	if graveyard_records.size() > GRAVEYARD_MAX:
		graveyard_records = graveyard_records.slice(0, GRAVEYARD_MAX)
	if asylum_records.size() > ASYLUM_MAX:
		asylum_records = asylum_records.slice(0, ASYLUM_MAX)

func _save_saved_investigators() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	var data := {"slots": saved_investigators, "graveyard": graveyard_records, "asylum": asylum_records}
	f.store_string(JSON.stringify(data, "\t", false))
	f.close()

func _build_fate_record(fate: String, reason_text: String) -> Dictionary:
	var rec: Dictionary = investigator.duplicate(true) if not investigator.is_empty() else {}
	rec["fate"] = fate
	rec["fate_reason"] = reason_text
	rec["fate_scenario_id"] = selected_scenario_id
	rec["fate_scenario_name"] = str(_get_scenario().get("name", ""))
	rec["fate_game_minutes"] = game_minutes
	rec["fate_time_text"] = _format_game_time()
	return rec

func _record_investigator_fate(fate: String, reason_text: String) -> void:
	if investigator.is_empty():
		return
	var rec := _build_fate_record(fate, reason_text)
	var sid := str(investigator.get("save_id", ""))
	# remove from active saved investigators (move, not copy)
	if sid != "":
		var kept: Array = []
		for it in saved_investigators:
			if it is Dictionary and str(it.get("save_id", "")) == sid:
				continue
			kept.append(it)
		saved_investigators = kept
	# add to target archive
	if fate == "dead":
		graveyard_records.insert(0, rec)
		if graveyard_records.size() > GRAVEYARD_MAX:
			graveyard_records = graveyard_records.slice(0, GRAVEYARD_MAX)
	elif fate == "insane":
		asylum_records.insert(0, rec)
		if asylum_records.size() > ASYLUM_MAX:
			asylum_records = asylum_records.slice(0, ASYLUM_MAX)
	else:
		return
	_save_saved_investigators()

func _delete_current_investigator_save() -> void:
	if investigator.is_empty():
		return
	var sid := str(investigator.get("save_id", ""))
	if sid == "":
		_log("[color=#f4a261]此調查員沒有已儲存的存檔，無需刪除。[/color]")
		return
	var before := saved_investigators.size()
	var kept: Array = []
	for it in saved_investigators:
		if it is Dictionary and str(it.get("save_id","")) == sid:
			continue
		kept.append(it)
	saved_investigators = kept
	if saved_investigators.size() != before:
		_save_saved_investigators()
		_log("[color=#f4a261]該調查員存檔已刪除（save_id: %s）。[/color]" % sid)
	else:
		_log("[color=#f4a261]找不到對應的調查員存檔（save_id: %s），可能已被刪除。[/color]" % sid)

# --- 成就系統 ---
func _achievement_defs() -> Array:
	return [
		{
			"id": "fog_house_cult_intel",
			"name": "拼湊神祕教團情報",
			"desc": "在《詭屋異夢》中拼湊出神祕教團的情報。",
			"scenario": "fog_harbor_house"
		},
		{
			"id": "ancient_shrine_all_relics",
			"name": "神社記憶歸還",
			"desc": "在《古社幽夢》中收集全部 8 件神社信物，喚醒神社記憶。",
			"scenario": "ancient_shrine_dream"
		},
		{
			"id": "whispers_fogport_drug_ritual_stopped",
			"name": "黎明前的阻止",
			"desc": "在《暗巷低語：靜謐之藥》中阻止靜謐之家的滿月儀式，阻止蒼白之露吞沒夜梟鎮。",
			"scenario": "whispers_fogport_drug"
		},
		{
			"id": "first_character_death",
			"name": "第一位犧牲者",
			"desc": "第一次有調查員死亡。",
			"scenario": ""
		},
		{
			"id": "first_san_zero_insanity",
			"name": "Why so serious?",
			"desc": "第一次有調查員 SAN 歸零陷入瘋狂。",
			"scenario": ""
		}
	]

func _load_achievements() -> void:
	achievements_data = {"unlocked": {}}
	if not FileAccess.file_exists(ACHIEVEMENTS_PATH):
		return
	var f := FileAccess.open(ACHIEVEMENTS_PATH, FileAccess.READ)
	if f == null:
		return
	var text := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(text)
	if parsed is Dictionary:
		achievements_data = parsed
	if not achievements_data.has("unlocked") or not (achievements_data.get("unlocked") is Dictionary):
		achievements_data["unlocked"] = {}

func _save_achievements() -> void:
	var f := FileAccess.open(ACHIEVEMENTS_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(achievements_data, "\t", false))
	f.close()

func _is_achievement_unlocked(ach_id: String) -> bool:
	var unlocked: Dictionary = achievements_data.get("unlocked", {})
	return unlocked.has(ach_id)

func _unlock_achievement(ach_id: String, context: String = "") -> bool:
	if ach_id == "":
		return false
	if _is_achievement_unlocked(ach_id):
		return false
	var defn: Dictionary = {}
	for d in _achievement_defs():
		if str(d.get("id","")) == ach_id:
			defn = d
			break
	if defn.is_empty():
		return false
	var unlocked: Dictionary = achievements_data.get("unlocked", {})
	unlocked[ach_id] = {
		"id": ach_id,
		"name": str(defn.get("name", ach_id)),
		"unlocked_at": Time.get_datetime_string_from_system(),
		"context": context
	}
	achievements_data["unlocked"] = unlocked
	_save_achievements()
	_log("[b][color=#f4d35e]成就解鎖：%s[/color][/b] - %s" % [str(defn.get("name", ach_id)), str(defn.get("desc", ""))])
	return true

func _show_achievements() -> void:
	phase = Phase.TITLE
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	status_label.text = "成就"
	_clear_title_menu()
	_add_title_menu_label("成就", 28, Color("#e8dcc0"))
	var defs: Array = _achievement_defs()
	var unlocked: Dictionary = achievements_data.get("unlocked", {})
	var unlocked_count := 0
	for d in defs:
		if unlocked.has(str(d.get("id",""))):
			unlocked_count += 1
	_add_title_menu_label("已解鎖 %d / %d" % [unlocked_count, defs.size()], 15, Color("#9fb3c8"))
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	title_menu_box.add_child(spacer)
	for d in defs:
		var aid := str(d.get("id",""))
		var aname := str(d.get("name",""))
		var adesc := str(d.get("desc",""))
		var is_unlocked := unlocked.has(aid)
		var status_txt := "已解鎖" if is_unlocked else "未解鎖"
		var color := Color("#90be6d") if is_unlocked else Color("#adb5bd")
		_add_title_menu_label("%s %s" % ["[✓]" if is_unlocked else "[ ]", aname], 18, Color("#f4d35e") if is_unlocked else Color("#dce6ef"))
		_add_title_menu_label("%s" % adesc, 14, Color("#c8d6d8"))
		var when_txt := status_txt
		if is_unlocked:
			var u: Dictionary = unlocked.get(aid, {})
			when_txt = "已解鎖：%s" % str(u.get("unlocked_at", ""))
		_add_title_menu_label(when_txt, 13, color)
		var sep := Control.new()
		sep.custom_minimum_size = Vector2(0, 4)
		title_menu_box.add_child(sep)
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

# --- 暫停/繼續調查 ---
func _has_suspended_run() -> bool:
	return FileAccess.file_exists(SUSPEND_SAVE_PATH)

func _save_suspended_run() -> void:
	var hms := house_map_state.duplicate(true)
	if hms.has("landmarks"):
		hms.erase("landmarks") # Callables not serializable; reconstructed on resume
	var data := {
		"version": 1,
		"selected_scenario_id": selected_scenario_id,
		"phase": phase,
		"investigator": investigator,
		"companion": companion,
		"companions": companions,
		"companion_selected_index": companion_selected_index,
		"current_event_index": current_event_index,
		"event_queue": event_queue,
		"escaped": escaped,
		"current_event_id": current_event_id,
		"game_minutes": game_minutes,
		"house_map_state": hms,
		"combat_state": combat_state,
		"interlude_state": interlude_state
	}
	var f := FileAccess.open(SUSPEND_SAVE_PATH, FileAccess.WRITE)
	if f == null:
		_log("[color=#f4a261]暫存失敗：無法寫入存檔。[/color]")
		return
	f.store_string(JSON.stringify(data, "\t", false))
	f.close()
	_log("[color=#90be6d]已暫停調查並儲存目前進度。[/color]")

func _clear_suspended_run() -> void:
	if FileAccess.file_exists(SUSPEND_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SUSPEND_SAVE_PATH))

func _load_suspended_run() -> Dictionary:
	if not FileAccess.file_exists(SUSPEND_SAVE_PATH):
		return {}
	var f := FileAccess.open(SUSPEND_SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var txt := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		return parsed
	return {}

func _suspend_investigation() -> void:
	if bool(combat_state.get("active", false)):
		_log("[color=#f4a261]戰鬥中無法暫停調查，請先結束戰鬥。[/color]")
		return
	_save_suspended_run()
	# return to title without clearing investigator data in memory beyond title reset; title will rebuild UI
	_show_title()

func _resume_suspended_run() -> void:
	var data := _load_suspended_run()
	if data.is_empty():
		_log("[color=#f4a261]找不到暫存的調查進度。[/color]")
		_show_title()
		return
	selected_scenario_id = str(data.get("selected_scenario_id", selected_scenario_id))
	investigator = data.get("investigator", {})
	companion = data.get("companion", {})
	companions = data.get("companions", [])
	companion_selected_index = int(data.get("companion_selected_index", 0))
	if companions.is_empty() and not companion.is_empty():
		companions = [companion]
		companion_selected_index = 0
	_sync_primary_companion()
	current_event_index = int(data.get("current_event_index", 0))
	event_queue = data.get("event_queue", [])
	escaped = bool(data.get("escaped", false))
	current_event_id = str(data.get("current_event_id", ""))
	game_minutes = int(data.get("game_minutes", 480))
	house_map_state = data.get("house_map_state", {})
	combat_state = data.get("combat_state", {})
	interlude_state = data.get("interlude_state", {})
	var saved_phase := int(data.get("phase", Phase.PLAY))
	# restore UI state
	main_v.visible = true
	title_screen.visible = false
	creation_screen.visible = false
	creation_panel.visible = false
	_ensure_inventory_state()
	# reconstruct non-serializable runtime data
	if _is_map_scenario() and not house_map_state.is_empty():
		if selected_scenario_id == "tomb_robber_case":
			house_map_state["landmarks"] = _tomb_town_landmarks()
		elif selected_scenario_id == "fog_harbor_mystery":
			house_map_state["landmarks"] = _fog_harbor_mystery_landmarks()
		elif selected_scenario_id == "ancient_shrine_dream":
			house_map_state["landmarks"] = _ancient_shrine_dream_landmarks()
		elif selected_scenario_id == "whispers_fogport_drug":
			house_map_state["landmarks"] = _whispers_fogport_drug_landmarks()
		elif selected_scenario_id == "combat_test_range":
			house_map_state["landmarks"] = _combat_test_range_landmarks()
		else:
			house_map_state["landmarks"] = _fog_house_landmarks()
		if not house_map_state.has("triggered"):
			house_map_state["triggered"] = {}
	_update_status()
	_clear_suspended_run()
	log_box.clear()
	_log("[b]已繼續調查[/b]\n已載入暫存進度。")
	if saved_phase == Phase.INTERLUDE:
		phase = Phase.INTERLUDE
		_show_interlude_menu()
		return
	phase = Phase.PLAY
	if bool(combat_state.get("active", false)):
		# safety: don't resume mid-combat; drop to map or next event
		combat_state.clear()
	if _is_map_scenario() and not house_map_state.is_empty():
		_show_house_map()
	else:
		# Resume event flow
		if event_queue.is_empty():
			_build_event_queue()
		current_event_index = clampi(current_event_index, 0, maxi(0, event_queue.size() - 1))
		_next_event()

# --- 幕間系統 ---
func _enter_interlude() -> void:
	main_v.visible = true
	title_screen.visible = false
	creation_screen.visible = false
	phase = Phase.INTERLUDE
	interlude_state = {
		"skill_improved": false,
		"mastery_checked": false,
		"pow_checked": false,
		"recovery_done": false,
		"training_done": false,
		"finalized": false
	}
	_log("[b]=== 幕間階段 ===[/b]\n劇本完成。你可以在幕間進行技能成長、屬性檢查、恢復與訓練，最後結束幕間並儲存調查員。")
	_show_interlude_menu()

func _show_interlude_menu() -> void:
	if phase != Phase.INTERLUDE:
		return
	main_v.visible = true
	title_screen.visible = false
	creation_screen.visible = false
	_clear_choices()
	_update_status()
	_log("[b]幕間選項[/b]\n請選擇要執行的幕間行動。")
	_add_choice("技能成長檢定" + ("（已完成）" if interlude_state.get("skill_improved", false) else ""), _interlude_skill_improvements, bool(interlude_state.get("skill_improved", false)))
	_add_choice("精通獎勵檢查（90%+）" + ("（已完成）" if interlude_state.get("mastery_checked", false) else ""), _interlude_mastery_reward, bool(interlude_state.get("mastery_checked", false)))
	_add_choice("意志（POW）成長檢定" + ("（已完成）" if interlude_state.get("pow_checked", false) else ""), _interlude_pow_growth, bool(interlude_state.get("pow_checked", false)))
	_add_choice("恢復/治療（HP/SAN/瘋狂狀態）" + ("（已完成）" if interlude_state.get("recovery_done", false) else ""), _interlude_recovery, bool(interlude_state.get("recovery_done", false)))
	_add_choice("學習與訓練" + ("（已完成）" if interlude_state.get("training_done", false) else ""), _interlude_training, bool(interlude_state.get("training_done", false)))
	_add_choice("結束幕間並儲存調查員", _interlude_finalize)

func _interlude_skill_improvements() -> void:
	if interlude_state.get("skill_improved", false):
		_show_interlude_menu()
		return
	_run_skill_improvements()
	interlude_state["skill_improved"] = true
	_show_interlude_menu()

func _interlude_mastery_reward() -> void:
	if interlude_state.get("mastery_checked", false):
		_show_interlude_menu()
		return
	var skills: Dictionary = investigator.get("skills", {})
	var rewarded: Array = investigator.get("mastery_rewarded_skills", [])
	var gained_any := false
	var lines: Array[String] = ["[b]精通獎勵檢查[/b]"]
	for k in skills.keys():
		var sk := str(k)
		if sk == "神祕學見聞":
			continue
		var val := int(skills.get(sk, 0))
		if val >= 90 and not rewarded.has(sk):
			var gain := rng.randi_range(1,6) + rng.randi_range(1,6)
			var san_before := int(investigator.get("san", 0))
			var max_san := int(investigator.get("max_san", 0))
			# 簡化：不能超過 99-神祕學見聞；此專案無神祕學見聞技能時以 max_san/99 限制
			var cm := int(skills.get("神祕學見聞", 0))
			var san_cap := mini(99 - cm, 99)
			var new_san := mini(san_cap, san_before + gain)
			investigator["san"] = new_san
			rewarded.append(sk)
			gained_any = true
			lines.append("%s 達到 %d%%，獲得理智獎勵 +%d（SAN %d -> %d，上限 %d）。" % [sk, val, new_san - san_before, san_before, new_san, san_cap])
	investigator["mastery_rewarded_skills"] = rewarded
	if not gained_any:
		lines.append("沒有新達到 90%% 的技能，或已領取過精通獎勵。")
	_log("\n".join(lines))
	interlude_state["mastery_checked"] = true
	_update_status()
	_show_interlude_menu()

func _interlude_pow_growth() -> void:
	if interlude_state.get("pow_checked", false):
		_show_interlude_menu()
		return
	_clear_choices()
	var attrs: Dictionary = investigator.get("attrs", {})
	var pow := int(attrs.get("POW", 50))
	var eligible := bool(investigator.get("pow_growth_eligible", false))
	var ach_text := ""
	var rule_text := "POW 成長作為特殊成就獎勵；不同劇本有不同的成就條件與獎勵，請以本劇本條件為準。"
	if selected_scenario_id == "fog_harbor_house":
		var unlocked := _fog_house_cult_intel_unlocked()
		ach_text = "\n[b]舊屋劇本特殊成就[/b]：拼湊神祕教團情報（%s）\n%s" % ["已達成，可獲得 POW 成長獎勵" if unlocked else "尚未達成", _fog_house_cult_clue_progress_text()]
		rule_text = "達成《詭屋異夢》特殊成就「拼湊神祕教團情報」後，可在幕間獲得一次 POW 成長檢定。"
		if unlocked:
			eligible = true
			investigator["pow_growth_eligible"] = true
	elif selected_scenario_id == "ancient_shrine_dream":
		var shrine_unlocked := bool(investigator.get("ancient_shrine_all_relics_unlocked", false)) or _is_achievement_unlocked("ancient_shrine_all_relics")
		var turned_in := _ancient_shrine_relic_turned_in_count() if not house_map_state.is_empty() else int(investigator.get("ancient_shrine_relics_turned_in_count_cache", 0))
		var total_relics := 8
		ach_text = "\n[b]古社幽夢劇本特殊成就[/b]：神社記憶歸還（%s）\n已交付信物：%d/%d（需交付全部信物）" % ["已達成，可獲得 POW 成長獎勵" if shrine_unlocked else "尚未達成", turned_in, total_relics]
		rule_text = "達成《古社幽夢》特殊成就「神社記憶歸還」（交付全部 8 件神社信物）後，可在幕間獲得一次 POW 成長檢定。"
		if shrine_unlocked:
			eligible = true
			investigator["pow_growth_eligible"] = true
	elif selected_scenario_id == "whispers_fogport_drug":
		var wf_unlocked := bool(investigator.get("whispers_fogport_drug_ritual_stopped_unlocked", false)) or _is_achievement_unlocked("whispers_fogport_drug_ritual_stopped")
		ach_text = "\n[b]暗巷低語劇本特殊成就[/b]：黎明前的阻止（%s）\n條件：在滿月儀式前阻止靜謐之家的儀式。" % ["已達成，可獲得 POW 成長獎勵" if wf_unlocked else "尚未達成"]
		rule_text = "達成《暗巷低語：靜謐之藥》特殊成就「黎明前的阻止」後，可在幕間獲得一次 POW 成長檢定。"
		if wf_unlocked:
			eligible = true
			investigator["pow_growth_eligible"] = true
	var elig_text := "符合資格" if eligible else "尚未符合（需達成該劇本特殊成就或符合條件）"
	_log("[b]意志（POW）成長檢定[/b]\n[b]規則[/b]：POW 成長作為特殊成就獎勵。%s%s\n\n[b]檢定方式[/b]：擲 1D100 與目前 POW 比較。擲骰結果 > POW，或擲出 96-100 必定成功。\n[b]成長幅度[/b]：成功時 POW 永久 +1D10（上限 99）。\n[b]連動影響[/b]：MP 上限 = POW/5；理智上限仍受 99-神祕學見聞 限制；當前 SAN 不會自動補滿。\n\n目前 POW：%d｜資格：%s" % [rule_text, ach_text, pow, elig_text])
	if eligible:
		_add_choice("進行 POW 成長檢定（成就獎勵）", func():
			_interlude_pow_growth_roll()
		)
	elif selected_scenario_id in ["fog_harbor_house", "ancient_shrine_dream", "whispers_fogport_drug"]:
		_add_choice("尚未達成此劇本特殊成就（無法進行 POW 成長）", func(): _show_interlude_menu(), true)
	else:
		_add_choice("我確認符合條件，進行 POW 成長檢定", func():
			investigator["pow_growth_eligible"] = true
			_interlude_pow_growth_roll()
		)
	_add_choice("略過", func():
		interlude_state["pow_checked"] = true
		_show_interlude_menu()
	)

func _interlude_pow_growth_roll() -> void:
	var attrs: Dictionary = investigator.get("attrs", {})
	var pow := int(attrs.get("POW", 50))
	var roll := _roll_d100()
	var success := (roll > pow) or (roll >= 96)
	if success:
		var gain := rng.randi_range(1, 10)
		var new_pow := mini(99, pow + gain)
		var old_mp_max := int(investigator.get("max_mp", _mp_max_from_pow(pow)))
		var new_mp_max := int(floor(float(new_pow) / 5.0))
		var mp_before := int(investigator.get("mp", 0))
		var hp := int(investigator.get("hp", 1))
		var san := int(investigator.get("san", 0))
		attrs["POW"] = new_pow
		investigator["attrs"] = attrs
		_derive_stats()
		# keep current HP/SAN (do not auto refill SAN); clamp to new caps
		investigator["hp"] = clampi(hp, 0, int(investigator.get("max_hp", 1)))
		investigator["san"] = clampi(san, 0, int(investigator.get("max_san", 0)))
		# POW/MP: max increases with POW; preserve current MP and add gained capacity (not full refill)
		var mp_gain_cap := maxi(0, new_mp_max - old_mp_max)
		investigator["max_mp"] = new_mp_max
		investigator["mp"] = mini(new_mp_max, mp_before + mp_gain_cap)
		_sync_mp_exhaustion_state()
		var san_cap := _san_cap()
		_log("POW 成長檢定：擲出 %d / 目前 POW %d → [b]成功[/b]%s" % [roll, pow, "（96-100 自動成功）" if roll >= 96 and roll <= pow else ""])
		_log("POW 永久提升：%d -> %d（+%d，上限 99）。MP 上限：%d -> %d（目前 MP %d/%d）。理智上限：%d（99-神祕學見聞=%d，當前 SAN %d 不自動補滿）。" % [pow, new_pow, new_pow-pow, old_mp_max, new_mp_max, int(investigator.get("mp",0)), int(investigator.get("max_mp",new_mp_max)), int(investigator.get("max_san",0)), san_cap, int(investigator.get("san",0))])
	else:
		_log("POW 成長檢定：擲出 %d / 目前 POW %d → [b]失敗[/b]。POW 未成長。" % [roll, pow])
	interlude_state["pow_checked"] = true
	investigator["pow_growth_eligible"] = false
	_update_status()
	_show_interlude_menu()

func _interlude_recovery() -> void:
	if interlude_state.get("recovery_done", false):
		_show_interlude_menu()
		return
	_clear_choices()
	var has_mw := bool(investigator.get("major_wound", false))
	if has_mw:
		_log("[b]恢復與治療[/b]
你有「重傷」標記，無法進行每日自然回血。改為每週進行一次體質（CON）檢定來緩慢養傷；極限成功可解除重傷標記。")
	else:
		_log("[b]恢復與治療[/b]
可進行心理治療/休養與自然恢復（簡化）：HP 自然恢復 1D3；可嘗試 SAN 恢復檢定。")
	_add_choice("進行恢復", func():
		var hp_before := int(investigator.get("hp", 0))
		var max_hp := int(investigator.get("max_hp", 0))
		if bool(investigator.get("major_wound", false)):
			var con_val := int(investigator.get("attrs", {}).get("CON", 50))
			var roll_c := _roll_d100()
			var extreme := roll_c <= maxi(1, int(floor(float(con_val) / 5.0)))
			var success_c := roll_c <= clampi(con_val, 1, 99)
			if extreme:
				var gain_e := 2
				investigator["hp"] = mini(max_hp, hp_before + gain_e)
				investigator["major_wound"] = false
				_log("重傷每週養傷 CON 檢定：擲出 %d / 目標 %d → [b]極限成功[/b]。HP +%d，重傷標記解除（HP %d/%d）。" % [roll_c, clampi(con_val,1,99), gain_e, int(investigator.get("hp",0)), max_hp])
			elif success_c:
				investigator["hp"] = mini(max_hp, hp_before + 1)
				_log("重傷每週養傷 CON 檢定：擲出 %d / 目標 %d → 成功。HP +1（HP %d/%d）。" % [roll_c, clampi(con_val,1,99), int(investigator.get("hp",0)), max_hp])
			else:
				_log("重傷每週養傷 CON 檢定：擲出 %d / 目標 %d → 失敗。HP 未恢復（HP %d/%d）。" % [roll_c, clampi(con_val,1,99), int(investigator.get("hp",0)), max_hp])
		else:
			var hp_gain := rng.randi_range(1,3)
			investigator["hp"] = mini(max_hp, hp_before + hp_gain)
			_log("自然恢復 HP：%d -> %d（+%d）。" % [hp_before, int(investigator.get("hp",0)), int(investigator.get("hp",0))-hp_before])
		_check_major_wound_recovery()
		# SAN recovery attempt (simplified)
		var san_before := int(investigator.get("san", 0))
		var max_san := int(investigator.get("max_san", 99))
		var roll := _roll_d100()
		if roll <= 60:
			var san_gain := rng.randi_range(1,3)
			var cap := mini(max_san, 99 - int(investigator.get("skills",{}).get("神祕學見聞",0)))
			investigator["san"] = mini(cap, san_before + san_gain)
			_log("心理休養 SAN：%d -> %d（擲 %d 成功，+%d）。" % [san_before, int(investigator.get("san",0)), roll, int(investigator.get("san",0))-san_before])
		elif roll == 100:
			investigator["san"] = maxi(0, san_before - 1)
			_log("心理休養 SAN：%d -> %d（擲 %d 大失敗，-1）。" % [san_before, int(investigator.get("san",0)), roll])
		else:
			_log("心理休養 SAN 未變化（擲 %d）。" % roll)
		_log("不定性瘋狂/暫時狀態已在幕間結束時移除（本簡化版）。")
		interlude_state["recovery_done"] = true
		_update_status()
		_show_interlude_menu()
	)
	_add_choice("略過", func():
		interlude_state["recovery_done"] = true
		_show_interlude_menu()
	)

func _interlude_training() -> void:
	if interlude_state.get("training_done", false):
		_show_interlude_menu()
		return
	_clear_choices()
	_log("[b]學習與訓練[/b]\n選擇一項技能進行幕間訓練（簡化）：該技能 +1D6，上限 90。")
	var choices := ["偵查","聆聽","圖書館使用","急救","格鬥(鬥毆)","射擊(手槍)","潛行","心理學"]
	for sk in choices:
		var cur := _skill_value(sk)
		_add_choice("%s（目前 %d）" % [sk, cur], func(skill=sk): _apply_training(skill), cur >= 90)
	_add_choice("略過", func():
		interlude_state["training_done"] = true
		_show_interlude_menu()
	)

func _apply_training(skill: String) -> void:
	var skills: Dictionary = investigator.get("skills", {})
	var cur := int(skills.get(skill, _skill_value(skill)))
	var gain := rng.randi_range(1,6)
	var nv := mini(90, cur + gain)
	skills[skill] = nv
	investigator["skills"] = skills
	_log("訓練 %s：%d -> %d（+%d）。" % [skill, cur, nv, nv-cur])
	interlude_state["training_done"] = true
	_show_interlude_menu()

func _interlude_finalize() -> void:
	if interlude_state.get("finalized", false):
		return
	# ensure skill improvements done? not forced, but better to allow; we'll just finalize
	interlude_state["finalized"] = true
	phase = Phase.END
	_save_completed_investigator()
	_update_status()
	_log("[b]幕間結束[/b]\n調查員狀態已儲存。")
	_clear_choices()
	_add_choice("回到標題畫面", _show_title)

func _run_skill_improvements() -> void:
	var marks: Dictionary = investigator.get("skill_marks", {})
	if marks.is_empty():
		_log("[b]技能成長檢定[/b]\n本次調查沒有可成長的技能標記。")
		return
	var skills: Dictionary = investigator.get("skills", {})
	var lines: Array[String] = ["[b]技能成長檢定[/b]"]
	var keys := marks.keys()
	keys.sort()
	for k in keys:
		var sk := str(k)
		if not skills.has(sk):
			continue
		var cur := int(skills.get(sk, 0))
		var roll := _roll_d100()
		# 簡化 神祕學調查 風格：擲 1D100，大於目前技能值則成長 1D10（上限 99）
		if roll > cur:
			var gain := rng.randi_range(1, 10)
			var newv := mini(99, cur + gain)
			skills[sk] = newv
			lines.append("%s：%d → %d（擲 %d，成長 +%d）" % [sk, cur, newv, roll, newv - cur])
		else:
			lines.append("%s：%d（擲 %d，未成長）" % [sk, cur, roll])
	investigator["skills"] = skills
	investigator["skill_marks"] = {}
	_log("\n".join(lines))

func _save_completed_investigator() -> void:
	if investigator.is_empty():
		return
	var entry := investigator.duplicate(true)
	entry["completed"] = true
	entry["completed_scenario"] = selected_scenario_id
	entry["completed_scenario_name"] = str(_get_scenario().get("name", ""))
	entry["saved_at"] = Time.get_datetime_string_from_system()
	# update existing by name+occupation+attrs hash-like key? simple: by id
	var id := str(entry.get("save_id", ""))
	if id == "":
		id = "inv_%d_%d" % [Time.get_unix_time_from_system(), rng.randi_range(1000,9999)]
		entry["save_id"] = id
	var replaced := false
	for i in range(saved_investigators.size()):
		var it = saved_investigators[i]
		if it is Dictionary and str(it.get("save_id", "")) == id:
			saved_investigators[i] = entry
			replaced = true
			break
	if not replaced:
		if saved_investigators.size() < MAX_SLOTS:
			saved_investigators.append(entry)
		else:
			# replace oldest completed? simplest: refuse save and inform
			_log("[color=#f4a261]角色欄位已滿（%d/%d），無法自動儲存。請在「選擇已有的調查員」刪除後再完成劇本。[/color]" % [MAX_SLOTS, MAX_SLOTS])
			return
	_save_saved_investigators()
	_log("[color=#90be6d]調查員已儲存到角色欄位（%d/%d）。[/color]" % [saved_investigators.size(), MAX_SLOTS])

# --- UI Theme Helpers ---
const UI_BG := Color("#0b1016")
const UI_BG_DEEP := Color("#080c11")
const UI_PANEL_BG := Color("#121922")
const UI_PANEL_BG_ALT := Color("#161f2b")
const UI_PANEL_BORDER := Color("#3f566d")
const UI_PANEL_BORDER_SOFT := Color("#2d4053")
const UI_ACCENT_GOLD := Color("#e8dcc0")
const UI_ACCENT_GOLD_DIM := Color("#cdbf9f")
const UI_TEXT := Color("#dce6ef")
const UI_TEXT_DIM := Color("#9fb3c8")
const UI_TEXT_MUTED := Color("#7f93a6")
const UI_SUCCESS := Color("#90be6d")
const UI_WARNING := Color("#f4a261")
const UI_DANGER := Color("#e76f51")
const UI_INFO := Color("#8ecae6")

func _panel_style(bg: Color = Color("#171d24"), border: Color = Color("#3a4a5a"), radius: int = 10, border_w: int = 1, shadow: bool = true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(10)
	if shadow:
		sb.shadow_color = Color(0, 0, 0, 0.28)
		sb.shadow_size = 6
		sb.shadow_offset = Vector2(0, 2)
	return sb

func _style_button(btn: Button, accent: Color = Color("#3d6a8f")) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(accent.r, accent.g, accent.b, 0.22)
	normal.border_color = Color(accent.r * 0.85 + 0.15, accent.g * 0.85 + 0.15, accent.b * 0.85 + 0.15, 0.72)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(8)
	normal.content_margin_left = 12
	normal.content_margin_right = 12
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(accent.r, accent.g, accent.b, 0.40)
	hover.border_color = Color(accent.r, accent.g, accent.b, 0.98)
	hover.shadow_color = Color(accent.r, accent.g, accent.b, 0.18)
	hover.shadow_size = 4
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(accent.r, accent.g, accent.b, 0.58)
	pressed.border_color = Color(accent.r, accent.g, accent.b, 1.0)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.16, 0.19, 0.23, 0.45)
	disabled.border_color = Color(0.32, 0.36, 0.42, 0.45)
	var focus := hover.duplicate() as StyleBoxFlat
	focus.border_color = Color(UI_ACCENT_GOLD.r, UI_ACCENT_GOLD.g, UI_ACCENT_GOLD.b, 0.85)
	focus.set_border_width_all(1)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_stylebox_override("focus", focus)
	btn.add_theme_color_override("font_color", Color("#eef3f7"))
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#ffffff"))
	btn.add_theme_color_override("font_disabled_color", Color("#8a939c"))
	btn.add_theme_color_override("font_focus_color", Color("#ffffff"))

func _style_section_title(lbl: Label, font_size: int = 15) -> void:
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", UI_ACCENT_GOLD)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

func _make_section_header(text: String, font_size: int = 15) -> Label:
	var lbl := Label.new()
	lbl.text = text
	_style_section_title(lbl, font_size)
	return lbl

func _wire_window_right_click_close(w: Window) -> void:
	if w == null:
		return
	w.window_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
				w.hide()
	)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = UI_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var bg_accent := ColorRect.new()
	bg_accent.color = Color(0.22, 0.32, 0.44, 0.06)
	bg_accent.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg_accent)

	var root := MarginContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", 18)
	root.add_theme_constant_override("margin_right", 18)
	root.add_theme_constant_override("margin_top", 14)
	root.add_theme_constant_override("margin_bottom", 14)
	add_child(root)

	main_v = VBoxContainer.new()
	main_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_v.add_theme_constant_override("separation", 12)
	root.add_child(main_v)

	# Full-screen overlays
	title_screen = PanelContainer.new()
	title_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_screen.visible = false
	var title_bg_sb := StyleBoxFlat.new()
	title_bg_sb.bg_color = UI_BG_DEEP
	title_screen.add_theme_stylebox_override("panel", title_bg_sb)
	root.add_child(title_screen)

	var title_center := CenterContainer.new()
	title_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_screen.add_child(title_center)

	var title_frame := PanelContainer.new()
	title_frame.custom_minimum_size = Vector2(640, 0)
	title_frame.add_theme_stylebox_override("panel", _panel_style(Color(0.09, 0.12, 0.17, 0.96), Color(0.52, 0.45, 0.30, 0.55), 14, 1, true))
	title_center.add_child(title_frame)

	var title_frame_margin := MarginContainer.new()
	title_frame_margin.add_theme_constant_override("margin_left", 36)
	title_frame_margin.add_theme_constant_override("margin_right", 36)
	title_frame_margin.add_theme_constant_override("margin_top", 30)
	title_frame_margin.add_theme_constant_override("margin_bottom", 30)
	title_frame.add_child(title_frame_margin)

	var title_vb := VBoxContainer.new()
	title_vb.custom_minimum_size = Vector2(560, 0)
	title_vb.add_theme_constant_override("separation", 14)
	title_frame_margin.add_child(title_vb)

	title_big_label = Label.new()
	title_big_label.text = "幻想事件簿"
	title_big_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_big_label.add_theme_font_size_override("font_size", 52)
	title_big_label.add_theme_color_override("font_color", UI_ACCENT_GOLD)
	title_vb.add_child(title_big_label)

	title_rule_sep = HSeparator.new()
	title_rule_sep.modulate = Color(0.75, 0.66, 0.48, 0.45)
	title_vb.add_child(title_rule_sep)

	title_sub_label = Label.new()
	title_sub_label.text = ""
	title_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_sub_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_sub_label.add_theme_font_size_override("font_size", 17)
	title_sub_label.add_theme_color_override("font_color", UI_TEXT_DIM)
	title_vb.add_child(title_sub_label)

	var title_menu_scroll := ScrollContainer.new()
	title_menu_scroll.custom_minimum_size = Vector2(0, 360)
	title_menu_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_menu_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	title_menu_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	title_vb.add_child(title_menu_scroll)

	title_menu_box = VBoxContainer.new()
	title_menu_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_menu_box.add_theme_constant_override("separation", 10)
	title_menu_scroll.add_child(title_menu_box)

	doc_screen = PanelContainer.new()
	doc_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	doc_screen.visible = false
	doc_screen.add_theme_stylebox_override("panel", _panel_style(UI_BG_DEEP, UI_BG_DEEP, 0, 0, false))
	root.add_child(doc_screen)

	var doc_root := MarginContainer.new()
	doc_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	doc_root.add_theme_constant_override("margin_left", 24)
	doc_root.add_theme_constant_override("margin_right", 24)
	doc_root.add_theme_constant_override("margin_top", 20)
	doc_root.add_theme_constant_override("margin_bottom", 20)
	doc_screen.add_child(doc_root)

	var doc_vb := VBoxContainer.new()
	doc_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doc_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	doc_vb.add_theme_constant_override("separation", 12)
	doc_root.add_child(doc_vb)

	doc_title_label = Label.new()
	doc_title_label.text = "說明文件"
	doc_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	doc_title_label.add_theme_font_size_override("font_size", 34)
	doc_title_label.add_theme_color_override("font_color", Color("#e8dcc0"))
	doc_vb.add_child(doc_title_label)

	var doc_panel := PanelContainer.new()
	doc_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	doc_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doc_panel.add_theme_stylebox_override("panel", _panel_style(UI_PANEL_BG, UI_PANEL_BORDER, 12, 1, true))
	doc_vb.add_child(doc_panel)

	var doc_panel_margin := MarginContainer.new()
	doc_panel_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	doc_panel_margin.add_theme_constant_override("margin_left", 18)
	doc_panel_margin.add_theme_constant_override("margin_right", 18)
	doc_panel_margin.add_theme_constant_override("margin_top", 16)
	doc_panel_margin.add_theme_constant_override("margin_bottom", 16)
	doc_panel.add_child(doc_panel_margin)

	var doc_scroll := ScrollContainer.new()
	doc_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	doc_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doc_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	doc_panel_margin.add_child(doc_scroll)

	doc_body = RichTextLabel.new()
	doc_body.bbcode_enabled = true
	doc_body.fit_content = true
	doc_body.scroll_active = false
	doc_body.selection_enabled = true
	doc_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	doc_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doc_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	doc_body.add_theme_font_size_override("normal_font_size", 18)
	doc_body.add_theme_font_size_override("bold_font_size", 20)
	doc_body.add_theme_color_override("default_color", Color("#dce6ef"))
	doc_scroll.add_child(doc_body)

	doc_back_button = Button.new()
	doc_back_button.text = "返回標題"
	doc_back_button.custom_minimum_size = Vector2(220, 46)
	doc_back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_button(doc_back_button, Color("#6b7a4f"))
	doc_back_button.pressed.connect(_on_doc_back_pressed)
	doc_vb.add_child(doc_back_button)

	creation_screen = PanelContainer.new()
	creation_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	creation_screen.visible = false
	creation_screen.add_theme_stylebox_override("panel", _panel_style(UI_BG_DEEP, UI_BG_DEEP, 0, 0, false))
	root.add_child(creation_screen)

	var header := PanelContainer.new()
	var header_sb := _panel_style(Color("#131b25"), Color("#496783"), 12, 1, true)
	header_sb.border_width_bottom = 2
	header_sb.border_color = Color("#3e5f7a")
	header_sb.content_margin_left = 14
	header_sb.content_margin_right = 14
	header_sb.content_margin_top = 10
	header_sb.content_margin_bottom = 10
	header.add_theme_stylebox_override("panel", header_sb)
	main_v.add_child(header)
	var header_v := VBoxContainer.new()
	header_v.add_theme_constant_override("separation", 4)
	header.add_child(header_v)

	title_label = Label.new()
	title_label.text = ""
	title_label.visible = false
	header_v.add_child(title_label)

	hud_party_box = HBoxContainer.new()
	hud_party_box.add_theme_constant_override("separation", 12)
	hud_party_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_v.add_child(hud_party_box)
	var header_rule := HSeparator.new()
	header_rule.modulate = Color(0.56, 0.68, 0.80, 0.28)
	header_rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_v.add_child(header_rule)

	status_label = Label.new()
	status_label.text = ""
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", UI_TEXT_DIM)
	status_label.add_theme_font_size_override("font_size", 14)
	header_v.add_child(status_label)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	main_v.add_child(body)

		# Left: map + location (narrowed to ~half)
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 1.0
	left_col.add_theme_constant_override("separation", 8)
	body.add_child(left_col)

	map_panel = PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_stretch_ratio = 3.0
	map_panel.add_theme_stylebox_override("panel", _panel_style(UI_PANEL_BG, UI_PANEL_BORDER, 12, 1, true))
	left_col.add_child(map_panel)

	var map_margin := MarginContainer.new()
	map_margin.add_theme_constant_override("margin_left", 10)
	map_margin.add_theme_constant_override("margin_right", 10)
	map_margin.add_theme_constant_override("margin_top", 10)
	map_margin.add_theme_constant_override("margin_bottom", 10)
	map_panel.add_child(map_margin)

	var map_v := VBoxContainer.new()
	map_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_v.add_theme_constant_override("separation", 6)
	map_margin.add_child(map_v)

	var map_header_row := HBoxContainer.new()
	map_header_row.add_theme_constant_override("separation", 8)
	map_v.add_child(map_header_row)
	var map_title_lbl := _make_section_header("🗺 地圖", 15)
	map_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_header_row.add_child(map_title_lbl)
	var map_hint_lbl := Label.new()
	map_hint_lbl.text = "拖曳移動 / 滾輪縮放"
	map_hint_lbl.add_theme_font_size_override("font_size", 12)
	map_hint_lbl.add_theme_color_override("font_color", UI_TEXT_MUTED)
	map_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	map_header_row.add_child(map_hint_lbl)

	map_clip = Control.new()
	map_clip.clip_contents = true
	map_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_v.add_child(map_clip)

	map_display = VBoxContainer.new()
	map_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_display.set_anchors_preset(Control.PRESET_TOP_LEFT)
	map_display.position = Vector2.ZERO
	map_display.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	map_display.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	map_display.add_theme_constant_override("separation", 8)
	var map_placeholder := Label.new()
	map_placeholder.text = "進入地圖劇本後，這裡會顯示地圖。"
	map_placeholder.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	map_placeholder.add_theme_color_override("font_color", UI_TEXT_DIM)
	map_display.add_child(map_placeholder)
	map_clip.add_child(map_display)

	map_clip.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_map_dragging = true
					_map_drag_origin = mb.global_position
					_map_display_origin = map_display.position
				else:
					_map_dragging = false
			elif mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
				var old_scale: float = map_display.scale.x
				var factor: float = 1.1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.1
				var new_scale: float = clampf(old_scale * factor, 0.4, 2.5)
				if not is_equal_approx(new_scale, old_scale):
					var local_mouse: Vector2 = map_clip.get_local_mouse_position()
					map_display.scale = Vector2(new_scale, new_scale)
					map_display.position = local_mouse - (local_mouse - map_display.position) * (new_scale / old_scale)
				map_clip.get_viewport().set_input_as_handled()
		elif event is InputEventMouseMotion and _map_dragging:
			var mm := event as InputEventMouseMotion
			map_display.position = _map_display_origin + (mm.global_position - _map_drag_origin)
	)

	location_panel = PanelContainer.new()
	location_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	location_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	location_panel.size_flags_stretch_ratio = 1.0
	location_panel.add_theme_stylebox_override("panel", _panel_style(UI_PANEL_BG, UI_PANEL_BORDER, 12, 1, true))
	left_col.add_child(location_panel)

	var loc_margin := MarginContainer.new()
	loc_margin.add_theme_constant_override("margin_left", 10)
	loc_margin.add_theme_constant_override("margin_right", 10)
	loc_margin.add_theme_constant_override("margin_top", 10)
	loc_margin.add_theme_constant_override("margin_bottom", 10)
	location_panel.add_child(loc_margin)

	var loc_v := VBoxContainer.new()
	loc_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	loc_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	loc_v.add_theme_constant_override("separation", 6)
	loc_margin.add_child(loc_v)
	loc_v.add_child(_make_section_header("📍 目前位置", 15))

	location_display = RichTextLabel.new()
	location_display.bbcode_enabled = true
	location_display.scroll_following = false
	location_display.selection_enabled = true
	location_display.size_flags_vertical = Control.SIZE_EXPAND_FILL
	location_display.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	location_display.add_theme_font_size_override("normal_font_size", 14)
	location_display.add_theme_font_size_override("bold_font_size", 15)
	location_display.add_theme_color_override("default_color", UI_TEXT)
	location_display.text = "[color=#9fb3c8]尚未進入地圖探索。[/color]"
	loc_v.add_child(location_display)

	# Middle: event/log
	var log_panel := PanelContainer.new()
	log_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_panel.size_flags_stretch_ratio = 1.4
	log_panel.add_theme_stylebox_override("panel", _panel_style(UI_PANEL_BG, UI_PANEL_BORDER, 12, 1, true))
	body.add_child(log_panel)

	var log_margin := MarginContainer.new()
	log_margin.add_theme_constant_override("margin_left", 10)
	log_margin.add_theme_constant_override("margin_right", 10)
	log_margin.add_theme_constant_override("margin_top", 10)
	log_margin.add_theme_constant_override("margin_bottom", 10)
	log_panel.add_child(log_margin)

	var log_v := VBoxContainer.new()
	log_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_v.add_theme_constant_override("separation", 6)
	log_margin.add_child(log_v)
	log_v.add_child(_make_section_header("📜 事件紀錄", 15))

	log_box = RichTextLabel.new()
	log_box.bbcode_enabled = true
	log_box.scroll_following = true
	log_box.selection_enabled = true
	log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_box.add_theme_font_size_override("normal_font_size", 16)
	log_box.add_theme_font_size_override("bold_font_size", 17)
	log_box.add_theme_color_override("default_color", UI_TEXT)
	log_v.add_child(log_box)

	# Right: controls (narrower)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 0.85
	right.add_theme_constant_override("separation", 8)
	body.add_child(right)

	creation_panel = PanelContainer.new()
	creation_panel.visible = true
	creation_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	creation_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	creation_panel.add_theme_stylebox_override("panel", _panel_style(UI_PANEL_BG_ALT, UI_PANEL_BORDER, 12, 1, true))
	var creation_center := MarginContainer.new()
	creation_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	creation_center.add_theme_constant_override("margin_left", 40)
	creation_center.add_theme_constant_override("margin_right", 40)
	creation_center.add_theme_constant_override("margin_top", 24)
	creation_center.add_theme_constant_override("margin_bottom", 24)
	creation_screen.add_child(creation_center)
	var creation_v := VBoxContainer.new()
	creation_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	creation_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	creation_v.add_theme_constant_override("separation", 12)
	creation_center.add_child(creation_v)
	var creation_title := Label.new()
	creation_title.text = "建立調查員"
	creation_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	creation_title.add_theme_font_size_override("font_size", 24)
	creation_title.add_theme_color_override("font_color", Color("#e8dcc0"))
	creation_v.add_child(creation_title)
	creation_v.add_child(creation_panel)
	creation_actions_box = HBoxContainer.new()
	creation_actions_box.add_theme_constant_override("separation", 10)
	creation_v.add_child(creation_actions_box)

	var cscroll := ScrollContainer.new()
	cscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	creation_panel.add_child(cscroll)
	var cv := VBoxContainer.new()
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.add_theme_constant_override("separation", 6)
	cscroll.add_child(cv)

	var name_lbl := Label.new()
	name_lbl.text = "調查員姓名"
	name_lbl.add_theme_color_override("font_color", Color("#e8dcc0"))
	cv.add_child(name_lbl)
	creation_name = LineEdit.new()
	creation_name.placeholder_text = "輸入姓名"
	cv.add_child(creation_name)

	var gender_lbl := Label.new()
	gender_lbl.text = "性別"
	gender_lbl.add_theme_color_override("font_color", Color("#e8dcc0"))
	cv.add_child(gender_lbl)
	creation_gender = OptionButton.new()
	creation_gender.add_item("男性")
	creation_gender.add_item("女性")
	creation_gender.selected = 0
	cv.add_child(creation_gender)

	var occ_lbl := Label.new()
	occ_lbl.text = "職業"
	occ_lbl.add_theme_color_override("font_color", Color("#e8dcc0"))
	cv.add_child(occ_lbl)
	creation_occ = OptionButton.new()
	for occ in OCCUPATIONS:
		creation_occ.add_item(str(occ["name"]))
	creation_occ.item_selected.connect(_on_occupation_changed)
	cv.add_child(creation_occ)

	creation_info_label = Label.new()
	creation_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	creation_info_label.add_theme_color_override("font_color", Color("#c8d6d8"))
	cv.add_child(creation_info_label)

	creation_points_label = Label.new()
	creation_points_label.add_theme_font_size_override("font_size", 18)
	creation_points_label.add_theme_color_override("font_color", Color("#f1dfb4"))
	cv.add_child(creation_points_label)

	var cols := HBoxContainer.new()
	cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 16)
	cv.add_child(cols)

	var creation_left_col := VBoxContainer.new()
	creation_left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	creation_left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	creation_left_col.size_flags_stretch_ratio = 1.0
	cols.add_child(creation_left_col)

	var creation_right_col := VBoxContainer.new()
	creation_right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	creation_right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	creation_right_col.size_flags_stretch_ratio = 1.2
	cols.add_child(creation_right_col)

	var attr_hdr := Label.new()
	attr_hdr.text = "屬性"
	attr_hdr.add_theme_font_size_override("font_size", 20)
	attr_hdr.add_theme_color_override("font_color", Color("#e8dcc0"))
	creation_left_col.add_child(attr_hdr)

	creation_stats_box = VBoxContainer.new()
	creation_stats_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	creation_stats_box.add_theme_constant_override("separation", 6)
	creation_left_col.add_child(creation_stats_box)

	var skill_hdr := Label.new()
	skill_hdr.text = "技能"
	skill_hdr.add_theme_font_size_override("font_size", 20)
	skill_hdr.add_theme_color_override("font_color", Color("#e8dcc0"))
	creation_right_col.add_child(skill_hdr)

	creation_skills_box = VBoxContainer.new()
	creation_skills_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	creation_skills_box.add_theme_constant_override("separation", 4)
	creation_right_col.add_child(creation_skills_box)

	# Roll/Start moved to bottom interface bar

	var side_btns := HBoxContainer.new()
	side_btns.add_theme_constant_override("separation", 6)
	right.add_child(side_btns)

	inspect_btn = Button.new()
	inspect_btn.text = "人物/NPC"
	inspect_btn.custom_minimum_size = Vector2(0, 38)
	inspect_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspect_btn.pressed.connect(_show_investigator_sheet)
	_style_button(inspect_btn, Color("#4f7899"))
	side_btns.add_child(inspect_btn)

	weapon_btn = Button.new()
	weapon_btn.text = "裝備/道具"
	weapon_btn.custom_minimum_size = Vector2(0, 38)
	weapon_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	weapon_btn.pressed.connect(_show_weapon_panel)
	_style_button(weapon_btn, Color("#6b7a4f"))
	side_btns.add_child(weapon_btn)

	var side_btns2 := HBoxContainer.new()
	side_btns2.add_theme_constant_override("separation", 6)
	right.add_child(side_btns2)

	var progress_btn := Button.new()
	progress_btn.text = "事件進度"
	progress_btn.custom_minimum_size = Vector2(0, 34)
	progress_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	progress_btn.pressed.connect(_show_event_progress)
	_style_button(progress_btn, Color("#7a6a8f"))
	side_btns2.add_child(progress_btn)

	var choices_panel := PanelContainer.new()
	choices_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choices_panel.add_theme_stylebox_override("panel", _panel_style(UI_PANEL_BG_ALT, UI_PANEL_BORDER, 12, 1, true))
	right.add_child(choices_panel)
	var choices_margin := MarginContainer.new()
	choices_margin.add_theme_constant_override("margin_left", 10)
	choices_margin.add_theme_constant_override("margin_right", 10)
	choices_margin.add_theme_constant_override("margin_top", 10)
	choices_margin.add_theme_constant_override("margin_bottom", 10)
	choices_panel.add_child(choices_margin)

	var choices_v := VBoxContainer.new()
	choices_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choices_v.add_theme_constant_override("separation", 8)
	choices_margin.add_child(choices_v)
	choices_v.add_child(_make_section_header("👉 你的下一步行動", 15))

	var choices_scroll := ScrollContainer.new()
	choices_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choices_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices_v.add_child(choices_scroll)

	choices_box = VBoxContainer.new()
	choices_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices_box.add_theme_constant_override("separation", 8)
	choices_scroll.add_child(choices_box)

	# Scenario intro cutscene overlay
	intro_overlay = Control.new()
	intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_overlay.visible = false
	intro_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(intro_overlay)

	intro_bg = ColorRect.new()
	intro_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_bg.color = Color(0, 0, 0, 1)
	intro_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_overlay.add_child(intro_bg)

	intro_image = TextureRect.new()
	intro_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	intro_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	intro_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_overlay.add_child(intro_image)

	var intro_bottom := MarginContainer.new()
	intro_bottom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_bottom.add_theme_constant_override("margin_left", 60)
	intro_bottom.add_theme_constant_override("margin_right", 60)
	intro_bottom.add_theme_constant_override("margin_top", 40)
	intro_bottom.add_theme_constant_override("margin_bottom", 36)
	intro_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_overlay.add_child(intro_bottom)

	var intro_bottom_v := VBoxContainer.new()
	intro_bottom_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_bottom_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	intro_bottom_v.alignment = BoxContainer.ALIGNMENT_END
	intro_bottom_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_bottom.add_child(intro_bottom_v)

	intro_dialog_panel = PanelContainer.new()
	intro_dialog_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_dialog_panel.custom_minimum_size = Vector2(0, 170)
	intro_dialog_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var intro_panel_style := StyleBoxFlat.new()
	intro_panel_style.bg_color = Color(0.05, 0.07, 0.10, 0.88)
	intro_panel_style.border_color = Color(0.75, 0.68, 0.52, 0.9)
	intro_panel_style.set_border_width_all(2)
	intro_panel_style.set_corner_radius_all(8)
	intro_panel_style.content_margin_left = 24
	intro_panel_style.content_margin_right = 24
	intro_panel_style.content_margin_top = 18
	intro_panel_style.content_margin_bottom = 18
	intro_dialog_panel.add_theme_stylebox_override("panel", intro_panel_style)
	intro_bottom_v.add_child(intro_dialog_panel)

	var intro_dialog_v := VBoxContainer.new()
	intro_dialog_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_dialog_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	intro_dialog_v.add_theme_constant_override("separation", 8)
	intro_dialog_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_dialog_panel.add_child(intro_dialog_v)

	intro_dialog_text = RichTextLabel.new()
	intro_dialog_text.bbcode_enabled = true
	intro_dialog_text.fit_content = true
	intro_dialog_text.scroll_active = false
	intro_dialog_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_dialog_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	intro_dialog_text.add_theme_font_size_override("normal_font_size", 24)
	intro_dialog_text.add_theme_color_override("default_color", Color("#f3efe6"))
	intro_dialog_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_dialog_v.add_child(intro_dialog_text)

	intro_hint_label = Label.new()
	intro_hint_label.text = "點擊畫面繼續（按住 Ctrl 加速）"
	intro_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	intro_hint_label.add_theme_font_size_override("font_size", 16)
	intro_hint_label.add_theme_color_override("font_color", Color(0.85, 0.80, 0.68, 0.9))
	intro_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_dialog_v.add_child(intro_hint_label)

	var intro_click := Button.new()
	intro_click.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_click.flat = true
	intro_click.text = ""
	intro_click.mouse_filter = Control.MOUSE_FILTER_STOP
	var intro_click_style := StyleBoxEmpty.new()
	intro_click.add_theme_stylebox_override("normal", intro_click_style)
	intro_click.add_theme_stylebox_override("hover", intro_click_style)
	intro_click.add_theme_stylebox_override("pressed", intro_click_style)
	intro_click.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	intro_click.pressed.connect(_advance_intro_overlay)
	intro_overlay.add_child(intro_click)

	intro_whiteout = ColorRect.new()
	intro_whiteout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_whiteout.color = Color(1, 1, 1, 0)
	intro_whiteout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_whiteout.visible = false
	intro_overlay.add_child(intro_whiteout)

	# Character sheet popup (keep)
	sheet_window = Window.new()
	sheet_window.title = "人物資料檢視"
	sheet_window.size = Vector2i(760, 580)
	sheet_window.visible = false
	sheet_window.unresizable = false
	sheet_window.min_size = Vector2i(480, 360)
	sheet_window.close_requested.connect(func(): sheet_window.hide())
	add_child(sheet_window)
	_wire_window_right_click_close(sheet_window)

	var sheet_bg := ColorRect.new()
	sheet_bg.color = UI_PANEL_BG
	sheet_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet_window.add_child(sheet_bg)

	var sheet_margin := MarginContainer.new()
	sheet_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet_margin.add_theme_constant_override("margin_left", 14)
	sheet_margin.add_theme_constant_override("margin_right", 14)
	sheet_margin.add_theme_constant_override("margin_top", 14)
	sheet_margin.add_theme_constant_override("margin_bottom", 14)
	sheet_window.add_child(sheet_margin)

	var sheet_v := VBoxContainer.new()
	sheet_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet_v.add_theme_constant_override("separation", 8)
	sheet_margin.add_child(sheet_v)

	sheet_tab_bar = HBoxContainer.new()
	sheet_tab_bar.add_theme_constant_override("separation", 8)
	sheet_v.add_child(sheet_tab_bar)

	sheet_text = RichTextLabel.new()
	sheet_text.bbcode_enabled = true
	sheet_text.scroll_following = false
	sheet_text.selection_enabled = true
	sheet_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet_text.add_theme_font_size_override("normal_font_size", 16)
	sheet_text.add_theme_color_override("default_color", Color("#dce6ef"))
	sheet_v.add_child(sheet_text)

	# Equipment popup
	equip_window = Window.new()
	equip_window.title = "裝備 / 道具"
	equip_window.size = Vector2i(860, 620)
	equip_window.visible = false
	equip_window.unresizable = false
	equip_window.min_size = Vector2i(560, 420)
	equip_window.close_requested.connect(func(): equip_window.hide())
	add_child(equip_window)
	_wire_window_right_click_close(equip_window)

	var equip_bg := ColorRect.new()
	equip_bg.color = UI_BG
	equip_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	equip_window.add_child(equip_bg)

	var equip_root := VBoxContainer.new()
	equip_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	equip_root.add_theme_constant_override("separation", 0)
	equip_window.add_child(equip_root)

	var equip_header := PanelContainer.new()
	var equip_header_sb := StyleBoxFlat.new()
	equip_header_sb.bg_color = Color("#182635")
	equip_header_sb.border_color = Color("#3f6280")
	equip_header_sb.border_width_bottom = 1
	equip_header_sb.set_corner_radius_all(0)
	equip_header.add_theme_stylebox_override("panel", equip_header_sb)
	equip_root.add_child(equip_header)

	var equip_header_margin := MarginContainer.new()
	equip_header_margin.add_theme_constant_override("margin_left", 16)
	equip_header_margin.add_theme_constant_override("margin_right", 16)
	equip_header_margin.add_theme_constant_override("margin_top", 12)
	equip_header_margin.add_theme_constant_override("margin_bottom", 12)
	equip_header.add_child(equip_header_margin)

	var equip_title := Label.new()
	equip_title.text = "裝備與道具管理"
	equip_title.add_theme_font_size_override("font_size", 22)
	equip_title.add_theme_color_override("font_color", Color("#f4d35e"))
	equip_header_margin.add_child(equip_title)

	var equip_scroll := ScrollContainer.new()
	equip_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	equip_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equip_root.add_child(equip_scroll)

	var equip_margin := MarginContainer.new()
	equip_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equip_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	equip_margin.add_theme_constant_override("margin_left", 16)
	equip_margin.add_theme_constant_override("margin_right", 16)
	equip_margin.add_theme_constant_override("margin_top", 14)
	equip_margin.add_theme_constant_override("margin_bottom", 14)
	equip_scroll.add_child(equip_margin)

	equip_content = VBoxContainer.new()
	equip_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equip_content.add_theme_constant_override("separation", 12)
	equip_margin.add_child(equip_content)

	# Warehouse popup
	warehouse_window = Window.new()
	warehouse_window.title = "角色倉庫"
	warehouse_window.size = Vector2i(920, 640)
	warehouse_window.visible = false
	warehouse_window.unresizable = false
	warehouse_window.min_size = Vector2i(620, 440)
	warehouse_window.close_requested.connect(func(): warehouse_window.hide())
	add_child(warehouse_window)
	_wire_window_right_click_close(warehouse_window)

	var wh_bg := ColorRect.new()
	wh_bg.color = UI_BG
	wh_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	warehouse_window.add_child(wh_bg)

	var wh_root := VBoxContainer.new()
	wh_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wh_root.add_theme_constant_override("separation", 0)
	warehouse_window.add_child(wh_root)

	var wh_header := PanelContainer.new()
	var wh_header_sb := StyleBoxFlat.new()
	wh_header_sb.bg_color = Color("#182635")
	wh_header_sb.border_color = Color("#8a6f3a")
	wh_header_sb.border_width_bottom = 1
	wh_header_sb.set_corner_radius_all(0)
	wh_header.add_theme_stylebox_override("panel", wh_header_sb)
	wh_root.add_child(wh_header)

	var wh_header_margin := MarginContainer.new()
	wh_header_margin.add_theme_constant_override("margin_left", 16)
	wh_header_margin.add_theme_constant_override("margin_right", 16)
	wh_header_margin.add_theme_constant_override("margin_top", 12)
	wh_header_margin.add_theme_constant_override("margin_bottom", 12)
	wh_header.add_child(wh_header_margin)

	var wh_title := Label.new()
	wh_title.text = "角色倉庫"
	wh_title.add_theme_font_size_override("font_size", 22)
	wh_title.add_theme_color_override("font_color", Color("#f4d35e"))
	wh_header_margin.add_child(wh_title)

	var wh_scroll := ScrollContainer.new()
	wh_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wh_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wh_root.add_child(wh_scroll)

	var wh_margin := MarginContainer.new()
	wh_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wh_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wh_margin.add_theme_constant_override("margin_left", 16)
	wh_margin.add_theme_constant_override("margin_right", 16)
	wh_margin.add_theme_constant_override("margin_top", 14)
	wh_margin.add_theme_constant_override("margin_bottom", 14)
	wh_scroll.add_child(wh_margin)

	warehouse_content = VBoxContainer.new()
	warehouse_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	warehouse_content.add_theme_constant_override("separation", 12)
	wh_margin.add_child(warehouse_content)

func _clear_choices() -> void:
	for c in choices_box.get_children():
		c.queue_free()

func _choice_best_check_value(check: String) -> int:
	if check == "":
		return -1
	var best := -1
	if investigator.has("attrs") and (investigator.get("attrs", {}) as Dictionary).has(check):
		best = maxi(best, int((investigator.get("attrs", {}) as Dictionary).get(check, 0)))
	if investigator.has("skills") and (investigator.get("skills", {}) as Dictionary).has(check):
		best = maxi(best, int((investigator.get("skills", {}) as Dictionary).get(check, 0)))
	if not companion.is_empty():
		if (companion.get("attrs", {}) as Dictionary).has(check):
			best = maxi(best, int((companion.get("attrs", {}) as Dictionary).get(check, 0)))
		if (companion.get("skills", {}) as Dictionary).has(check):
			best = maxi(best, int((companion.get("skills", {}) as Dictionary).get(check, 0)))
	return best

func _choice_check_display(check: String) -> String:
	if check == "":
		return ""
	if check == "SAN":
		return " [SAN檢定]"
	var best := _choice_best_check_value(check)
	if best < 0:
		return " [%s]" % check
	var who := "調查員"
	var pval := -1
	var cval := -1
	if (investigator.get("attrs", {}) as Dictionary).has(check):
		pval = maxi(pval, int((investigator.get("attrs", {}) as Dictionary).get(check, 0)))
	if (investigator.get("skills", {}) as Dictionary).has(check):
		pval = maxi(pval, int((investigator.get("skills", {}) as Dictionary).get(check, 0)))
	if not companion.is_empty():
		if (companion.get("attrs", {}) as Dictionary).has(check):
			cval = maxi(cval, int((companion.get("attrs", {}) as Dictionary).get(check, 0)))
		if (companion.get("skills", {}) as Dictionary).has(check):
			cval = maxi(cval, int((companion.get("skills", {}) as Dictionary).get(check, 0)))
	if cval > pval and cval >= 0:
		who = str(companion.get("name", "NPC"))
	return " [%s %d%%(%s)]" % [check, best, who]

func _choice_req_items_display(req_items: Array) -> String:
	if req_items.is_empty():
		return ""
	var parts: Array[String] = []
	for it in req_items:
		var sid := str(it)
		var has_it := false
		if sid == "__light__":
			has_it = _has_light_source()
			parts.append("照明:%s" % ("有" if has_it else "缺"))
			continue
		if sid == "__medical__":
			has_it = _has_medical_equipment()
			parts.append("醫療器材:%s" % ("有" if has_it else "缺"))
			continue
		if _has_item(sid):
			has_it = true
		# also check weapons/armors by id
		if not has_it:
			_ensure_inventory_state()
			var ws: Array = investigator.get("weapons", [])
			var ars: Array = investigator.get("armors", [])
			has_it = ws.has(sid) or ars.has(sid)
		var dname := sid
		var g := _get_gear(sid)
		if not g.is_empty():
			dname = str(g.get("name", sid))
		else:
			var w := _get_weapon(sid)
			if not w.is_empty():
				dname = str(w.get("name", sid))
			else:
				var a := _get_armor(sid)
				if not a.is_empty():
					dname = str(a.get("name", sid))
		parts.append("%s:%s" % [dname, "有" if has_it else "缺"])
	if parts.is_empty():
		return ""
	return " [道具 %s]" % "、".join(parts)

func _choice_autodetect_check(text: String) -> String:
	# Try to detect (技能/屬性) patterns in choice text
	var patterns := ["STR","CON","SIZ","DEX","APP","INT","POW","EDU","LUCK"]
	for a in ATTR_NAMES:
		if not patterns.has(a):
			patterns.append(a)
	# Common skill names to detect
	var skill_hints := ["偵查","聆聽","潛行","鎖匠","急救","醫學","心理學","恐嚇","話術","魅惑","攀爬","跳躍","游泳","閃避","追蹤","圖書館使用","神祕學見聞","歷史","考古學","人類學","法律","會計","估價","自然學","機械維修","電氣維修","汽車駕駛","導航","喬裝","妙手","投擲","格鬥(鬥毆)","格鬥(劍術)","射擊(手槍)","射擊(步槍)","射擊(霰彈槍)","射擊(衝鋒槍)","射擊(弓箭)","科學(生物學)","科學(化學)","科學(藥學)","精神分析","生存(荒野)","電腦使用","信用評級"]
	for s in skill_hints:
		if not patterns.has(s):
			patterns.append(s)
	for p in patterns:
		if text.find("（" + p + "）") != -1 or text.find("(" + p + ")") != -1 or text.find("（" + p + "/") != -1 or text.find("(" + p + "/") != -1 or text.find("/" + p + "）") != -1 or text.find("/" + p + ")") != -1:
			return p
	return ""

func _choice_autodetect_req_items(text: String) -> Array:
	var req: Array = []
	var t := text
	if t.find("需要照明") != -1 or t.find("需照明") != -1 or t.find("手電筒") != -1 or t.find("光源") != -1:
		if t.find("需要照明") != -1 or t.find("需照明") != -1:
			req.append("__light__")
	if t.find("醫療器材") != -1 or t.find("需醫療") != -1:
		req.append("__medical__")
	return req

func _add_choice(text: String, cb: Callable, disabled: bool = false, time_cost: int = -1, check: String = "", req_items: Array = [], accent: Color = Color("#4f7899")) -> void:
	var display_text := text
	var use_check := check
	if use_check == "":
		use_check = _choice_autodetect_check(text)
	var use_req: Array = req_items.duplicate()
	if use_req.is_empty():
		use_req = _choice_autodetect_req_items(text)
	if use_check != "":
		display_text += _choice_check_display(use_check)
	if not use_req.is_empty():
		display_text += _choice_req_items_display(use_req)
	var actual_cost := time_cost
	if actual_cost == -1:
		if bool(combat_state.get("active", false)):
			actual_cost = 0  # 戰鬥回合由 _combat_advance_round 統一計時
		elif phase == Phase.PLAY or phase == Phase.INTERLUDE:
			actual_cost = 10
		else:
			actual_cost = 0
	var b := Button.new()
	b.text = display_text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(0, 44)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 15)
	b.disabled = disabled
	_style_button(b, accent)
	if actual_cost > 0:
		var wrapped := func():
			_advance_game_time(actual_cost, "行動")
			cb.call()
		b.pressed.connect(wrapped)
	else:
		b.pressed.connect(cb)
	choices_box.add_child(b)

func _get_investigator_portrait() -> String:
	var p := str(investigator.get("portrait", "")).strip_edges()
	if p != "":
		return p
	return _default_portrait_for_gender(str(investigator.get("gender", "male")))

func _default_portrait_for_gender(gender: String) -> String:
	if gender == "female":
		return "res://assets/portraits/default_female_silhouette.png"
	return "res://assets/portraits/default_male_silhouette.png"

func _portrait_for_character(ch: Dictionary) -> String:
	if ch.is_empty():
		return ""
	var p := str(ch.get("portrait", "")).strip_edges()
	if p != "":
		return p
	# Use gender when available; companions without gender default to male silhouette.
	return _default_portrait_for_gender(str(ch.get("gender", "male")))

func _portrait_bbcode(path: String, size: int = 216, frame: String = "#8b6a3f") -> String:
	if path == "":
		return ""
	# framed portrait: outer frame + black background
	return "[table=1][cell bg=%s][bgcolor=#000000] [img=%dx%d]%s[/img] [/bgcolor][/cell][/table]" % [frame, size, size, path]

func _log(text: String) -> void:
	log_box.append_text(text + "\n\n")
	log_box.scroll_to_line(log_box.get_line_count() - 1)
	if combat_combat_log != null and combat_overlay != null and combat_overlay.visible:
		combat_combat_log.append_text(text + "\n")
		combat_combat_log.scroll_to_line(combat_combat_log.get_line_count() - 1)

func _log_with_portrait(portrait: String, text: String, size: int = 216) -> void:
	if portrait == "":
		_log(text)
		return
	log_box.append_text("%s\n%s\n\n" % [_portrait_bbcode(portrait, size), text])
	log_box.scroll_to_line(log_box.get_line_count() - 1)

func _show_event_progress() -> void:
	if sheet_window == null or sheet_text == null:
		return
	# hide tabs and show progress text
	if sheet_tab_bar != null:
		sheet_tab_bar.visible = false
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]事件進度[/color][/b]")
	lines.append("[color=#adb5bd]只記錄已經發生過、而且會影響劇情/任務走向的事。[/color]")
	lines.append("")

	if selected_scenario_id == "whispers_fogport_drug":
		lines.append("[b][color=#7dcfff]主線：暗巷低語 - 靜謐之藥[/color][/b]")
		var shown := 0

		var met_evelyn := bool(investigator.get("wf_quest_accepted", false)) or bool(house_map_state.get("wf_meet_evelyn_done", false)) or bool(house_map_state.get("wf_evelyn_as_companion", false))
		if met_evelyn:
			lines.append("• 跟艾琳碰頭：[color=#90be6d]已完成[/color]")
			lines.append("  - 你在醫院碰到艾琳·卡特。她把伊娜失蹤、診所異常，還有「蒼白之露」這些事都跟你說了，並提醒你可以先去社區大學打聽伊娜的消息；你答應幫忙追查。")
			shown += 1

		var has_sample := _wf_has_sample() or bool(house_map_state.get("wf_antidote_ready", false)) or bool(investigator.get("wf_antidote_ready", false))
		var antidote_ready := bool(house_map_state.get("wf_antidote_ready", false)) or bool(investigator.get("wf_antidote_ready", false))
		if has_sample:
			lines.append("• 拿到蒼白之露樣本/關鍵證據：[color=#90be6d]已完成[/color]")
			lines.append("  - 你拿到和蒼白之露有關的樣本或證據，不再只是聽傳聞。下一步可以回醫院把樣本交給艾琳，請她研製中和劑。")
			shown += 1
		if antidote_ready:
			lines.append("• 艾琳做出中和劑：[color=#90be6d]已完成[/color]")
			lines.append("  - 艾琳根據你帶回來的線索把中和劑做出來了。這證明藥物真的有問題；若伊娜已被救回醫院，下一步就是立刻為她注射中和劑。")
			shown += 1

		# key quest steps (completed/failed only)
		var ina_lead_college := bool(house_map_state.get("wf_ina_lead_college", false))
		var ina_lead_police := bool(house_map_state.get("wf_ina_lead_police", false))
		var ina_lead_fish_dock := bool(house_map_state.get("wf_ina_lead_fish_dock", false)) or bool(house_map_state.get("wf_ina_car_seen", false))
		var ina_lead_shipyard := bool(house_map_state.get("wf_ina_lead_shipyard", false))
		var ina_rescued := bool(house_map_state.get("wf_ina_rescued", false))
		var ina_dead := bool(house_map_state.get("wf_ina_dead", false))
		var ina_ignored := bool(house_map_state.get("wf_ina_ignored", false))

		if ina_lead_college:
			lines.append("• 去社區大學打聽伊娜：[color=#90be6d]已完成[/color]")
			lines.append("  - 你照艾琳的線索去社區大學打聽，從同學/社團朋友口中確認伊娜失蹤前曾被警察帶走。下一步線索：去夜梟鎮警局追查拘留與帶走伊娜的紀錄。")
			shown += 1
		if ina_lead_police:
			lines.append("• 在夜梟警局查到拘留消息：[color=#90be6d]已完成[/color]")
			lines.append("  - 你在夜梟鎮警局查到伊娜確實被帶進拘留室，還摸到她後來又被車輛轉運的線索。下一步線索：追那輛車的去向，往暗巷卸貨場查。")
			shown += 1
		if ina_lead_fish_dock:
			lines.append("• 追到車輛往暗巷卸貨場：[color=#90be6d]已完成[/color]")
			lines.append("  - 你追著車輛線索來到暗巷卸貨場，確認伊娜被轉運到這一帶。下一步線索：在卸貨場追蹤輪胎痕或問目擊者，查車最後開往哪裡（鐵工廠方向）。")
			shown += 1
		if ina_lead_shipyard:
			lines.append("• 在暗巷卸貨場盯到車輛駛向鐵工廠：[color=#90be6d]已完成[/color]")
			lines.append("  - 你在暗巷卸貨場追到輪胎痕/目擊說法，確認車輛最後開進廢棄鐵工廠。下一步線索：前往廢棄鐵工廠，找被看守的伊娜並設法救人。")
			shown += 1

		if ina_dead:
			var cause := str(house_map_state.get("wf_ina_death_cause", ""))
			if not ina_rescued and cause == "sewer_body_not_rescued":
				lines.append("・救出伊娜：[color=#ff6b6b]任務失敗[/color]")
				lines.append("  - 你在兩天內沒能把伊娜救出來。手機新聞傳來消息：下水道發現女性遺體，身分確認是社區大學女學生伊娜。這條救援線來不及了，但伊娜留下的線索和蒼白之露案件還沒結束；下一步先穩住艾琳，繼續做出中和劑、追查靜謐之家。")
			elif ina_rescued:
				lines.append("・救出伊娜：[color=#ff6b6b]任務失敗（伊娜死亡）[/color]")
				lines.append("  - 你把伊娜救了出來，但沒能在追蹤與後續處置上及時保住她。人沒能留下來，這條救援線以失敗收場；下一步只能帶著她留下的線索繼續追查儀式與真相。")
			else:
				lines.append("・救出伊娜：[color=#ff6b6b]任務失敗（伊娜死亡）[/color]")
				lines.append("  - 你追查到伊娜被帶走的地方，但還是來不及。伊娜沒能活著離開。這條線索雖然查到底了，但人卻已無法挽回；下一步只能繼續追查蒼白之露與靜謐之家。")
			shown += 1
		elif ina_rescued:
			lines.append("• 救出伊娜：[color=#90be6d]已完成[/color]")
			lines.append("  - 你一路從社區大學、警局、卸貨場追到廢棄鐵工廠，最後把伊娜從靜謐之家的人手裡救了出來。下一步線索：把伊娜帶回醫院，若中和劑已準備好就立刻請艾琳注射。")
			shown += 1
		elif ina_ignored:
			lines.append("• 救伊娜：[color=#ff6b6b]失敗（錯過/沒跟上）[/color]")
			lines.append("  - 你曾掌握伊娜被轉運的線索，但沒有繼續追下去，救援時機就這樣錯過了。")
			shown += 1

		var ina_injected := bool(house_map_state.get("wf_ina_antidote_injected", false)) or bool(investigator.get("wf_ina_antidote_injected", false))
		var ina_joined := _wf_ina_is_companion()
		if ina_injected:
			lines.append("• 給伊娜注射中和劑：[color=#90be6d]已完成[/color]")
			lines.append("  - 伊娜被救回後，艾琳在醫院為她注射了中和劑，症狀慢慢穩住。下一步線索：伊娜清醒後能說出更多真相（包括儀式/據點線索），也可能願意加入你一起行動。")
			shown += 1
		if ina_joined:
			lines.append("• 伊娜加入隊伍：[color=#90be6d]已完成[/color]")
			lines.append("  - 伊娜撐過危險期後決定不再躲著，改為跟你一起行動。她知道的內幕能幫你追查靜謐之家與儀式。")
			shown += 1

		var evelyn_joined := _has_companion_id("evelyn_carter")
		if evelyn_joined:
			lines.append("• 艾琳加入隊伍：[color=#90be6d]已完成[/color]")
			lines.append("  - 中和劑完成後，艾琳決定離開醫院崗位跟你一起查案。之後遇到傷患或現場緊急狀況，可以直接請她協助。")
			shown += 1

		var evelyn_dead := bool(house_map_state.get("wf_evelyn_dead", false))
		var evelyn_last_words := bool(house_map_state.get("wf_evelyn_last_words_done", false))
		var evelyn_backup := bool(house_map_state.get("wf_evelyn_research_backup_found", false)) or _has_item("evelyn_research_backup")
		if evelyn_dead and evelyn_last_words:
			lines.append("・艾琳犧牲：[color=#ff6b6b]失敗（艾琳死亡）[/color]")
			lines.append("  - 艾琳在追查途中倒下了。臨終前她用最後一口氣告訴你，她把研究資料副本藏在自家公寓天花板暗格裡，希望你能找到並把案件查到底。下一步線索：前往艾琳公寓，取回她留下的研究資料副本。")
			shown += 1
		if evelyn_backup:
			lines.append("・取得艾琳的研究資料副本：[color=#90be6d]已完成[/color]")
			lines.append("  - 你在艾琳公寓天花板暗格找到她藏好的研究資料副本。裡面整理了蒼白之露、受害者症狀與據點線索。下一步線索：帶著這份資料繼續追查中和劑、失蹤者與靜謐之家的儀式。")
			shown += 1

		var ritual_known := bool(house_map_state.get("wf_ina_ritual_hint", false)) or bool(investigator.get("wf_ritual_location_known", false))
		var location_known := bool(investigator.get("wf_ritual_location_known", false))
		var ritual_stopped := bool(house_map_state.get("wf_ritual_stopped", false))
		var ritual_lines: Array[String] = []
		if ritual_known:
			ritual_lines.append("• 聽到儀式的風聲：[color=#90be6d]已完成[/color]")
			ritual_lines.append("  - 你從伊娜或相關線索得知，靜謐之家不只是在散布藥物，還在準備一場危險儀式。下一步線索：追查儀式地點（廢棄氣象觀測站方向）。")
		if location_known:
			ritual_lines.append("• 確認儀式地點在廢棄氣象觀測站：[color=#90be6d]已完成[/color]")
			ritual_lines.append("  - 線索已經對上：儀式地點就在廢棄氣象觀測站。下一步線索：趕去廢棄氣象觀測站，阻止儀式完成。")
		if ritual_stopped:
			ritual_lines.append("• 把儀式攔下來：[color=#90be6d]已完成[/color]")
			ritual_lines.append("  - 你趕到廢棄氣象觀測站闖入儀式現場，在最壞結果發生前把靜謐之家的儀式阻止了。")
		if not ritual_lines.is_empty():
			for l in ritual_lines:
				lines.append(l)
			shown += len(ritual_lines)

		if shown == 0:
			lines.append("[color=#adb5bd]現在還沒有已完成或失敗的事件可以記。[/color]")
	else:
		lines.append("[color=#adb5bd]這個劇本目前還沒有可顯示的已完成/失敗事件紀錄。[/color]")

	sheet_text.text = "\n".join(lines)
	sheet_window.title = "事件進度"
	if not sheet_window.visible:
		sheet_window.popup_centered(Vector2i(760, 600))
	else:
		sheet_window.grab_focus()

func _show_investigator_sheet() -> void:
	# Popup window character sheet (investigator + companions, paged)
	if sheet_window == null or sheet_text == null:
		return
	if sheet_tab_bar != null:
		sheet_tab_bar.visible = true
	if sheet_window != null:
		sheet_window.title = "人物/NPC"
	_ensure_companion_complete()
	var companion_list: Array = companions.duplicate(true)
	if companion_list.is_empty() and not companion.is_empty():
		companion_list = [companion]

	# tabs
	for c in sheet_tab_bar.get_children():
		c.queue_free()
	var total_pages := 1 + companion_list.size()
	if sheet_page < 0 or sheet_page >= total_pages:
		sheet_page = 0

	var make_tab := func(label: String, page_idx: int) -> void:
		var b := Button.new()
		b.text = label
		b.custom_minimum_size = Vector2(120, 34)
		_style_button(b, Color("#4f7899") if sheet_page == page_idx else Color("#3a4a5a"))
		b.pressed.connect(func():
			sheet_page = page_idx
			_show_investigator_sheet()
		)
		sheet_tab_bar.add_child(b)

	make_tab.call("調查員", 0)
	for i in range(companion_list.size()):
		var cd: Dictionary = companion_list[i]
		var nm := str(cd.get("name", "同行者%d" % (i+1)))
		make_tab.call("同行者%d:%s" % [i+1, nm], i+1)

	var lines: Array[String] = []
	if sheet_page == 0:
		if investigator.is_empty():
			lines.append("[b]調查員資料[/b]")
			lines.append("目前尚未建立或選擇調查員。")
		else:
			var a: Dictionary = investigator.get("attrs", {})
			lines.append("[b][color=#f4d35e]調查員資料[/color][/b]")
			var p := _get_investigator_portrait()
			if p != "":
				lines.append(_portrait_bbcode(p, 210))
			lines.append("姓名：%s" % str(investigator.get("name", "未命名")))
			var gtxt := "女性" if str(investigator.get("gender","male")) == "female" else "男性"
			lines.append("性別：%s" % gtxt)
			lines.append("職業：%s" % str(investigator.get("occupation_name", str(investigator.get("occupation", "")))))
			var _cr_occ := _investigator_occupation()
			_ensure_investigator_finances()
			var _fin_prof := _current_finance_profile()
			lines.append("信用評級：%d（職業範圍 %d-%d）" % [_credit_rating_value(), _credit_rating_min(_cr_occ), _credit_rating_max(_cr_occ)])
			lines.append("財務：現金 $%d  資產 $%d" % [_cash(), _assets_value()])
			lines.append("HP %d/%d  SAN %d/%d  MP %d/%d  LUCK %d" % [
				int(investigator.get("hp",0)), int(investigator.get("max_hp",0)),
				int(investigator.get("san",0)), int(investigator.get("max_san",0)),
				int(investigator.get("mp",0)), int(investigator.get("max_mp", _mp_max_from_pow())),
				int(investigator.get("luck", int(a.get("LUCK",0))))
			])
			lines.append("")
			lines.append("[b]屬性[/b]")
			for k in ATTR_NAMES:
				lines.append("%s %s: %d" % [k, ATTR_ZH.get(k,k), int(a.get(k,0))])
			lines.append("")
			lines.append("[b]技能[/b]")
			var skills: Dictionary = investigator.get("skills", {})
			var skeys := skills.keys()
			skeys.sort()
			for sk in skeys:
				lines.append("%s: %d" % [str(sk), int(skills.get(sk,0))])
			_ensure_inventory_state()
			lines.append("")
			lines.append("[b]裝備槽[/b]")
			var eq: Dictionary = investigator.get("equipment", {})
			lines.append("武器：%s" % _weapon_display_name(str(eq.get("weapon", investigator.get("equipped_weapon","unarmed")))))
			var body_id := str(eq.get("armor_body", ""))
			var head_id := str(eq.get("armor_head", ""))
			lines.append("身體防具：%s" % (_armor_display_name(body_id) if body_id != "" else "（無）"))
			lines.append("頭部防具：%s" % (_armor_display_name(head_id) if head_id != "" else "（無）"))
			lines.append("飾品：%s" % (str(eq.get("accessory","")) if str(eq.get("accessory","")) != "" else "（無）"))
			lines.append("")
			lines.append("[b]背包物品[/b]")
			var items: Array = investigator.get("items", [])
			var max_slots := int(investigator.get("max_item_slots", 12))
			if items.is_empty():
				lines.append("（空） %d/%d" % [0, max_slots])
			else:
				for i in range(items.size()):
					var iid := str(items[i])
					lines.append("%d. %s" % [i+1, _gear_display_name(iid)])
				lines.append("容量 %d/%d" % [items.size(), max_slots])
	else:
		var cidx := sheet_page - 1
		if cidx < 0 or cidx >= companion_list.size():
			lines.append("[b]同行者資料[/b]")
			lines.append("目前沒有可顯示的同行者。")
		else:
			var comp: Dictionary = companion_list[cidx]
			var ca: Dictionary = comp.get("attrs", {})
			lines.append("[b][color=#90be6d]同行者資料（%d/%d）[/color][/b]" % [cidx+1, companion_list.size()])
			var cp := str(comp.get("portrait", ""))
			if cp != "":
				lines.append(_portrait_bbcode(cp, 210))
			lines.append("姓名：%s" % str(comp.get("name", "同行者")))
			lines.append("身分：%s" % str(comp.get("role", comp.get("occupation_name", "同行者"))))
			lines.append("HP %d/%d  SAN %d/%d  MP %d/%d  LUCK %d" % [
				int(comp.get("hp",0)), int(comp.get("max_hp",0)),
				int(comp.get("san",0)), int(comp.get("max_san",0)),
				int(comp.get("mp",0)), int(comp.get("max_mp", int(floor(int(ca.get("POW",50))/5.0)))),
				int(comp.get("luck", int(ca.get("LUCK",0))))
			])
			lines.append("")
			lines.append("[b]屬性[/b]")
			for k in ATTR_NAMES:
				lines.append("%s %s: %d" % [k, ATTR_ZH.get(k,k), int(ca.get(k,0))])
			lines.append("")
			lines.append("[b]技能[/b]")
			var cskills: Dictionary = comp.get("skills", {})
			var ckeys := cskills.keys()
			ckeys.sort()
			if ckeys.is_empty():
				lines.append("（無）")
			else:
				for sk in ckeys:
					lines.append("%s: %d" % [str(sk), int(cskills.get(sk,0))])
			lines.append("")
			lines.append("[b]裝備/物品[/b]")
			var ceq: Dictionary = comp.get("equipment", {})
			lines.append("武器：%s" % _weapon_display_name(str(ceq.get("weapon", comp.get("equipped_weapon","unarmed")))))
			var cbody := str(ceq.get("armor_body", ""))
			var chead := str(ceq.get("armor_head", ""))
			lines.append("身體防具：%s" % (_armor_display_name(cbody) if cbody != "" else "（無）"))
			lines.append("頭部防具：%s" % (_armor_display_name(chead) if chead != "" else "（無）"))
			var citems: Array = comp.get("items", [])
			if citems.is_empty():
				lines.append("背包：（空）")
			else:
				lines.append("背包：")
				for i in range(citems.size()):
					lines.append("%d. %s" % [i+1, _gear_display_name(str(citems[i]))])

	sheet_text.text = "\n".join(lines)
	sheet_window.title = "人物資料"
	if not sheet_window.visible:
		sheet_window.popup_centered(Vector2i(760, 600))
	else:
		sheet_window.grab_focus()

func _return_to_original_interface() -> void:
	if bool(combat_state.get("active", false)):
		_combat_round()
		return
	if phase == Phase.PLAY:
		if _is_map_scenario() and not house_map_state.is_empty():
			_show_house_map()
		else:
			_redisplay_current_event()
		return
	if phase == Phase.CREATION:
		_show_creation(true)
		return
	if phase == Phase.INTERLUDE:
		_show_interlude_menu()
		return
	_show_title()

func _show_weapon_panel() -> void:
	if investigator.is_empty():
		_log("[b]裝備/道具[/b]\n目前尚未建立或選擇調查員。")
		return
	if equip_window == null or equip_content == null:
		return
	_ensure_inventory_state()

	var eqw := str(investigator.get("equipped_weapon", "unarmed"))
	var owned: Array = investigator.get("weapons", [])
	var owned_armors: Array = investigator.get("armors", [])
	var eq: Dictionary = investigator.get("equipment", {})
	var items: Array = investigator.get("items", [])
	var max_slots := int(investigator.get("max_item_slots", 12))
	var eq_head_id := str(eq.get("armor_head", ""))
	var eq_body_id := str(eq.get("armor_body", ""))
	var can_switch := true
	if bool(combat_state.get("active", false)):
		can_switch = false
	elif phase == Phase.PLAY:
		can_switch = (not house_map_state.is_empty() and _is_map_scenario())

	for c in equip_content.get_children():
		c.queue_free()

	# tabs
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	equip_content.add_child(tabs)
	var tab_player := Button.new()
	tab_player.text = "調查員"
	tab_player.custom_minimum_size = Vector2(120, 36)
	_style_button(tab_player, Color("#6b7a4f") if equip_panel_tab == "player" else Color("#445066"))
	tab_player.pressed.connect(func():
		equip_panel_tab = "player"
		_show_weapon_panel()
	)
	tabs.add_child(tab_player)
	if not companions.is_empty():
		_sync_primary_companion()
		for i in range(companions.size()):
			var cd: Dictionary = companions[i]
			var cid := str(cd.get("id", ""))
			var cname_tab := str(cd.get("name", "同行者%d" % (i+1)))
			var btab := Button.new()
			btab.text = cname_tab
			btab.custom_minimum_size = Vector2(140, 36)
			var selected_tab := (equip_panel_tab == cid)
			_style_button(btab, Color("#4f7899") if selected_tab else Color("#445066"))
			btab.pressed.connect(func(_cid=cid, idx=i):
				equip_panel_tab = _cid
				companion_selected_index = idx
				_sync_primary_companion()
				_show_weapon_panel()
			)
			tabs.add_child(btab)
		var found_tab := (equip_panel_tab == "player")
		for cd2 in companions:
			if str((cd2 as Dictionary).get("id","")) == equip_panel_tab:
				found_tab = true
				break
		if not found_tab:
			equip_panel_tab = "player"

	var _make_section := func(title: String, accent: Color) -> VBoxContainer:
		var panel := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#162231")
		sb.border_color = accent
		sb.border_width_left = 3
		sb.border_width_top = 1
		sb.border_width_right = 1
		sb.border_width_bottom = 1
		sb.set_corner_radius_all(8)
		panel.add_theme_stylebox_override("panel", sb)
		equip_content.add_child(panel)
		var m := MarginContainer.new()
		m.add_theme_constant_override("margin_left", 12)
		m.add_theme_constant_override("margin_right", 12)
		m.add_theme_constant_override("margin_top", 10)
		m.add_theme_constant_override("margin_bottom", 10)
		panel.add_child(m)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		m.add_child(vb)
		var t := Label.new()
		t.text = title
		t.add_theme_font_size_override("font_size", 17)
		t.add_theme_color_override("font_color", accent)
		vb.add_child(t)
		return vb

	var _add_info := func(parent: VBoxContainer, text: String, color: Color = Color("#dce6ef"), size: int = 14) -> void:
		var l := Label.new()
		l.text = text
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", size)
		l.add_theme_color_override("font_color", color)
		parent.add_child(l)

	if equip_panel_tab == "player":
		# status
		var status_sec: VBoxContainer = _make_section.call("目前狀態", Color("#f4d35e"))
		_add_info.call(status_sec, "調查員：%s  |  職業：%s" % [str(investigator.get("name","")), str(investigator.get("occupation_name", investigator.get("occupation","")))], Color("#e8dcc0"), 15)
		_ensure_investigator_finances()
		var _fin_prof2 := _current_finance_profile()
		_add_info.call(status_sec, "信用評級：%d（範圍 %d-%d）" % [_credit_rating_value(), _credit_rating_min(), _credit_rating_max()], Color("#dce6ef"), 14)
		_add_info.call(status_sec, "現金 $%d｜資產 $%d" % [_cash(), _assets_value()], Color("#dce6ef"), 14)
		if not can_switch:
			var reason := "戰鬥中無法切換裝備。" if bool(combat_state.get("active", false)) else "目前僅供檢視裝備資訊，請在地圖/非戰鬥狀態切換裝備。"
			_add_info.call(status_sec, reason, Color("#f4a261"), 14)

		# slots
		var slots_sec: VBoxContainer = _make_section.call("裝備欄位", Color("#90be6d"))
		var wname := _weapon_display_name(str(eq.get("weapon", eqw)))
		_add_info.call(slots_sec, "武器：%s" % wname)
		# body armor
		if eq_body_id == "":
			_add_info.call(slots_sec, "身體護甲：（空）")
		else:
			var eab := _get_armor(eq_body_id)
			if eab.is_empty():
				_add_info.call(slots_sec, "身體護甲：%s" % eq_body_id)
			else:
				_add_info.call(slots_sec, "身體護甲：%s（護甲值 %d，%s）" % [str(eab.get("name","")), int(eab.get("armor",0)), str(eab.get("type",""))])
				_add_info.call(slots_sec, "備註：%s" % str(eab.get("notes","")), Color("#adb5bd"), 13)
		# head armor
		if eq_head_id == "":
			_add_info.call(slots_sec, "頭部護甲：（空）")
		else:
			var eah := _get_armor(eq_head_id)
			if eah.is_empty():
				_add_info.call(slots_sec, "頭部護甲：%s" % eq_head_id)
			else:
				_add_info.call(slots_sec, "頭部護甲：%s（護甲值 %d，%s）" % [str(eah.get("name","")), int(eah.get("armor",0)), str(eah.get("type",""))])
				_add_info.call(slots_sec, "備註：%s" % str(eah.get("notes","")), Color("#adb5bd"), 13)
		_add_info.call(slots_sec, "飾品：%s" % (str(eq.get("accessory","")) if str(eq.get("accessory","")) != "" else "（空）"))

		# weapons
		var wep_sec: VBoxContainer = _make_section.call("持有武器", Color("#7aa2b8"))
		for wid in owned:
			var w := _get_weapon(str(wid))
			if w.is_empty():
				continue
			var wid_s := str(wid)
			var is_eq := wid_s == eqw
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			wep_sec.add_child(row)
			var info_v := VBoxContainer.new()
			info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_v.add_theme_constant_override("separation", 2)
			row.add_child(info_v)
			_add_info.call(info_v, "%s%s" % [str(w.get("name","")), "（已裝備）" if is_eq else ""], Color("#ffd166") if is_eq else Color("#dce6ef"), 15)
			_add_info.call(info_v, "技能:%s  傷害:%s  射程:%s" % [str(w.get("skill","")), str(w.get("damage","")), str(w.get("base_range",""))], Color("#adb5bd"), 13)
			var btn := Button.new()
			btn.text = "已裝備" if is_eq else "裝備"
			btn.disabled = is_eq or (not can_switch)
			btn.custom_minimum_size = Vector2(96, 34)
			_style_button(btn, Color("#5f8f5b") if not is_eq else Color("#555555"))
			btn.pressed.connect(func(id=wid_s): _equip_weapon(id))
			row.add_child(btn)
			if not companions.is_empty():
				var can_give_w := (not is_eq) and wid_s != "unarmed"
				var give_w := OptionButton.new()
				give_w.custom_minimum_size = Vector2(140, 34)
				give_w.add_item("給予隊友…", 0)
				give_w.set_item_metadata(0, "")
				give_w.set_item_disabled(0, true)
				for ci in range(companions.size()):
					var cd: Dictionary = companions[ci]
					give_w.add_item(str(cd.get("name", "隊友%d" % (ci+1))), ci + 1)
					give_w.set_item_metadata(ci + 1, str(cd.get("id", "")))
				give_w.selected = 0
				give_w.disabled = (not can_give_w) or companions.is_empty()
				give_w.item_selected.connect(func(idx, id=wid_s, ob=give_w):
					if idx <= 0:
						return
					var cid := str(ob.get_item_metadata(idx))
					ob.selected = 0
					_transfer_item_player_to_companion_to_id(id, cid)
				)
				row.add_child(give_w)

		# armors
		var arm_sec: VBoxContainer = _make_section.call("持有防具", Color("#c9a86a"))
		if owned_armors.is_empty():
			_add_info.call(arm_sec, "（無）", Color("#adb5bd"))
		else:
			for aid in owned_armors:
				var a := _get_armor(str(aid))
				if a.is_empty():
					continue
				var aid_s := str(aid)
				var eq_slot := ""
				if aid_s == eq_head_id:
					eq_slot = "head"
				elif aid_s == eq_body_id:
					eq_slot = "body"
				var is_eq_a := eq_slot != ""
				var eq_label := ""
				if eq_slot == "head":
					eq_label = "（已裝備-頭部）"
				elif eq_slot == "body":
					eq_label = "（已裝備-身體）"
				var row_a := HBoxContainer.new()
				row_a.add_theme_constant_override("separation", 10)
				arm_sec.add_child(row_a)
				var info_a := VBoxContainer.new()
				info_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				info_a.add_theme_constant_override("separation", 2)
				row_a.add_child(info_a)
				_add_info.call(info_a, "%s%s" % [str(a.get("name","")), eq_label], Color("#ffd166") if is_eq_a else Color("#dce6ef"), 15)
				_add_info.call(info_a, "護甲:%d  類型:%s" % [int(a.get("armor",0)), str(a.get("type",""))], Color("#adb5bd"), 13)
				_add_info.call(info_a, str(a.get("notes","")), Color("#8fa3b5"), 12)
				var btn_a := Button.new()
				btn_a.text = "已裝備" if is_eq_a else "裝備"
				btn_a.disabled = is_eq_a or (not can_switch)
				btn_a.custom_minimum_size = Vector2(96, 34)
				_style_button(btn_a, Color("#5f8f5b") if not is_eq_a else Color("#555555"))
				btn_a.pressed.connect(func(id=aid_s): _equip_armor(id))
				row_a.add_child(btn_a)
				if not companions.is_empty():
					var give_a := OptionButton.new()
					give_a.custom_minimum_size = Vector2(140, 34)
					give_a.add_item("給予隊友…", 0)
					give_a.set_item_metadata(0, "")
					give_a.set_item_disabled(0, true)
					for ci in range(companions.size()):
						var cd: Dictionary = companions[ci]
						give_a.add_item(str(cd.get("name", "隊友%d" % (ci+1))), ci + 1)
						give_a.set_item_metadata(ci + 1, str(cd.get("id", "")))
					give_a.selected = 0
					give_a.disabled = is_eq_a or companions.is_empty()
					give_a.item_selected.connect(func(idx, id=aid_s, ob=give_a):
						if idx <= 0:
							return
						var cid := str(ob.get_item_metadata(idx))
						ob.selected = 0
						_transfer_item_player_to_companion_to_id(id, cid)
					)
					row_a.add_child(give_a)
			if eq_body_id != "":
				var unequip_body_btn := Button.new()
				unequip_body_btn.text = "卸下身體護甲"
				unequip_body_btn.disabled = not can_switch
				unequip_body_btn.custom_minimum_size = Vector2(0, 36)
				_style_button(unequip_body_btn, Color("#8a5a5a"))
				unequip_body_btn.pressed.connect(func(): _equip_armor("", "body"))
				arm_sec.add_child(unequip_body_btn)
			if eq_head_id != "":
				var unequip_head_btn := Button.new()
				unequip_head_btn.text = "卸下頭部護甲"
				unequip_head_btn.disabled = not can_switch
				unequip_head_btn.custom_minimum_size = Vector2(0, 36)
				_style_button(unequip_head_btn, Color("#8a5a5a"))
				unequip_head_btn.pressed.connect(func(): _equip_armor("", "head"))
				arm_sec.add_child(unequip_head_btn)

		# items
		var item_sec: VBoxContainer = _make_section.call("道具欄位（%d/%d）" % [items.size(), max_slots], Color("#b497d6"))
		if items.is_empty():
			_add_info.call(item_sec, "（空）", Color("#adb5bd"))
		else:
			for i in range(items.size()):
				var iid := str(items[i])
				var g := _get_gear(iid)
				var row_i := HBoxContainer.new()
				row_i.add_theme_constant_override("separation", 8)
				item_sec.add_child(row_i)
				var idx_l := Label.new()
				idx_l.text = "%d." % (i + 1)
				idx_l.custom_minimum_size = Vector2(28, 0)
				idx_l.add_theme_color_override("font_color", Color("#8fa3b5"))
				row_i.add_child(idx_l)
				var info_i := VBoxContainer.new()
				info_i.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				info_i.add_theme_constant_override("separation", 1)
				row_i.add_child(info_i)
				var is_key_item := _is_key_progress_item(iid)
				if g.is_empty():
					var iname := _gear_display_name(iid)
					if is_key_item:
						iname += "（關鍵物品）"
					_add_info.call(info_i, iname, Color("#f4d35e") if is_key_item else Color("#dce6ef"), 14)
				else:
					var iname2 := str(g.get("name", iid))
					if is_key_item:
						iname2 += "（關鍵物品）"
					_add_info.call(info_i, iname2, Color("#f4d35e") if is_key_item else Color("#dce6ef"), 14)
					var meta := str(g.get("type",""))
					var notes := str(g.get("notes",""))
					if notes != "":
						meta += "  ·  " + notes
					_add_info.call(info_i, meta, Color("#8fa3b5"), 12)
				if not companions.is_empty():
					var can_give := not is_key_item
					var give_btn := OptionButton.new()
					give_btn.custom_minimum_size = Vector2(140, 34)
					if is_key_item:
						give_btn.add_item("關鍵不可給", 0)
						give_btn.set_item_disabled(0, true)
						give_btn.disabled = true
						give_btn.selected = 0
					else:
						give_btn.add_item("給予隊友…", 0)
						give_btn.set_item_metadata(0, "")
						give_btn.set_item_disabled(0, true)
						for ci in range(companions.size()):
							var cd: Dictionary = companions[ci]
							give_btn.add_item(str(cd.get("name", "隊友%d" % (ci+1))), ci + 1)
							give_btn.set_item_metadata(ci + 1, str(cd.get("id", "")))
						give_btn.selected = 0
						give_btn.disabled = not can_give
						give_btn.item_selected.connect(func(idx, id=iid, ob=give_btn):
							if idx <= 0:
								return
							var cid := str(ob.get_item_metadata(idx))
							ob.selected = 0
							_transfer_item_player_to_companion_to_id(id, cid)
						)
					row_i.add_child(give_btn)
				var discard_btn := Button.new()
				discard_btn.text = "不可丟棄" if is_key_item else "丟棄"
				discard_btn.disabled = is_key_item
				discard_btn.custom_minimum_size = Vector2(84, 34)
				_style_button(discard_btn, Color("#6b6b6b") if is_key_item else Color("#8a4a4a"))
				if not is_key_item:
					discard_btn.pressed.connect(func(idx=i): _warehouse_discard_body_item(idx))
				row_i.add_child(discard_btn)

	# companion
	if equip_panel_tab != "player":
		if companions.is_empty():
			var no_sec: VBoxContainer = _make_section.call("同行者", Color("#a8dadc"))
			_add_info.call(no_sec, "目前沒有同行者。")
		else:
			var tab_idx := -1
			for i in range(companions.size()):
				if str((companions[i] as Dictionary).get("id","")) == equip_panel_tab:
					tab_idx = i
					break
			if tab_idx >= 0:
				companion_selected_index = tab_idx
			_sync_primary_companion()
			_ensure_companion_inventory_state()
			var cname := str(companion.get("name", "同行者"))
			var citems: Array = companion.get("items", [])
			var cws: Array = companion.get("weapons", [])
			var cars: Array = companion.get("armors", [])
			var ceq: Dictionary = companion.get("equipment", {})
			var cmax := int(companion.get("max_item_slots", 8))
			var ceqw := str(ceq.get("weapon", companion.get("equipped_weapon", "unarmed")))
			var ceq_head := str(ceq.get("armor_head", ""))
			var ceq_body := str(ceq.get("armor_body", ""))

			var comp_sec: VBoxContainer = _make_section.call("同行者：%s" % cname, Color("#a8dadc"))
			if companions.size() > 1:
				var sel_row := HBoxContainer.new()
				sel_row.add_theme_constant_override("separation", 8)
				var sel_info := Label.new()
				sel_info.text = "同行者管理（%d/%d）：%s" % [companion_selected_index + 1, companions.size(), cname]
				sel_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sel_info.add_theme_font_size_override("font_size", 14)
				sel_info.add_theme_color_override("font_color", Color("#dce6ef"))
				sel_row.add_child(sel_info)
				var prev_btn := Button.new()
				prev_btn.text = "上一位"
				prev_btn.custom_minimum_size = Vector2(84, 34)
				_style_button(prev_btn, Color("#4f7899"))
				prev_btn.pressed.connect(func():
					companion_selected_index = (companion_selected_index - 1 + companions.size()) % companions.size()
					_sync_primary_companion()
					_show_weapon_panel()
				)
				sel_row.add_child(prev_btn)
				var next_btn := Button.new()
				next_btn.text = "下一位"
				next_btn.custom_minimum_size = Vector2(84, 34)
				_style_button(next_btn, Color("#4f7899"))
				next_btn.pressed.connect(func():
					companion_selected_index = (companion_selected_index + 1) % companions.size()
					_sync_primary_companion()
					_show_weapon_panel()
				)
				sel_row.add_child(next_btn)
				comp_sec.add_child(sel_row)
			_add_info.call(comp_sec, "HP %d/%d  SAN %d/%d  物品欄 %d/%d" % [int(companion.get("hp",0)), int(companion.get("max_hp",0)), int(companion.get("san",0)), int(companion.get("max_san",0)), citems.size(), cmax], Color("#dce6ef"), 14)
			var cwname := _weapon_display_name(ceqw)
			_add_info.call(comp_sec, "武器：%s" % cwname)
			if ceq_body == "":
				_add_info.call(comp_sec, "身體護甲：（空）")
			else:
				var cab := _get_armor(ceq_body)
				_add_info.call(comp_sec, "身體護甲：%s（護甲值 %d）" % [str(cab.get("name", ceq_body)), int(cab.get("armor",0))] if not cab.is_empty() else "身體護甲：%s" % ceq_body)
			if ceq_head == "":
				_add_info.call(comp_sec, "頭部護甲：（空）")
			else:
				var cah := _get_armor(ceq_head)
				_add_info.call(comp_sec, "頭部護甲：%s（護甲值 %d）" % [str(cah.get("name", ceq_head)), int(cah.get("armor",0))] if not cah.is_empty() else "頭部護甲：%s" % ceq_head)

			_add_info.call(comp_sec, "— 持有武器 —", Color("#7aa2b8"), 14)
			for wid in cws:
				var w := _get_weapon(str(wid))
				if w.is_empty(): continue
				var wid_s := str(wid)
				var is_eq := wid_s == ceqw
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				comp_sec.add_child(row)
				var info_v := VBoxContainer.new()
				info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(info_v)
				_add_info.call(info_v, "%s%s" % [str(w.get("name","")), "（已裝備）" if is_eq else ""], Color("#ffd166") if is_eq else Color("#dce6ef"), 14)
				var eqb := Button.new()
				eqb.text = "已裝備" if is_eq else "裝備"
				eqb.disabled = is_eq or (not can_switch)
				eqb.custom_minimum_size = Vector2(72, 32)
				_style_button(eqb, Color("#5f8f5b") if not is_eq else Color("#555555"))
				eqb.pressed.connect(func(id=wid_s): _companion_equip_weapon(id))
				row.add_child(eqb)
				var takeb := Button.new()
				takeb.text = "給主角"
				var can_take_w := (not is_eq) and (wid_s != "unarmed")
				takeb.disabled = not can_take_w
				takeb.custom_minimum_size = Vector2(72, 32)
				_style_button(takeb, Color("#4f7899") if can_take_w else Color("#555555"))
				takeb.pressed.connect(func(id=wid_s): _transfer_item_companion_to_player(id))
				row.add_child(takeb)

			_add_info.call(comp_sec, "— 持有防具 —", Color("#c9a86a"), 14)
			if cars.is_empty():
				_add_info.call(comp_sec, "（無）", Color("#adb5bd"), 13)
			for aid in cars:
				var a := _get_armor(str(aid))
				if a.is_empty(): continue
				var aid_s := str(aid)
				var eq_slot := ""
				if aid_s == ceq_head: eq_slot = "head"
				elif aid_s == ceq_body: eq_slot = "body"
				var is_eq_a := eq_slot != ""
				var eq_label := ""
				if eq_slot == "head": eq_label = "（已裝備-頭部）"
				elif eq_slot == "body": eq_label = "（已裝備-身體）"
				var row_a := HBoxContainer.new()
				row_a.add_theme_constant_override("separation", 8)
				comp_sec.add_child(row_a)
				var info_a := VBoxContainer.new()
				info_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row_a.add_child(info_a)
				_add_info.call(info_a, "%s%s 護甲:%d" % [str(a.get("name","")), eq_label, int(a.get("armor",0))], Color("#ffd166") if is_eq_a else Color("#dce6ef"), 14)
				var eqab := Button.new()
				eqab.text = "已裝備" if is_eq_a else "裝備"
				eqab.disabled = is_eq_a or (not can_switch)
				eqab.custom_minimum_size = Vector2(72, 32)
				_style_button(eqab, Color("#5f8f5b") if not is_eq_a else Color("#555555"))
				eqab.pressed.connect(func(id=aid_s): _companion_equip_armor(id))
				row_a.add_child(eqab)
				var unb := Button.new()
				unb.text = "卸下"
				unb.disabled = (not is_eq_a) or (not can_switch)
				unb.custom_minimum_size = Vector2(56, 32)
				_style_button(unb, Color("#8a5a5a") if is_eq_a else Color("#555555"))
				unb.pressed.connect(func(s=eq_slot): _companion_equip_armor("", s))
				row_a.add_child(unb)
				var takeab := Button.new()
				takeab.text = "給主角"
				takeab.disabled = is_eq_a
				takeab.custom_minimum_size = Vector2(72, 32)
				_style_button(takeab, Color("#4f7899") if not is_eq_a else Color("#555555"))
				takeab.pressed.connect(func(id=aid_s): _transfer_item_companion_to_player(id))
				row_a.add_child(takeab)

			_add_info.call(comp_sec, "— 物品欄 —", Color("#b497d6"), 14)
			if citems.is_empty():
				_add_info.call(comp_sec, "（空）", Color("#adb5bd"), 13)
			else:
				for i in range(citems.size()):
					var iid := str(citems[i])
					var row_i := HBoxContainer.new()
					row_i.add_theme_constant_override("separation", 8)
					comp_sec.add_child(row_i)
					var info_i := VBoxContainer.new()
					info_i.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					row_i.add_child(info_i)
					var is_key_item := _is_key_progress_item(iid)
					var iname := _item_display_name_any(iid)
					if is_key_item: iname += "（關鍵物品）"
					_add_info.call(info_i, iname, Color("#f4d35e") if is_key_item else Color("#dce6ef"), 14)
					var takei := Button.new()
					takei.text = "不可交換" if is_key_item else "給主角"
					takei.disabled = is_key_item
					takei.custom_minimum_size = Vector2(84, 32)
					_style_button(takei, Color("#555555") if is_key_item else Color("#4f7899"))
					if not is_key_item:
						takei.pressed.connect(func(id=iid): _transfer_item_companion_to_player(id))
					row_i.add_child(takei)

	var close_btn := Button.new()
	close_btn.text = "關閉視窗"
	close_btn.custom_minimum_size = Vector2(0, 40)
	_style_button(close_btn, Color("#4f7899"))
	close_btn.pressed.connect(func(): equip_window.hide())
	equip_content.add_child(close_btn)

	equip_window.title = "裝備 / 道具"
	if not equip_window.visible:
		equip_window.popup_centered(Vector2i(980, 680))
	else:
		equip_window.grab_focus()


func _equip_weapon(weapon_id: String) -> void:
	_ensure_weapon_state()
	if _get_weapon(weapon_id).is_empty():
		return
	investigator["equipped_weapon"] = weapon_id
	_log("[color=#90be6d]已裝備武器：%s[/color]" % _weapon_display_name(weapon_id))
	_show_weapon_panel()

func _equip_armor(armor_id: String, slot: String = "") -> void:
	_ensure_inventory_state()
	if armor_id != "" and _get_armor(armor_id).is_empty():
		return
	var owned_armors: Array = investigator.get("armors", [])
	if armor_id != "" and not owned_armors.has(armor_id):
		_log("你尚未擁有這件護甲。")
		_show_weapon_panel()
		return
	var eq: Dictionary = investigator.get("equipment", {})
	if armor_id == "":
		# unequip
		if slot == "head":
			eq["armor_head"] = ""
			_log("[color=#90be6d]已卸下頭部護甲。[/color]")
		elif slot == "body":
			eq["armor_body"] = ""
			_log("[color=#90be6d]已卸下身體護甲。[/color]")
		else:
			# legacy: unequip both body first
			if str(eq.get("armor_body", "")) != "":
				eq["armor_body"] = ""
				_log("[color=#90be6d]已卸下身體護甲。[/color]")
			elif str(eq.get("armor_head", "")) != "":
				eq["armor_head"] = ""
				_log("[color=#90be6d]已卸下頭部護甲。[/color]")
			else:
				_log("[color=#90be6d]目前沒有已裝備的護甲。[/color]")
		investigator["equipment"] = eq
		_show_weapon_panel()
		return
	var a := _get_armor(armor_id)
	var atype := str(a.get("type", "body"))
	var target_slot := slot
	if target_slot == "":
		target_slot = "head" if atype == "head" else "body"
	if target_slot == "head" and atype != "head":
		_log("[color=#f4a261]這件護甲不能裝備在頭部欄位。[/color]")
		_show_weapon_panel()
		return
	if target_slot == "body" and atype not in ["body", "shield"]:
		_log("[color=#f4a261]這件護甲不能裝備在身體欄位。[/color]")
		_show_weapon_panel()
		return
	var slot_key := "armor_head" if target_slot == "head" else "armor_body"
	eq[slot_key] = armor_id
	investigator["equipment"] = eq
	var slot_name := "頭部" if target_slot == "head" else "身體"
	_log("[color=#90be6d]已裝備%s護甲：%s[/color]（護甲值 %d）" % [slot_name, str(a.get("name","")), int(a.get("armor",0))])
	_show_weapon_panel()

func _clear_title_menu() -> void:
	if title_big_label != null:
		title_big_label.visible = true
	if title_rule_sep != null:
		title_rule_sep.visible = true
	for c in title_menu_box.get_children():
		c.queue_free()

func _add_title_menu_button(text: String, cb: Callable, accent: Color = Color("#3d6a8f"), disabled: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 46)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 16)
	b.disabled = disabled
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_button(b, accent)
	b.pressed.connect(cb)
	title_menu_box.add_child(b)
	return b

func _add_title_menu_label(text: String, size: int = 16, color: Color = UI_TEXT_DIM) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	title_menu_box.add_child(l)
	return l

func _show_title() -> void:
	phase = Phase.TITLE
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	creation_panel.visible = true
	var sc := _get_scenario()
	status_label.text = "目前劇本：%s" % str(sc.get("name", ""))
	title_sub_label.text = "目前劇本：%s" % str(sc.get("name", ""))
	_clear_title_menu()
	_add_title_menu_label(str(sc.get("desc", "")), 15, UI_TEXT_DIM)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	title_menu_box.add_child(spacer)
	if _has_suspended_run():
		_add_title_menu_button("繼續調查（讀取暫存進度）", _resume_suspended_run, Color("#5f8f5b"))
	_add_title_menu_button("選擇劇本", _show_scenario_select, Color("#4f7899"))
	_add_title_menu_button("創建新的調查員", func(): investigator.clear(); creation_name.text = ""; _show_creation(), Color("#4f7899"))
	_add_title_menu_button("選擇已有的調查員", _show_existing_investigators, Color("#4f7899"))
	_add_title_menu_button("墓地", _show_graveyard, Color("#6c757d"))
	_add_title_menu_button("精神療養院", _show_asylum, Color("#7b6d8d"))
	_add_title_menu_button("成就", _show_achievements, Color("#b08968"))
	_add_title_menu_button("資料庫", _show_database, Color("#7f9c96"))
	_add_title_menu_button("遊戲環境設定", _show_settings, Color("#6b7a4f"))
	_add_title_menu_button("說明文件", _show_documents, Color("#8a7a5a"))

func _show_existing_investigators() -> void:
	phase = Phase.SELECT_INV
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	status_label.text = "選擇已有的調查員（%d/%d）" % [saved_investigators.size(), MAX_SLOTS]
	_clear_title_menu()
	_add_title_menu_label("選擇已有的調查員", 28, Color("#e8dcc0"))
	_add_title_menu_label("完成劇本的調查員會自動儲存，可再次挑戰劇本。", 15, Color("#9fb3c8"))
	if saved_investigators.is_empty():
		_add_title_menu_label("目前沒有已儲存的調查員。", 16, Color("#c8d6d8"))
	else:
		for i in range(saved_investigators.size()):
			var it = saved_investigators[i]
			if not (it is Dictionary):
				continue
			var nm := str(it.get("name", "無名"))
			var occ := str(it.get("occupation_name", it.get("occupation","")))
			var done := bool(it.get("completed", false))
			var scn := str(it.get("completed_scenario_name", ""))
			var label := "%s｜%s%s" % [nm, occ, ("｜已完成：" + scn) if done else ""]
			_add_title_menu_button(label, func(idx=i): _select_saved_investigator(idx))
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _select_saved_investigator(idx: int) -> void:
	if idx < 0 or idx >= saved_investigators.size():
		return
	var it = saved_investigators[idx]
	if not (it is Dictionary):
		return
	investigator = (it as Dictionary).duplicate(true)
	_normalize_investigator_credit_rating(investigator)
	_normalize_legacy_skills(investigator)
	_normalize_investigator_finances(investigator)
	# 保留存檔中的狀態（包含 SAN/HP/已成長屬性等），只重算衍生上限欄位
	var saved_hp := int(investigator.get("hp", 1))
	var saved_san := int(investigator.get("san", 1))
	_apply_occupation_skills()
	_clamp_credit_rating()
	_derive_stats()
	investigator["hp"] = clampi(saved_hp, 1, int(investigator.get("max_hp", 1)))
	investigator["san"] = clampi(saved_san, 0, int(investigator.get("max_san", 0)))
	_ensure_inventory_state()
	_update_status()
	_log("[b]已選擇調查員[/b]：%s（%s）。已保留存檔中的 SAN/HP/屬性/技能。你可按「查看人物/NPC資料」確認，或直接開始劇本。" % [str(investigator.get("name","")), str(investigator.get("occupation_name",""))])
	_show_selected_investigator_actions()

func _show_selected_investigator_actions() -> void:
	_clear_title_menu()
	_add_title_menu_label("已選擇調查員", 28, Color("#e8dcc0"))
	if not investigator.is_empty():
		_add_title_menu_label("%s（%s）" % [str(investigator.get("name","")), str(investigator.get("occupation_name",""))], 16, Color("#c8d6d8"))
	_add_title_menu_button("以此調查員開始劇本", _start_game_with_current_investigator, Color("#5f8f5b"))
	_add_title_menu_button("查看人物/NPC資料", _show_investigator_sheet)
	_add_title_menu_button("倉庫", _open_warehouse_window, Color("#8a6f3a"))
	_add_title_menu_button("刪除此調查員存檔", _confirm_delete_selected_investigator, Color("#8a4a4a"))
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _confirm_delete_selected_investigator() -> void:
	if investigator.is_empty():
		return
	var nm := str(investigator.get("name", "未命名"))
	var sid := str(investigator.get("save_id", ""))
	_clear_title_menu()
	_add_title_menu_label("確認刪除調查員存檔", 28, Color("#f4a261"))
	_add_title_menu_label("確定要刪除「%s」的存檔嗎？此操作無法復原。" % nm, 16, Color("#c8d6d8"))
	_add_title_menu_button("確認刪除", func(): _delete_saved_investigator_by_id(sid), Color("#8a4a4a"))
	_add_title_menu_button("取消", _show_selected_investigator_actions, Color("#6b7a4f"))


func _delete_saved_investigator_by_id(save_id: String) -> void:
	if save_id == "":
		_show_existing_investigators()
		return
	var before := saved_investigators.size()
	var kept: Array = []
	for it in saved_investigators:
		if it is Dictionary and str(it.get("save_id","")) == save_id:
			continue
		kept.append(it)
	saved_investigators = kept
	if saved_investigators.size() != before:
		_save_saved_investigators()
		investigator.clear()
	_show_existing_investigators()

func _sync_selected_investigator_save() -> void:
	if investigator.is_empty():
		return
	var sid := str(investigator.get("save_id", ""))
	if sid == "":
		return
	var entry := investigator.duplicate(true)
	for i in range(saved_investigators.size()):
		var it = saved_investigators[i]
		if it is Dictionary and str(it.get("save_id", "")) == sid:
			saved_investigators[i] = entry
			_save_saved_investigators()
			return
	# if not found, do not create here

func _get_any_item_def(item_id: String) -> Dictionary:
	var g := _get_gear(item_id)
	if not g.is_empty():
		var d := g.duplicate(true)
		d["kind"] = "gear"
		if not d.has("price"):
			d["price"] = 0
		return d
	var w := _get_weapon(item_id)
	if not w.is_empty():
		var d2 := w.duplicate(true)
		d2["kind"] = "weapon"
		if not d2.has("price"):
			d2["price"] = int(d2.get("price", 0))
		return d2
	var a := _get_armor(item_id)
	if not a.is_empty():
		var d3 := a.duplicate(true)
		d3["kind"] = "armor"
		if not d3.has("price"):
			d3["price"] = int(d3.get("price", 0))
		return d3
	return {}

func _item_price(item_id: String) -> int:
	var d := _get_any_item_def(item_id)
	return maxi(0, int(d.get("price", 0)))

func _item_display_name_any(item_id: String) -> String:
	var d := _get_any_item_def(item_id)
	if d.is_empty():
		return item_id
	return str(d.get("name", item_id))

func _shop_profile_for_location(lm_id: String) -> Dictionary:
	var profiles := {
		"pharmacy": {"name":"藥局", "items":["first_aid_kit","antiseptic","smelling_salts","bandage"]},
		"general_store": {"name":"雜貨店", "items":["flashlight","kerosene_lamp","lighter_matches","notebook_pencil","magnifying_glass","rope_grappling_hook","whiskey_flask","crowbar"]},
		"hardware_store": {"name":"五金行", "items":["crowbar","lockpick_set","rope_grappling_hook","flashlight","kerosene_lamp","lighter_matches","glass_cutter_suction"]},
		"fish_market": {"name":"魚市場", "items":["lighter_matches","rope_grappling_hook","whiskey_flask","antiseptic","notebook_pencil"]},
		"tailor_shop": {"name":"裁縫店", "items":["thick_winter_coat","notebook_pencil","lighter_matches","rope_grappling_hook"]},
		"old_bookstore": {"name":"舊書店", "items":["notebook_pencil","magnifying_glass","lighter_matches"]},
		"convenience_store_24": {"name":"24小時便利店", "items":["lighter_matches","notebook_pencil","whiskey_flask","bandage","antiseptic","flashlight","smelling_salts"]},
		"nightowl_black_market": {"name":"黑市暗巷", "items":["whiskey_flask","bandage","antiseptic","flashlight","smelling_salts","lockpicks","crowbar","knuckle_duster"]},
		"old_oak_pharmacy": {"name":"老橡樹藥局", "items":["first_aid_kit","antiseptic","smelling_salts","bandage"]},
		"test_weapon_shop": {"name":"免費武器商", "free": true, "items":["small_knife","scalpel","large_knife","large_club","police_baton","stun_gun","chainsaw","revolver_38_9mm","auto_pistol_45","rifle_30_06","shotgun_12_pump","tommy_gun","molotov","hand_grenade","dynamite","pistol_22_short","revolver_32","revolver_357_magnum","revolver_44_magnum","desert_eagle_50ae","rifle_22_bolt","winchester_m1894","lee_enfield_303","elephant_gun_585","m16a2","ak47","barrett_m82","shotgun_sawed_off_12","shotgun_20","shotgun_16","shotgun_10","benelli_m3","mp5","uzi","bar","browning_m1917a1","gatling_1882","bow","crossbow","throwing_knife","throwing_spear","flamethrower","law_rpg7","brass_knuckles","bullwhip","burning_torch","blackjack","hatchet_sickle","knife_medium","garrote","nunchaku","spear","thrown_rock","shuriken","derringer_25","luger_p08","revolver_45","martini_henry_45","moran_air_rifle","shotgun_12_2b","bergmann_mp18","bren_gun","lewis_gun","vickers_303"]},
		"test_item_shop": {"name":"免費道具商", "free": true, "items":[
			"first_aid_kit","antiseptic","smelling_salts","bandage","flashlight","kerosene_lamp","lighter_matches","crowbar","lockpick_set","camera","notebook_pencil","magnifying_glass","rope_grappling_hook","whiskey_flask","thick_winter_coat","ww1_helmet","leather_jacket","glass_cutter_suction","binoculars","disguise_kit","fishing_gear","climbing_gear","fake_id_documents","handcuffs","signal_mirror","chemistry_set","pocket_watch"
		]},
	}
	var p: Dictionary = profiles.get(lm_id, {})
	if p.is_empty():
		return {}
	return p

func _current_shop_profile() -> Dictionary:
	return _shop_profile_for_location(current_shop_location_id)

func _shop_catalog() -> Array:
	var prof := _current_shop_profile()
	var ids: Array = prof.get("items", [])
	var is_free := bool(prof.get("free", false))
	var defaults := {
		"flashlight":30,"kerosene_lamp":40,"lighter_matches":10,"crowbar":25,"lockpick_set":250,"camera":200,
		"first_aid_kit":60,"notebook_pencil":5,"magnifying_glass":30,"rope_grappling_hook":40,"whiskey_flask":20,
		"antiseptic":15,"smelling_salts":12,"bandage":10,"thick_winter_coat":80,"glass_cutter_suction":45
	}
	var out: Array = []
	for raw_id in ids:
		var id := str(raw_id)
		var d := _get_any_item_def(id)
		if d.is_empty():
			if defaults.has(id):
				d = {"id":id, "name":id, "kind":"gear", "price":int(defaults[id])}
			else:
				continue
		if int(d.get("price", 0)) <= 0 and defaults.has(id):
			d["price"] = int(defaults[id])
		if is_free:
			d["price"] = 0
		elif int(d.get("price", 0)) <= 0:
			continue
		out.append(d)
	return out

func _show_shop(lm_id: String = "") -> void:
	if investigator.is_empty():
		return
	if lm_id != "":
		current_shop_location_id = lm_id
	var prof := _current_shop_profile()
	if prof.is_empty():
		_log("[color=#adb5bd]這個地點沒有商店或交易服務。[/color]")
		_show_house_map()
		return
	_ensure_investigator_finances()
	_ensure_inventory_state()
	_clear_choices()
	_log("[b]%s / 交易[/b]\n現金 $%d｜資產 $%d\n這裡只販售本地特色物品。賣出價格為原價的 50%%（向下取整）。" % [str(prof.get("name","商店")), _cash(), _assets_value(), _spending_level()])
	_add_choice("購買物品", _show_shop_buy, false, -1, "", [], Color("#5f8f5b"))
	_add_choice("販賣物品", _show_shop_sell, false, -1, "", [], Color("#8a6f3a"))
	_add_choice("返回", _show_house_map, false, -1, "", [], Color("#6b7a4f"))

func _show_shop_buy() -> void:
	var prof := _current_shop_profile()
	if prof.is_empty():
		_show_house_map()
		return
	_ensure_investigator_finances()
	_clear_choices()
	var _is_free_shop := bool(prof.get("free", false))
	if _is_free_shop:
		_log("[b]%s - 免費補給（點選即可取得）[/b]" % str(prof.get("name","商店")))
	else:
		_log("[b]%s - 購買物品[/b]（現金 $%d）" % [str(prof.get("name","商店")), _cash()])
	for item in _shop_catalog():
		var id := str(item.get("id", ""))
		var nm := str(item.get("name", id))
		var price := int(item.get("price", 0))
		var kind := str(item.get("kind", "gear"))
		var is_free_shop := bool(prof.get("free", false))
		var label := ("%s - 免費" % nm) if is_free_shop else ("%s - $%d" % [nm, price])
		var can_buy := true if is_free_shop else _cash() >= price
		_add_choice(label, func(iid=id, ip=price, ik=kind, inm=nm, free_shop=is_free_shop):
			if not free_shop:
				if not _spend_cash(ip, "購買 %s" % inm):
					_show_shop_buy()
					return
			var ok := false
			if ik == "weapon":
				ok = _grant_weapon(iid)
			elif ik == "armor":
				ok = _grant_armor(iid, false)
			else:
				ok = _grant_gear(iid)
				if not ok:
					ok = _add_inventory_item(iid)
					if ok:
						_log("[color=#90be6d]獲得裝備/道具：%s[/color]" % _item_display_name_any(iid))
			if not ok:
				if not free_shop:
					_add_cash(ip, "購買失敗退款(%s)" % inm)
			_show_shop_buy()
		, not can_buy, -1, "", [], Color("#5f8f5b"))
	_add_choice("返回商店", func(): _show_shop(current_shop_location_id), false, -1, "", [], Color("#6b7a4f"))

func _show_shop_sell() -> void:
	var prof := _current_shop_profile()
	if prof.is_empty():
		_show_house_map()
		return
	_ensure_investigator_finances()
	_ensure_inventory_state()
	_clear_choices()
	_log("[b]%s - 販賣物品[/b]（現金 $%d）\n選擇要販賣的身上物品/武器/護甲。" % [str(prof.get("name","商店")), _cash()])
	var any := false
	var items: Array = investigator.get("items", [])
	for i in range(items.size()):
		var iid := str(items[i])
		var nm := _item_display_name_any(iid)
		var base_price := _item_price(iid)
		var price := int(floor(float(maxi(1, base_price)) * 0.5))
		if base_price <= 0:
			price = 5
		any = true
		_add_choice("賣出物品：%s (+$%d)" % [nm, price], func(idx=i, sid=iid, snm=nm, sp=price):
			var its: Array = investigator.get("items", [])
			if idx < 0 or idx >= its.size() or str(its[idx]) != sid:
				_show_shop_sell(); return
			its.remove_at(idx)
			investigator["items"] = its
			_add_cash(sp, "販賣 %s" % snm)
			_show_shop_sell()
		, false, -1, "", [], Color("#8a6f3a"))
	var owned_w: Array = investigator.get("weapons", [])
	var eqw := str(investigator.get("equipped_weapon", "unarmed"))
	for i in range(owned_w.size()):
		var wid := str(owned_w[i])
		if wid == eqw or wid == "unarmed":
			continue
		var wnm := _weapon_display_name(wid)
		var wp := int(floor(float(maxi(20, _item_price(wid))) * 0.5))
		any = true
		_add_choice("賣出武器：%s (+$%d)" % [wnm, wp], func(idx=i, sid=wid, snm=wnm, sp=wp):
			var ws: Array = investigator.get("weapons", [])
			if idx < 0 or idx >= ws.size() or str(ws[idx]) != sid:
				_show_shop_sell(); return
			if str(investigator.get("equipped_weapon","")) == sid:
				_show_shop_sell(); return
			ws.remove_at(idx)
			investigator["weapons"] = ws
			_add_cash(sp, "販賣武器 %s" % snm)
			_show_shop_sell()
		, false, -1, "", [], Color("#8a6f3a"))
	if not any:
		_log("你沒有可販賣的物品。")
	_add_choice("返回商店", func(): _show_shop(current_shop_location_id), false, -1, "", [], Color("#6b7a4f"))

func _open_warehouse_window() -> void:
	if investigator.is_empty():
		return
	_ensure_inventory_state()
	if warehouse_window == null or warehouse_content == null:
		return
	_refresh_warehouse_window()
	if not warehouse_window.visible:
		warehouse_window.popup_centered(Vector2i(920, 640))
	else:
		warehouse_window.grab_focus()

func _refresh_warehouse_window() -> void:
	if investigator.is_empty() or warehouse_window == null or warehouse_content == null:
		return
	_ensure_inventory_state()
	for c in warehouse_content.get_children():
		c.queue_free()

	var items: Array = investigator.get("items", [])
	var wh: Array = investigator.get("warehouse", [])
	var max_slots := int(investigator.get("max_item_slots", 12))

	var _make_section := func(title: String, accent: Color) -> VBoxContainer:
		var panel := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#162231")
		sb.border_color = accent
		sb.border_width_left = 3
		sb.border_width_top = 1
		sb.border_width_right = 1
		sb.border_width_bottom = 1
		sb.set_corner_radius_all(8)
		panel.add_theme_stylebox_override("panel", sb)
		warehouse_content.add_child(panel)
		var m := MarginContainer.new()
		m.add_theme_constant_override("margin_left", 12)
		m.add_theme_constant_override("margin_right", 12)
		m.add_theme_constant_override("margin_top", 10)
		m.add_theme_constant_override("margin_bottom", 10)
		panel.add_child(m)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		m.add_child(vb)
		var t := Label.new()
		t.text = title
		t.add_theme_font_size_override("font_size", 17)
		t.add_theme_color_override("font_color", accent)
		vb.add_child(t)
		return vb

	var _add_info := func(parent: VBoxContainer, text: String, color: Color = Color("#dce6ef"), size: int = 14) -> void:
		var l := Label.new()
		l.text = text
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", size)
		l.add_theme_color_override("font_color", color)
		parent.add_child(l)

	var header_sec: VBoxContainer = _make_section.call("倉庫管理", Color("#f4d35e"))
	_add_info.call(header_sec, "調查員：%s｜身上 %d/%d｜倉庫 %d/%d" % [str(investigator.get("name","")), items.size(), max_slots, wh.size(), MAX_WAREHOUSE_SLOTS], Color("#e8dcc0"), 15)
	_add_info.call(header_sec, "可將身上物品存入倉庫、從倉庫取出，或丟棄物品。角色死亡時倉庫一併銷毀。", Color("#adb5bd"), 13)

	# body items
	var body_sec: VBoxContainer = _make_section.call("身上物品", Color("#7aa2b8"))
	if items.is_empty():
		_add_info.call(body_sec, "（空）", Color("#adb5bd"))
	else:
		for i in range(items.size()):
			var iid := str(items[i])
			var g := _get_gear(iid)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			body_sec.add_child(row)
			var info_v := VBoxContainer.new()
			info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(info_v)
			var is_key_item := _is_key_progress_item(iid)
			var name := _gear_display_name(iid)
			if is_key_item:
				name += "（關鍵物品）"
			_add_info.call(info_v, "%d. %s" % [i + 1, name], Color("#f4d35e") if is_key_item else Color("#dce6ef"), 14)
			if not g.is_empty():
				_add_info.call(info_v, str(g.get("notes","")), Color("#8fa3b5"), 12)
			var store_btn := Button.new()
			store_btn.text = "存入倉庫"
			store_btn.custom_minimum_size = Vector2(96, 34)
			store_btn.disabled = wh.size() >= MAX_WAREHOUSE_SLOTS
			_style_button(store_btn, Color("#5f8f5b"))
			store_btn.pressed.connect(func(idx=i): _warehouse_store_item(idx))
			row.add_child(store_btn)
			var discard_btn := Button.new()
			discard_btn.text = "不可丟棄" if is_key_item else "丟棄"
			discard_btn.custom_minimum_size = Vector2(84, 34)
			discard_btn.disabled = is_key_item
			_style_button(discard_btn, Color("#6b6b6b") if is_key_item else Color("#8a4a4a"))
			if not is_key_item:
				discard_btn.pressed.connect(func(idx=i): _warehouse_discard_body_item(idx))
			row.add_child(discard_btn)

	# warehouse items
	var wh_sec: VBoxContainer = _make_section.call("倉庫物品", Color("#c9a86a"))
	if wh.is_empty():
		_add_info.call(wh_sec, "（空）", Color("#adb5bd"))
	else:
		for i in range(wh.size()):
			var iid2 := str(wh[i])
			var g2 := _get_gear(iid2)
			var row2 := HBoxContainer.new()
			row2.add_theme_constant_override("separation", 8)
			wh_sec.add_child(row2)
			var info_v2 := VBoxContainer.new()
			info_v2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row2.add_child(info_v2)
			var is_key_item2 := _is_key_progress_item(iid2)
			var wname2 := _gear_display_name(iid2)
			if is_key_item2:
				wname2 += "（關鍵物品）"
			_add_info.call(info_v2, "%d. %s" % [i + 1, wname2], Color("#f4d35e") if is_key_item2 else Color("#dce6ef"), 14)
			if not g2.is_empty():
				_add_info.call(info_v2, str(g2.get("notes","")), Color("#8fa3b5"), 12)
			var take_btn := Button.new()
			take_btn.text = "取出"
			take_btn.custom_minimum_size = Vector2(72, 34)
			take_btn.disabled = items.size() >= max_slots
			_style_button(take_btn, Color("#4f7899"))
			take_btn.pressed.connect(func(idx=i): _warehouse_take_item(idx))
			row2.add_child(take_btn)
			var discard_wh_btn := Button.new()
			discard_wh_btn.text = "不可丟棄" if is_key_item2 else "丟棄"
			discard_wh_btn.custom_minimum_size = Vector2(84, 34)
			discard_wh_btn.disabled = is_key_item2
			_style_button(discard_wh_btn, Color("#6b6b6b") if is_key_item2 else Color("#8a4a4a"))
			if not is_key_item2:
				discard_wh_btn.pressed.connect(func(idx=i): _warehouse_discard_item(idx))
			row2.add_child(discard_wh_btn)

	var close_btn := Button.new()
	close_btn.text = "關閉倉庫"
	close_btn.custom_minimum_size = Vector2(0, 40)
	_style_button(close_btn, Color("#4f7899"))
	close_btn.pressed.connect(func(): warehouse_window.hide())
	warehouse_content.add_child(close_btn)

func _warehouse_store_item(idx: int) -> void:
	_ensure_inventory_state()
	var items: Array = investigator.get("items", [])
	var wh: Array = investigator.get("warehouse", [])
	if idx < 0 or idx >= items.size():
		return
	if wh.size() >= MAX_WAREHOUSE_SLOTS:
		_log("[color=#f4a261]倉庫已滿（%d/%d）。[/color]" % [wh.size(), MAX_WAREHOUSE_SLOTS])
		_refresh_warehouse_window()
		return
	var iid := str(items[idx])
	items.remove_at(idx)
	wh.append(iid)
	investigator["items"] = items
	investigator["warehouse"] = wh
	_sync_selected_investigator_save()
	_log("[color=#90be6d]已將 %s 存入倉庫。[/color]" % _gear_display_name(iid))
	_refresh_warehouse_window()

func _warehouse_take_item(idx: int) -> void:
	_ensure_inventory_state()
	var items: Array = investigator.get("items", [])
	var wh: Array = investigator.get("warehouse", [])
	var max_slots := int(investigator.get("max_item_slots", 12))
	if idx < 0 or idx >= wh.size():
		return
	if items.size() >= max_slots:
		_log("[color=#f4a261]身上道具欄已滿（%d/%d），無法取出。[/color]" % [items.size(), max_slots])
		_refresh_warehouse_window()
		return
	var iid := str(wh[idx])
	wh.remove_at(idx)
	items.append(iid)
	investigator["items"] = items
	investigator["warehouse"] = wh
	_sync_selected_investigator_save()
	_log("[color=#90be6d]已從倉庫取出 %s。[/color]" % _gear_display_name(iid))
	_refresh_warehouse_window()

func _warehouse_discard_item(idx: int) -> void:
	_ensure_inventory_state()
	var wh: Array = investigator.get("warehouse", [])
	if idx < 0 or idx >= wh.size():
		return
	var iid := str(wh[idx])
	if _is_key_progress_item(iid):
		_log("[color=#f4a261]%s 是通關關鍵物品，無法丟棄。[/color]" % _gear_display_name(iid))
		_refresh_warehouse_window()
		return
	wh.remove_at(idx)
	investigator["warehouse"] = wh
	_sync_selected_investigator_save()
	_log("[color=#f4a261]已丟棄倉庫物品：%s。[/color]" % _gear_display_name(iid))
	_refresh_warehouse_window()

func _warehouse_discard_body_item(idx: int) -> void:
	_ensure_inventory_state()
	var items: Array = investigator.get("items", [])
	if idx < 0 or idx >= items.size():
		return
	var iid := str(items[idx])
	if _is_key_progress_item(iid):
		_log("[color=#f4a261]%s 是通關關鍵物品，無法丟棄。[/color]" % _gear_display_name(iid))
		_refresh_warehouse_window()
		if equip_window != null and equip_window.visible:
			_show_weapon_panel()
		return
	items.remove_at(idx)
	investigator["items"] = items
	_sync_selected_investigator_save()
	_log("[color=#f4a261]已丟棄身上物品：%s。[/color]" % _gear_display_name(iid))
	_refresh_warehouse_window()
	if equip_window != null and equip_window.visible:
		_show_weapon_panel()



func _start_game_with_current_investigator() -> void:
	if investigator.is_empty():
		return
	main_v.visible = true
	title_screen.visible = false
	creation_screen.visible = false
	creation_panel.visible = false
	phase = Phase.PLAY
	current_event_index = 0
	escaped = false
	game_minutes = 480  # Day 1 08:00
	companion = {}
	companions = []
	companion_selected_index = 0
	investigator["skill_marks"] = {}
	investigator["creation_complete"] = true
	_normalize_investigator_credit_rating(investigator)
	_clamp_credit_rating()
	_ensure_investigator_finances()
	_ensure_inventory_state()
	_apply_occupation_starting_gear()
	if not _has_light_source():
		_grant_gear("flashlight")
	var owned_armors: Array = investigator.get("armors", [])
	if owned_armors.is_empty():
		owned_armors.append("thick_winter_coat")
		investigator["armors"] = owned_armors
		_log("[color=#90be6d]獲得防具：%s[/color]（護甲 1，日常防護）" % _armor_display_name("thick_winter_coat"))
		var eq: Dictionary = investigator.get("equipment", {})
		if str(eq.get("armor_body", "")) == "":
			eq["armor_body"] = "thick_winter_coat"
			investigator["equipment"] = eq
	_build_event_queue()
	if selected_scenario_id == "combat_test_range":
		_spawn_combat_test_companions()
	_log_with_portrait(_get_investigator_portrait(), "[b]調查開始[/b]\n%s（%s）進入劇本《%s》。" % [str(investigator.get("name","")), str(investigator.get("occupation_name","")), str(_get_scenario().get("name",""))])
	_update_status()
	_next_event()
func _fate_record_label(it: Dictionary) -> String:
	var nm := str(it.get("name", "無名"))
	var occ := str(it.get("occupation_name", it.get("occupation", "")))
	var scn := str(it.get("fate_scenario_name", ""))
	var t := str(it.get("fate_time_text", ""))
	var parts := [nm]
	if occ != "":
		parts.append(occ)
	if scn != "":
		parts.append(scn)
	if t != "":
		parts.append(t)
	return "｜".join(parts)

func _show_graveyard() -> void:
	phase = Phase.TITLE
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	status_label.text = "墓地（%d/%d）" % [graveyard_records.size(), GRAVEYARD_MAX]
	_clear_title_menu()
	_add_title_menu_label("墓地", 28, Color("#e8dcc0"))
	_add_title_menu_label("死亡角色資料存放處（僅供瀏覽，無法使用）", 15, Color("#9fb3c8"))
	if graveyard_records.is_empty():
		_add_title_menu_label("目前沒有死亡角色紀錄。", 16, Color("#c8d6d8"))
	else:
		for i in range(graveyard_records.size()):
			var it = graveyard_records[i]
			if not (it is Dictionary):
				continue
			_add_title_menu_button(_fate_record_label(it as Dictionary), func(idx=i): _show_fate_record_detail("graveyard", idx), Color("#8d99ae"))
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _show_asylum() -> void:
	phase = Phase.TITLE
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	status_label.text = "精神療養院（%d/%d）" % [asylum_records.size(), ASYLUM_MAX]
	_clear_title_menu()
	_add_title_menu_label("精神療養院", 28, Color("#e8dcc0"))
	_add_title_menu_label("SAN 歸零瘋狂角色資料存放處（僅供瀏覽，無法使用）", 15, Color("#9fb3c8"))
	if asylum_records.is_empty():
		_add_title_menu_label("目前沒有瘋狂角色紀錄。", 16, Color("#c8d6d8"))
	else:
		for i in range(asylum_records.size()):
			var it = asylum_records[i]
			if not (it is Dictionary):
				continue
			_add_title_menu_button(_fate_record_label(it as Dictionary), func(idx=i): _show_fate_record_detail("asylum", idx), Color("#8d99ae"))
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _show_fate_record_detail(kind: String, idx: int) -> void:
	var arr: Array = graveyard_records if kind == "graveyard" else asylum_records
	if idx < 0 or idx >= arr.size():
		return
	var it = arr[idx]
	if not (it is Dictionary):
		return
	var rec: Dictionary = it
	phase = Phase.TITLE
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	var title := "墓地" if kind == "graveyard" else "精神療養院"
	status_label.text = "%s - 角色資料" % title
	_clear_title_menu()
	_add_title_menu_label(title + " - 角色資料", 26, Color("#e8dcc0"))
	_add_title_menu_label("僅供瀏覽，無法使用。", 14, Color("#f4a261"))

	var nm := str(rec.get("name", "無名"))
	var occ := str(rec.get("occupation_name", rec.get("occupation", "")))
	var scn := str(rec.get("fate_scenario_name", ""))
	var t := str(rec.get("fate_time_text", ""))
	_add_title_menu_label("姓名：%s" % nm, 16, UI_TEXT_DIM)
	if occ != "":
		_add_title_menu_label("職業：%s" % occ, 16, UI_TEXT_DIM)
	if scn != "":
		_add_title_menu_label("劇本：%s" % scn, 16, UI_TEXT_DIM)
	if t != "":
		_add_title_menu_label("時間：%s" % t, 16, UI_TEXT_DIM)

	var attrs: Dictionary = rec.get("attrs", {})
	if not attrs.is_empty():
		var attr_keys := ["STR","CON","DEX","INT","POW","APP","SIZ","EDU","LUK"]
		var parts: Array = []
		for k in attr_keys:
			if attrs.has(k):
				parts.append("%s %s" % [k, str(attrs.get(k))])
		if not parts.is_empty():
			_add_title_menu_label("屬性：%s" % " / ".join(parts), 14, Color("#c8d6d8"))

	_add_title_menu_label("HP %s/%s   SAN %s/%s   MP %s/%s" % [
		str(rec.get("hp", "?")), str(rec.get("max_hp", "?")),
		str(rec.get("san", "?")), str(rec.get("max_san", "?")),
		str(rec.get("mp", "?")), str(rec.get("max_mp", "?"))
	], 14, Color("#c8d6d8"))

	var reason := str(rec.get("fate_reason", ""))
	if reason != "":
		_add_title_menu_label("結局紀錄：", 15, Color("#9fb3c8"))
		_add_title_menu_label(reason, 13, Color("#adb5bd"))

	if kind == "graveyard":
		_add_title_menu_button("返回墓地", _show_graveyard, Color("#6b7a4f"))
	else:
		_add_title_menu_button("返回精神療養院", _show_asylum, Color("#6b7a4f"))
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _show_scenario_select() -> void:
	phase = Phase.SELECT_SCENARIO
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	status_label.text = "選擇劇本"
	_clear_title_menu()
	if title_big_label != null:
		title_big_label.visible = false
	if title_rule_sep != null:
		title_rule_sep.visible = false
	if title_sub_label != null:
		title_sub_label.text = ""
	_add_title_menu_label("選擇劇本", 28, Color("#e8dcc0"))
	for s in _scenario_list():
		var sid := str(s.get("id", ""))
		var nm := str(s.get("name", ""))
		var desc := str(s.get("desc", ""))
		var prefix := "✓ " if sid == selected_scenario_id else ""
		_add_title_menu_button(prefix + nm, func(id=sid): _select_scenario(id), Color("#5f8f5b") if sid == selected_scenario_id else Color("#4f7899"))
		_add_title_menu_label(desc, 14, Color("#9fb3c8"))
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _select_scenario(id: String) -> void:
	selected_scenario_id = id
	_show_scenario_select()

func _show_settings() -> void:
	phase = Phase.SETTINGS
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	status_label.text = "遊戲環境設定"
	_clear_title_menu()
	_add_title_menu_label("遊戲環境設定", 28, Color("#e8dcc0"))
	_add_title_menu_button("規則提示：%s" % ("開啟" if settings.get("show_rule_hints", true) else "關閉"), func():
		settings["show_rule_hints"] = not bool(settings.get("show_rule_hints", true))
		_show_settings()
	)
	_add_title_menu_button("快速文字模式：%s" % ("開啟" if settings.get("fast_text", false) else "關閉"), func():
		settings["fast_text"] = not bool(settings.get("fast_text", false))
		_show_settings()
	)
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _on_doc_back_pressed() -> void:
	if doc_back_action.is_valid():
		doc_back_action.call()
	else:
		_show_title()

func _set_doc_back(text: String, cb: Callable) -> void:
	if doc_back_button != null:
		doc_back_button.text = text
		_style_button(doc_back_button, Color("#6b7a4f"))
	doc_back_action = cb

func _show_database() -> void:
	phase = Phase.TITLE
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	_set_doc_back("返回標題", _show_title)
	status_label.text = "資料庫"
	title_sub_label.text = "資料庫：查看目前已有的物品、裝備、NPC 與敵人資料。"
	_clear_title_menu()
	_add_title_menu_label("資料庫", 28, Color("#e8dcc0"))
	_add_title_menu_label("選擇要查看的分類。新增項目時請同步更新對應資料庫常數（見 godot-game-database skill）。", 14, Color("#9fb3c8"))
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	title_menu_box.add_child(spacer)
	_add_title_menu_button("一般物品", func(): _show_database_category("general_items"), Color("#6a8f8a"))
	_add_title_menu_button("武器裝備", func(): _show_database_category("weapons_armor"), Color("#8f7a5a"))
	_add_title_menu_button("關鍵物品", func(): _show_database_category("key_items"), Color("#b08968"))
	_add_title_menu_button("重要 NPC", func(): _show_database_category("npcs"), Color("#7a8f6a"))
	_add_title_menu_button("敵人", func(): _show_database_category("enemies"), Color("#8f5a5a"))
	_add_title_menu_button("法術", func(): _show_database_category("spells"), Color("#6f7fb3"))
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _show_database_category(category: String) -> void:
	phase = Phase.DOCS
	main_v.visible = false
	title_screen.visible = false
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = true
	_set_doc_back("返回資料庫", _show_database)
	var title := "資料庫"
	var body := ""
	match category:
		"general_items":
			title = "資料庫 - 一般物品"
			body = _build_db_general_items()
		"weapons_armor":
			title = "資料庫 - 武器裝備"
			body = _build_db_weapons_armor()
		"key_items":
			title = "資料庫 - 關鍵物品"
			body = _build_db_key_items()
		"npcs":
			title = "資料庫 - 重要 NPC"
			body = _build_db_npcs()
		"enemies":
			title = "資料庫 - 敵人"
			body = _build_db_enemies()

		"spells":
			title = "資料庫 - 法術"
			body = _build_db_spells()
		_:
			body = "（未知分類）"
	if doc_title_label != null:
		doc_title_label.text = title
	if doc_body != null:
		doc_body.text = body
	status_label.text = title

func _build_db_general_items() -> String:
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]一般物品[/color][/b]")
	lines.append("非關鍵的一般物品、工具、醫療品與消耗品。資料來源：GEAR_DATABASE（key_item != true）。")
	lines.append("")
	var count := 0
	for g in GEAR_DATABASE:
		if bool(g.get("key_item", false)):
			continue
		count += 1
		var gname := str(g.get("name", g.get("id", "?")))
		var gtype := str(g.get("type", ""))
		var notes := str(g.get("notes", ""))
		var price := int(g.get("price", 0))
		lines.append("[b][color=#7dcfff]%d. %s[/color][/b] [color=#adb5bd](%s)[/color]" % [count, gname, str(g.get("id",""))])
		var meta: Array[String] = []
		if gtype != "": meta.append("類型：%s" % gtype)
		if price > 0: meta.append("參考價格：$%d" % price)
		if not meta.is_empty():
			lines.append("  " + " | ".join(meta))
		if notes != "":
			lines.append("  %s" % notes)
		lines.append("")
	if count == 0:
		lines.append("（目前無資料）")
	return "\n".join(lines)

func _build_db_weapons_armor() -> String:
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]武器[/color][/b]")
	lines.append("資料來源：WEAPON_DATABASE。")
	lines.append("")
	for i in range(WEAPON_DATABASE.size()):
		var w: Dictionary = WEAPON_DATABASE[i]
		lines.append("[b][color=#7dcfff]%d. %s[/color][/b] [color=#adb5bd](%s)[/color]" % [i + 1, str(w.get("name","")), str(w.get("id",""))])
		var meta: Array[String] = []
		meta.append("類別：%s" % str(w.get("category","")))
		meta.append("技能：%s" % str(w.get("skill","")))
		meta.append("傷害：%s" % str(w.get("damage","")))
		if str(w.get("base_range","")) != "":
			meta.append("射程：%s" % str(w.get("base_range","")))
		if str(w.get("attacks_per_round","")) != "":
			meta.append("攻擊次數：%s" % str(w.get("attacks_per_round","")))
		if bool(w.get("penetration", false)):
			meta.append("貫穿：是")
		if str(w.get("ammo","")) != "":
			meta.append("彈藥：%s" % str(w.get("ammo","")))
		if str(w.get("malfunction","")) != "":
			meta.append("故障值：%s" % str(w.get("malfunction","")))
		lines.append("  " + " | ".join(meta))
		var notes := str(w.get("notes",""))
		if notes != "":
			lines.append("  備註：%s" % notes)
		lines.append("")
	lines.append("[b][color=#f4d35e]防具[/color][/b]")
	lines.append("資料來源：ARMOR_DATABASE。")
	lines.append("")
	for i in range(ARMOR_DATABASE.size()):
		var a: Dictionary = ARMOR_DATABASE[i]
		lines.append("[b][color=#7dcfff]%d. %s[/color][/b] [color=#adb5bd](%s)[/color]" % [i + 1, str(a.get("name","")), str(a.get("id",""))])
		var meta: Array[String] = []
		meta.append("護甲：%d" % int(a.get("armor", 0)))
		meta.append("類型：%s" % str(a.get("type","")))
		lines.append("  " + " | ".join(meta))
		var notes := str(a.get("notes",""))
		if notes != "":
			lines.append("  %s" % notes)
		lines.append("")
	return "\n".join(lines)

func _build_db_key_items() -> String:
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]關鍵物品[/color][/b]")
	lines.append("劇本進度/信物類關鍵物品。資料來源：GEAR_DATABASE（key_item == true）。")
	lines.append("")
	var count := 0
	for g in GEAR_DATABASE:
		if not bool(g.get("key_item", false)):
			continue
		count += 1
		lines.append("[b][color=#7dcfff]%d. %s[/color][/b] [color=#adb5bd](%s)[/color]" % [count, str(g.get("name","")), str(g.get("id",""))])
		var meta: Array[String] = []
		var gtype := str(g.get("type",""))
		if gtype != "":
			meta.append("類型：%s" % gtype)
		if not meta.is_empty():
			lines.append("  " + " | ".join(meta))
		var notes := str(g.get("notes",""))
		if notes != "":
			lines.append("  %s" % notes)
		lines.append("")
	if count == 0:
		lines.append("（目前無資料）")
	return "\n".join(lines)

func _build_db_npcs() -> String:
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]重要 NPC[/color][/b]")
	lines.append("資料來源：NPC_DATABASE。新增重要劇情 NPC 時請同步新增。")
	lines.append("")
	for i in range(NPC_DATABASE.size()):
		var n: Dictionary = NPC_DATABASE[i]
		lines.append("[b][color=#7dcfff]%d. %s[/color][/b] [color=#adb5bd](%s)[/color]" % [i + 1, str(n.get("name","")), str(n.get("id",""))])
		var meta: Array[String] = []
		if str(n.get("role","")) != "":
			meta.append("身份：%s" % str(n.get("role","")))
		if str(n.get("scenario","")) != "":
			meta.append("劇本：%s" % str(n.get("scenario","")))
		if not meta.is_empty():
			lines.append("  " + " | ".join(meta))
		var desc := str(n.get("desc",""))
		if desc != "":
			lines.append("  %s" % desc)
		lines.append("")
	if NPC_DATABASE.is_empty():
		lines.append("（目前無資料）")
	return "\n".join(lines)

func _build_db_spells() -> String:
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]法術[/color][/b]")
	lines.append("資料來源：SPELL_DATABASE（玩家可學習/施放的法術清單）。")
	lines.append("")
	for i in range(SPELL_DATABASE.size()):
		var sp: Dictionary = SPELL_DATABASE[i]
		lines.append("[b][color=#7dcfff]%d. %s[/color][/b] [color=#adb5bd](%s)[/color]" % [i + 1, str(sp.get("name","")), str(sp.get("id",""))])
		var meta: Array[String] = []
		meta.append("分類：%s" % str(sp.get("category","")))
		meta.append("消耗：%s" % _spell_cost_text(sp))
		meta.append("施法：%s" % str(sp.get("cast_time","")))
		meta.append("對抗：%s" % str(sp.get("opposed","")))
		var learn: Variant = sp.get("learn_san_loss", 0)
		if typeof(learn) == TYPE_STRING:
			meta.append("學習理智損失：%s" % str(learn))
		else:
			meta.append("學習理智損失：%d" % int(learn))
		var learn_hours := int(sp.get("learn_hours", 0))
		if learn_hours > 0:
			meta.append("學習時間：%d 小時" % learn_hours)
		lines.append("  " + " | ".join(meta))
		var desc := str(sp.get("desc",""))
		if desc != "":
			lines.append("  %s" % desc)
		lines.append("")
	if SPELL_DATABASE.is_empty():
		lines.append("（目前無資料）")
	return "\n".join(lines)

func _build_db_enemies() -> String:
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]敵人[/color][/b]")
	lines.append("資料來源：MONSTER_DATABASE。")
	lines.append("")
	for i in range(MONSTER_DATABASE.size()):
		var m: Dictionary = MONSTER_DATABASE[i]
		lines.append("[b][color=#7dcfff]%d. %s[/color][/b] [color=#adb5bd](%s)[/color]" % [i + 1, str(m.get("name","")), str(m.get("id",""))])
		var meta: Array[String] = []
		if str(m.get("type","")) != "":
			meta.append("類型：%s" % str(m.get("type","")))
		var stats: Dictionary = m.get("stats", {})
		if not stats.is_empty():
			meta.append("HP：%s" % str(stats.get("HP","?")))
		if int(m.get("armor", 0)) > 0:
			meta.append("護甲：%d" % int(m.get("armor", 0)))
		if str(m.get("san_loss","")) != "":
			meta.append("SAN損失：%s" % str(m.get("san_loss","")))
		if not meta.is_empty():
			lines.append("  " + " | ".join(meta))
		var desc := str(m.get("desc",""))
		if desc != "":
			lines.append("  %s" % desc)
		var attacks: Array = m.get("attacks", [])
		if not attacks.is_empty():
			var atks: Array[String] = []
			for atk in attacks:
				if atk is Dictionary:
					atks.append("%s(%s, %s)" % [str(atk.get("name","")), str(atk.get("skill","")), str(atk.get("damage",""))])
			if not atks.is_empty():
				lines.append("  攻擊：" + "、".join(atks))
		var beh := str(m.get("behavior",""))
		if beh != "":
			lines.append("  行為：%s" % beh)
		lines.append("")
	if MONSTER_DATABASE.is_empty():
		lines.append("（目前無資料）")
	return "\n".join(lines)

func _show_documents() -> void:
	phase = Phase.TITLE
	main_v.visible = false
	title_screen.visible = true
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	_set_doc_back("返回標題", _show_title)
	status_label.text = "說明文件"
	_clear_title_menu()
	_add_title_menu_label("說明文件", 28, Color("#e8dcc0"))
	_add_title_menu_label("選擇要查看的說明內容。", 15, Color("#9fb3c8"))
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 6)
	title_menu_box.add_child(spacer)
	_add_title_menu_button("遊戲基本規則與操作說明", _show_doc_basic_rules, Color("#6a8f8a"))
	_add_title_menu_button("屬性與技能說明", _show_doc_attributes_skills, Color("#7a8f6a"))
	_add_title_menu_button("返回標題", _show_title, Color("#6b7a4f"))

func _show_doc_basic_rules() -> void:
	phase = Phase.DOCS
	main_v.visible = false
	title_screen.visible = false
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = true
	_set_doc_back("返回標題", _show_title)
	if doc_title_label != null:
		doc_title_label.text = "遊戲基本規則與操作說明"
	if doc_body != null:
		doc_body.text = _build_basic_rules_doc()
	status_label.text = "說明文件 - 遊戲基本規則與操作說明"

func _build_basic_rules_doc() -> String:
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]遊戲基本流程[/color][/b]")
	lines.append("• 從標題畫面可選擇劇本、創建新調查員、選擇已有的調查員、查看說明文件或調整設定。")
	lines.append("• 創建調查員後分配屬性/職業技能，開始劇本調查。")
	lines.append("• 劇本中透過事件選項、地圖移動、調查地點推進劇情，目標依劇本而定（如舊屋需破除結界並安全離開）。")
	lines.append("")
	lines.append("[b][color=#f4d35e]檢定規則（簡化 CoC 7e 風格）[/color][/b]")
	lines.append("• 一般檢定擲 1D100，結果 <= 目標值為成功。")
	lines.append("• 成功等級：一般成功（<=目標值）、困難成功（<=目標值1/2）、極限成功（<=目標值1/5）。")
	lines.append("• 特殊結果：擲出 1 通常為大成功；擲出 100 通常為大失敗（依規則情境判定）。")
	lines.append("• 部分選項會顯示所需檢定項目；裝備、狀態或情境可能提供加值/懲罰。")
	lines.append("")
	lines.append("[b][color=#f4d35e]戰鬥規則[/color][/b]")
	lines.append("• 戰鬥採回合制，可選擇攻擊、瞄準要害攻擊、施法、移動、閃避、急救或逃跑。")
	lines.append("• 瞄準要害攻擊：命中較難（-20），命中要害時可無視目標護甲並造成額外傷害（可選規則簡化）。")
	lines.append("• 極限成功/大成功：造成貫穿/加劇傷害；敵方極限成功命中頭部時，會以頭部護甲計算減傷。")
	lines.append("• 護甲不疊加：一般攻擊預設命中身體，由身體護甲減傷；命中頭部時由頭部護甲減傷。")
	lines.append("")
	lines.append("[b][color=#f4d35e]HP / SAN / MP[/color][/b]")
	lines.append("• HP 歸零會進入瀕死或昏迷狀態；單次傷害 >= 最大HP 可能直接死亡；重傷有額外風險。")
	lines.append("• SAN 歸零會陷入瘋狂。遭遇恐怖事件、神祕現象或施法可能損失 SAN。")
	lines.append("• MP 用於施法，最大值通常為 POW/5。MP 不足可消耗 HP；MP 耗盡可能導致昏迷。")
	lines.append("")
	lines.append("[b][color=#f4d35e]地圖與調查[/color][/b]")
	lines.append("• 地圖畫面可查看目前位置、可移動地點與事件狀態。")
	lines.append("• 移動到地點後可進行調查，事件可能提供線索、物品、戰鬥或劇情變化。")
	lines.append("• 部分關鍵線索/道具事件可重複觸發，直到取得關鍵進度為止，避免卡關。")
	lines.append("")
	lines.append("[b][color=#f4d35e]裝備、道具與倉庫[/color][/b]")
	lines.append("• 可裝備武器、身體護甲、頭部護甲與飾品。頭部與身體護甲可同時穿戴。")
	lines.append("• 道具欄有容量限制；倉庫可在選擇已有調查員介面管理，用於存取/丟棄物品。")
	lines.append("• 部分道具會影響檢定（如手電筒、放大鏡、撬棍、急救箱等）。")
	lines.append("")
	lines.append("[b][color=#f4d35e]存檔與結局[/color][/b]")
	lines.append("• 完成劇本會進入幕間並儲存調查員；死亡/發瘋等失敗本會刪除該調查員存檔。（目前測試期間暫時關閉刪除）")
	lines.append("• 地圖劇本可暫停並在標題繼續調查（暫存進度）。")
	lines.append("")
	lines.append("[b][color=#f4d35e]操作說明[/color][/b]")
	lines.append("• 滑鼠左鍵：點擊按鈕、選項、選單。")
	lines.append("• 滑鼠右鍵：可關閉彈出介面（如人物資料、裝備/道具、倉庫視窗）。")
	lines.append("• 地圖：可拖曳平移、滾輪縮放（依地圖介面支援）。")
	lines.append("• 事件選項：按鈕上可能顯示所需檢定項目或需求道具。")
	lines.append("• 說明文件：標題畫面 → 說明文件，可查看屬性技能與基本規則。")
	return "\n".join(lines)

func _show_doc_attributes_skills() -> void:
	phase = Phase.DOCS
	main_v.visible = false
	title_screen.visible = false
	creation_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = true
	_set_doc_back("返回標題", _show_title)
	if doc_title_label != null:
		doc_title_label.text = "屬性與技能說明"
	if doc_body != null:
		doc_body.text = _build_attributes_skills_doc()
	status_label.text = "說明文件 - 屬性與技能說明"

func _build_attributes_skills_doc() -> String:
	var lines: Array[String] = []
	lines.append("[b][color=#f4d35e]屬性說明[/color][/b]")
	lines.append("屬性代表調查員的基礎能力，會影響檢定、衍生數值與戰鬥表現。")
	lines.append("")
	var attr_desc := {
		"STR": "力量：影響近戰傷害加值、搬運/破壞/掙脫等力量相關行動。",
		"CON": "體質：影響生命值上限、抵抗疾病/毒素/疲勞與濃死檢定的耐受力。",
		"SIZ": "體型：影響生命值上限與傷害加值，也代表體格與質量。",
		"DEX": "敏捷：影響行動速度、閃避、先攻與需要反應/靈巧的行動。",
		"APP": "外貌：影響第一印象與社交互動，如魅惑、話術或交涉的情境表現。",
		"INT": "智力：影響推理、觀察線索、靈感與部分技能點計算。",
		"POW": "意志：影響理智上限、魔法值上限、意志對抗與精神抗性。",
		"EDU": "教育：代表知識與受訓程度，影響職業技能點與知識類技能。",
		"LUCK": "幸運：用於運氣相關判定，部分情境會影響事件結果。"
	}
	for a in ATTR_NAMES:
		var zn := str(ATTR_ZH.get(a, a))
		lines.append("[b][color=#7dcfff]%s %s[/color][/b]" % [a, zn])
		lines.append(str(attr_desc.get(a, "")))
		lines.append("")
	lines.append("[b][color=#f4d35e]衍生數值[/color][/b]")
	lines.append("[b]HP（生命值）[/b]：最大 HP = floor((CON + SIZ) / 10)。HP 歸零時依重傷狀態進入瀕死或昏迷。")
	lines.append("[b]SAN（理智值）[/b]：初始/上限受 POW 與神祕學見聞影響，SAN 歸零代表陷入瘋狂。")
	lines.append("[b]MP（魔法值）[/b]：最大 MP = floor(POW / 5)。施法消耗 MP，MP 不足時可消耗 HP。")
	lines.append("[b]傷害加值/體格（DB/Build）[/b]：由 STR+SIZ 決定，影響近戰與部分武器傷害。")
	lines.append("[b]MOV（移動力）[/b]：由 STR/DEX/SIZ 比較決定，影響追逐與移動能力。")
	lines.append("[b]信用評級（CR）[/b]：代表調查員的財力、社會地位與可動用資源。創角時必須在所選職業的信用評級範圍內分配，且此點數從職業技能點數中扣除，不可使用個人興趣點數。")
	lines.append("")
	lines.append("[b][color=#f4d35e]技能說明[/color][/b]")
	lines.append("技能代表受訓或經驗。檢定通常為 1D100 <= 技能值成功；困難成功 <= 1/2，極限成功 <= 1/5。")
	lines.append("[b]技能基礎值[/b]：指該技能的預設起始百分比（未經職業技能、興趣點分配或後續成長調整前的初始值）。實際技能值可能因職業、分配點數與劇本成長而高於基礎值。")
	lines.append("")
	var skill_desc := {
		"偵查": "發現隱藏物品、線索、陷阱或異常細節。",
		"圖書館使用": "在書籍、檔案、報紙或資料中查找資訊。",
		"聆聽": "聽見細微聲音、腳步、低語或異響。",
		"追蹤": "追查足跡、痕跡或目標移動路線。",
		"心理學": "觀察他人情緒、意圖或是否說謊。",
		"魅惑": "以魅力、親和或吸引力影響他人。",
		"話術": "以言語技巧、誤導、花言巧語或臨場應對達成目的。",
		"恐嚇": "以威脅、壓迫或氣勢迫使他人合作。",
		"閃避": "躲避近戰攻擊或危險；戰鬥中可用於迴避。",
		"格鬥(鬥毆)": "徒手、拳腳或基本肉搏攻擊能力。",
		"格鬥(劍術)": "使用劍類武器進行近戰攻擊。",
		"格鬥(斧頭)": "使用斧類武器進行近戰攻擊。",
		"格鬥(鞭子)": "使用鞭類武器進行攻擊或控制。",
		"格鬥(鏈鋸)": "使用鏈鋸等特殊近戰武器。",
		"射擊(手槍)": "使用手槍進行射擊。",
		"射擊(步槍)": "使用步槍進行射擊。",
		"射擊(霰彈槍)": "使用霰彈槍進行射擊。",
		"射擊(衝鋒槍)": "使用衝鋒槍進行射擊。",
		"射擊(弓箭)": "使用弓箭進行射擊。",
		"投擲": "投擲物品、武器或使用投擲攻擊。",
		"攀爬": "攀爬牆面、繩索、樹木或障礙物。",
		"跳躍": "跳過障礙、躍過裂縫或快速移動。",
		"潛行": "隱蔽行動、避免被發現或尾隨目標。",
		"游泳": "在水中移動、生存或追逐。",
		"騎術": "騎乘與控制動物或坐騎。",
		"神祕學見聞": "辨識神祕學現象、儀式、異常存在與禁忌知識；也會影響 SAN 上限。",
		"歷史": "回憶或分析歷史事件、年代與背景。",
		"考古學": "辨識古物、遺跡、年代與文化背景。",
		"人類學": "理解文化、習俗、族群行為與社會結構。",
		"法律": "理解法律、權利、程序與規範。",
		"會計": "檢查帳目、財務紀錄與金錢流向。",
		"估價": "判斷物品價值、真偽或稀有程度。",
		"自然學": "辨識自然環境、生物、植物與自然現象。",
		"科學(生物學)": "生物與生命現象相關知識。",
		"科學(化學)": "化學物質、反應與分析相關知識。",
		"科學(物理學)": "物理現象、力學與能量相關知識。",
		"科學(天文學)": "星體、天文現象與宇宙相關知識。",
		"科學(地質學)": "岩石、地層、地形與地質現象知識。",
		"科學(藥學)": "藥物、劑量、毒性與藥理相關知識。",
		"母語": "使用母語進行閱讀、書寫與表達的能力。",
		"語言(拉丁文)": "理解或使用拉丁文資料。",
		"外語(其他)": "理解或使用其他外語。",
		"急救": "緊急處置傷勢，可穩定瀕死或恢復少量 HP。",
		"醫學": "正式醫療處置，治療傷勢或疾病；部分治療需時間與設備。",
		"精神分析": "協助處理心理創傷，恢復理智或安撫精神狀態。",
		"鎖匠": "開鎖、處理鎖具與機械鎖結構。",
		"機械維修": "修理或改造機械裝置。",
		"電氣維修": "修理電器、線路與電氣設備。",
		"汽車駕駛": "駕駛一般汽車與處理道路狀況。",
		"操作重型機械": "操作大型機械設備。",
		"駕駛(飛行器)": "駕駛飛行載具。",
		"駕駛(船隻)": "駕駛船舶或水上載具。",
		"導航": "辨識方向、地圖、路線與定位。",
		"喬裝": "偽裝外貌、身份或融入環境。",
		"妙手": "偷竊、扒竊、暗中取物或細緻手部動作。",
		"技藝(手藝)": "特定手工藝或創作技能。",
		"生存(荒野)": "在野外尋找資源、避險、辨位與求生。",
		"電腦使用": "操作電腦、搜尋資料或處理數位系統。",
		"電子學": "處理電子元件、電路與電子設備。",
		"意志對抗": "在精神或意志衝突中抵抗影響。"
	}
	for sk in BASE_SKILLS.keys():
		var base_v := int(BASE_SKILLS.get(sk, 0))
		lines.append("[b][color=#90be6d]%s[/color][/b]（基礎 %d%%）" % [sk, base_v])
		var d := str(skill_desc.get(sk, "此技能用於對應情境的檢定。"))
		lines.append(d)
		lines.append("")
	return "\n".join(lines)

func _show_creation(preserve: bool = false) -> void:
	phase = Phase.CREATION
	main_v.visible = false
	title_screen.visible = false
	if doc_screen != null:
		doc_screen.visible = false
	creation_screen.visible = true
	creation_panel.visible = true
	if not preserve:
		_adjust_pool_reset()
		if investigator.is_empty():
			_roll_attributes()
		else:
			_refresh_creation_ui()
	else:
		_refresh_creation_ui()
	for c in creation_actions_box.get_children():
		c.queue_free()
	var back_btn := Button.new()
	back_btn.text = "回到標題"
	back_btn.custom_minimum_size = Vector2(0, 46)
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.pressed.connect(_show_title)
	_style_button(back_btn)
	creation_actions_box.add_child(back_btn)
	var roll_btn := Button.new()
	roll_btn.text = "隨機擲骰屬性"
	roll_btn.custom_minimum_size = Vector2(0, 46)
	roll_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roll_btn.pressed.connect(_roll_attributes)
	_style_button(roll_btn, Color("#5f7f5b"))
	creation_actions_box.add_child(roll_btn)
	start_game_btn = Button.new()
	start_game_btn.text = "開始調查"
	start_game_btn.custom_minimum_size = Vector2(0, 46)
	start_game_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_game_btn.pressed.connect(_start_game)
	_style_button(start_game_btn, Color("#8a6a3d"))
	creation_actions_box.add_child(start_game_btn)

func _adjust_pool_reset() -> void:
	adjust_pool = 20
	_refresh_creation_ui()

func _current_occupation() -> Dictionary:
	var idx := creation_occ.selected
	if idx < 0 or idx >= OCCUPATIONS.size():
		idx = 0
	return OCCUPATIONS[idx]

func _on_occupation_changed(_idx: int) -> void:
	if not investigator.is_empty():
		var occ := _current_occupation()
		investigator["occupation"] = str(occ.get("id", ""))
		investigator["occupation_name"] = str(occ.get("name", ""))
		_clamp_credit_rating()
		_sync_creation_finances_to_credit()
		_apply_occupation_skills()
	_refresh_creation_ui()

func _roll_attributes() -> void:
	var g := "male"
	if creation_gender != null and creation_gender.selected == 1:
		g = "female"
	investigator = {
		"name": creation_name.text.strip_edges(),
		"gender": g,
		"occupation": _current_occupation()["id"],
		"attrs": {},
		"skills": BASE_SKILLS.duplicate(true),
		"interest_alloc": {},
		"credit_rating": int(_current_occupation().get("cr_min", 0)),
		"hp": 0, "max_hp": 0, "san": 0, "max_san": 0, "mp": 0, "luck": 0
	}
	# Simplified 7e-like ranges
	investigator["attrs"]["STR"] = _roll_3d6x5()
	investigator["attrs"]["CON"] = _roll_3d6x5()
	investigator["attrs"]["SIZ"] = (_roll_2d6()+6) * 5
	investigator["attrs"]["DEX"] = _roll_3d6x5()
	investigator["attrs"]["APP"] = _roll_3d6x5()
	investigator["attrs"]["INT"] = (_roll_2d6()+6) * 5
	investigator["attrs"]["POW"] = _roll_3d6x5()
	investigator["attrs"]["EDU"] = (_roll_2d6()+6) * 5
	investigator["attrs"]["LUCK"] = _roll_3d6x5()
	adjust_pool = 20
	_apply_occupation_skills()
	_derive_stats()
	_refresh_creation_ui()

func _roll_d6() -> int:
	return rng.randi_range(1, 6)

func _roll_2d6() -> int:
	return _roll_d6() + _roll_d6()

func _roll_3d6x5() -> int:
	return (_roll_d6() + _roll_d6() + _roll_d6()) * 5

func _interest_points_total() -> int:
	if investigator.is_empty():
		return 0
	return int(investigator.get("attrs", {}).get("INT", 50)) * 2

func _interest_points_spent() -> int:
	var alloc: Dictionary = investigator.get("interest_alloc", {})
	var total := 0
	for k in alloc.keys():
		total += maxi(0, int(alloc[k]))
	return total

func _interest_points_remaining() -> int:
	return maxi(0, _interest_points_total() - _interest_points_spent())

func _occupation_by_id(occ_id: String) -> Dictionary:
	for occ in OCCUPATIONS:
		if str(occ.get("id", "")) == occ_id:
			return occ
	return OCCUPATIONS[0] if OCCUPATIONS.size() > 0 else {}

func _investigator_occupation() -> Dictionary:
	if investigator.is_empty():
		return _current_occupation()
	var occ_id := str(investigator.get("occupation", ""))
	if occ_id == "":
		return _current_occupation()
	return _occupation_by_id(occ_id)

func _occ_points_total(occ: Dictionary = {}) -> int:
	if investigator.is_empty():
		return 0
	var o := occ
	if o.is_empty():
		o = _investigator_occupation()
	var attrs: Dictionary = investigator.get("attrs", {})
	var edu := int(attrs.get("EDU", 0))
	var intv := int(attrs.get("INT", 0))
	var app := int(attrs.get("APP", 0))
	var strv := int(attrs.get("STR", 0))
	var dex := int(attrs.get("DEX", 0))
	var formula := str(o.get("skill_points", "EDU*4"))
	match formula:
		"EDU*2+INT*2":
			return edu * 2 + intv * 2
		"EDU*4":
			return edu * 4
		"EDU*2+APP*2":
			return edu * 2 + app * 2
		"EDU*2+STR*2":
			return edu * 2 + strv * 2
		"EDU*2+DEX*2":
			return edu * 2 + dex * 2
		_:
			return edu * 4

func _credit_rating_min(occ: Dictionary = {}) -> int:
	var o := occ
	if o.is_empty():
		o = _investigator_occupation()
	return int(o.get("cr_min", 0))

func _credit_rating_max(occ: Dictionary = {}) -> int:
	var o := occ
	if o.is_empty():
		o = _investigator_occupation()
	return int(o.get("cr_max", 99))

func _credit_rating_value() -> int:
	if investigator.is_empty():
		return 0
	if not investigator.has("credit_rating"):
		return _credit_rating_min()
	return int(investigator.get("credit_rating", _credit_rating_min()))

func _occ_points_spent_on_credit() -> int:
	return maxi(0, _credit_rating_value())

func _occ_points_remaining() -> int:
	var occ := _investigator_occupation()
	var total := _occ_points_total(occ)
	var spent := _occ_points_spent_on_credit()
	return maxi(0, total - spent)

func _clamp_credit_rating() -> void:
	if investigator.is_empty():
		return
	var occ := _investigator_occupation()
	var cr_min := _credit_rating_min(occ)
	var cr_max := _credit_rating_max(occ)
	var total := _occ_points_total(occ)
	# Credit rating must be within occupation range and affordable by occupational points.
	var max_by_points := maxi(cr_min, total)
	var upper := mini(cr_max, max_by_points)
	var cur := _credit_rating_value()
	if cur < cr_min:
		cur = cr_min
	if cur > upper:
		cur = upper
	investigator["credit_rating"] = cur

func _normalize_investigator_credit_rating(inv: Dictionary) -> void:
	if inv.is_empty():
		return
	var occ_id := str(inv.get("occupation", ""))
	var occ := _occupation_by_id(occ_id)
	if occ.is_empty():
		return
	var cr_min := int(occ.get("cr_min", 0))
	var cr_max := int(occ.get("cr_max", 99))
	if inv.has("credit_rating"):
		var cur := int(inv.get("credit_rating", cr_min))
		inv["credit_rating"] = clampi(cur, cr_min, cr_max)
		return
	# Existing/legacy investigator: assign a reasonable default within occupation range.
	var suggested := cr_min + int(round(float(cr_max - cr_min) * 0.4))
	inv["credit_rating"] = clampi(suggested, cr_min, cr_max)

func _normalize_legacy_skills(inv: Dictionary) -> void:
	if inv.is_empty():
		return
	var skills: Dictionary = inv.get("skills", {})
	if skills.has("說服"):
		var persuade_val := int(skills.get("說服", 0))
		var fast_talk_val := int(skills.get("話術", int(BASE_SKILLS.get("話術", 5))))
		skills["話術"] = maxi(fast_talk_val, persuade_val)
		skills.erase("說服")
		inv["skills"] = skills
	var alloc: Dictionary = inv.get("interest_alloc", {})
	if alloc.has("說服"):
		var add := int(alloc.get("說服", 0))
		var cur := int(alloc.get("話術", 0))
		alloc["話術"] = cur + add
		alloc.erase("說服")
		inv["interest_alloc"] = alloc

func _finance_profile_from_cr(cr: int) -> Dictionary:
	var v := clampi(cr, 0, 99)
	if v <= 0:
		return {"level":"身無分文","cash":10,"assets":0,"spending":10}
	if v <= 9:
		return {"level":"貧窮","cash":v * 20,"assets":v * 200,"spending":40}
	if v <= 49:
		return {"level":"一般","cash":v * 40,"assets":v * 1000,"spending":200}
	if v <= 89:
		return {"level":"小康","cash":v * 100,"assets":v * 10000,"spending":1000}
	if v <= 98:
		return {"level":"富有","cash":v * 400,"assets":v * 40000,"spending":5000}
	return {"level":"豪富","cash":1000000,"assets":100000000,"spending":100000}

func _current_finance_profile() -> Dictionary:
	return _finance_profile_from_cr(_credit_rating_value())

func _sync_creation_finances_to_credit() -> void:
	if investigator.is_empty():
		return
	if bool(investigator.get("creation_complete", false)):
		return
	var prof := _current_finance_profile()
	investigator["cash"] = int(prof.get("cash", 0))
	investigator["assets"] = int(prof.get("assets", 0))

func _ensure_investigator_finances(init_if_missing: bool = true) -> void:
	if investigator.is_empty():
		return
	var has_cash := investigator.has("cash")
	var has_assets := investigator.has("assets")
	if has_cash and has_assets:
		investigator["cash"] = maxi(0, int(investigator.get("cash", 0)))
		investigator["assets"] = maxi(0, int(investigator.get("assets", 0)))
		return
	if not init_if_missing:
		return
	var prof := _current_finance_profile()
	if not has_cash:
		investigator["cash"] = int(prof.get("cash", 0))
	if not has_assets:
		investigator["assets"] = int(prof.get("assets", 0))

func _normalize_investigator_finances(inv: Dictionary) -> void:
	if inv.is_empty():
		return
	if inv.has("cash") and inv.has("assets"):
		inv["cash"] = maxi(0, int(inv.get("cash", 0)))
		inv["assets"] = maxi(0, int(inv.get("assets", 0)))
		return
	# Legacy character: initialize from credit rating (modern standard)
	var cr := int(inv.get("credit_rating", 0))
	var occ_id := str(inv.get("occupation", ""))
	if cr <= 0 and occ_id != "":
		var occ := _occupation_by_id(occ_id)
		cr = clampi(int(occ.get("cr_min", 0)) + int(round(float(int(occ.get("cr_max", 0)) - int(occ.get("cr_min", 0))) * 0.4)), int(occ.get("cr_min", 0)), int(occ.get("cr_max", 99)))
	var prof := _finance_profile_from_cr(cr)
	inv["cash"] = int(prof.get("cash", 0))
	inv["assets"] = int(prof.get("assets", 0))

func _cash() -> int:
	_ensure_investigator_finances()
	return int(investigator.get("cash", 0))

func _assets_value() -> int:
	_ensure_investigator_finances()
	return int(investigator.get("assets", 0))

func _spending_level() -> int:
	return int(_current_finance_profile().get("spending", 0))

func _add_cash(amount: int, reason: String = "") -> void:
	if investigator.is_empty() or amount <= 0:
		return
	_ensure_investigator_finances()
	investigator["cash"] = int(investigator.get("cash", 0)) + amount
	if reason != "":
		_log("[color=#90be6d]獲得現金 $%d[/color]：%s（現金 $%d）" % [amount, reason, int(investigator.get("cash", 0))])
	else:
		_log("[color=#90be6d]獲得現金 $%d[/color]（現金 $%d）" % [amount, int(investigator.get("cash", 0))])
	_update_status()

func _spend_cash(amount: int, reason: String = "") -> bool:
	if investigator.is_empty() or amount <= 0:
		return true
	_ensure_investigator_finances()
	var cur := int(investigator.get("cash", 0))
	if cur < amount:
		_log("[color=#f4a261]現金不足：需要 $%d，目前 $%d。[/color]" % [amount, cur])
		return false
	investigator["cash"] = cur - amount
	if reason != "":
		_log("[color=#f4a261]支付現金 $%d[/color]：%s（現金 $%d）" % [amount, reason, int(investigator.get("cash", 0))])
	else:
		_log("[color=#f4a261]支付現金 $%d[/color]（現金 $%d）" % [amount, int(investigator.get("cash", 0))])
	_update_status()
	return true

func _apply_occupation_skills() -> void:
	var occ := _current_occupation()
	var in_creation := phase == Phase.CREATION or not bool(investigator.get("creation_complete", false))
	var skills: Dictionary = {}
	if in_creation:
		for k in BASE_SKILLS.keys():
			skills[k] = int(BASE_SKILLS[k])
	else:
		skills = investigator.get("skills", {}).duplicate(true)
		for k in BASE_SKILLS.keys():
			if not skills.has(k):
				skills[k] = int(BASE_SKILLS[k])
	# Dodge = DEX/2
	skills["閃避"] = int(investigator["attrs"].get("DEX", 50) / 2)
	# Will oppose uses POW
	skills["意志對抗"] = int(investigator["attrs"].get("POW", 50))
	# Own language = EDU
	skills["母語"] = int(investigator["attrs"].get("EDU", 50))
	var occ_skills: Dictionary = occ.get("skills", {})
	for sk in occ_skills.keys():
		if in_creation:
			skills[sk] = maxi(int(skills.get(sk, 0)), int(occ_skills[sk]))
		else:
			# preserve growth; only ensure minimum
			if not skills.has(sk):
				skills[sk] = int(occ_skills[sk])
	# Apply personal interest allocations (INT*2), cannot allocate to 神祕學見聞
	var alloc: Dictionary = investigator.get("interest_alloc", {})
	for sk2 in alloc.keys():
		var sks := str(sk2)
		if sks == "神祕學見聞":
			continue
		var add := maxi(0, int(alloc[sk2]))
		if add <= 0:
			continue
		if not skills.has(sks):
			skills[sks] = int(BASE_SKILLS.get(sks, 0))
		if in_creation:
			# in creation, skills were rebuilt from base/occ; add allocation
			skills[sks] = clampi(int(skills.get(sks, 0)) + add, 0, 99)
		else:
			# runtime: don't re-add; allocation should already be baked into skills
			pass
	investigator["skills"] = skills

func _san_cap() -> int:
	var myth := int(investigator.get("skills", {}).get("神祕學見聞", 0))
	return clampi(99 - myth, 1, 99)

func _mp_max_from_pow(pow_val: int = -1) -> int:
	var pow := pow_val
	if pow < 0 and not investigator.is_empty():
		pow = int(investigator.get("attrs", {}).get("POW", 50))
	if pow < 0:
		pow = 50
	return maxi(0, int(floor(float(pow) / 5.0)))

func _recalc_mp_max(keep_current: bool = true) -> void:
	if investigator.is_empty():
		return
	var new_max := _mp_max_from_pow()
	var old_max := int(investigator.get("max_mp", new_max))
	var mp_cur := int(investigator.get("mp", 0))
	investigator["max_mp"] = new_max
	if keep_current:
		# POW increase grants capacity; POW decrease lowers cap but does not auto-heal above cap.
		if new_max > old_max:
			mp_cur += (new_max - old_max)
		# permanent decrease: clamp down to new max
		if mp_cur > new_max:
			mp_cur = new_max
		investigator["mp"] = maxi(0, mp_cur)
	else:
		investigator["mp"] = new_max
	_sync_mp_exhaustion_state()

func _apply_pow_permanent_change(delta: int, reason: String = "") -> void:
	if investigator.is_empty() or delta == 0:
		return
	var attrs: Dictionary = investigator.get("attrs", {})
	var before := int(attrs.get("POW", 50))
	var after := clampi(before + delta, 1, 99)
	if after == before:
		return
	attrs["POW"] = after
	investigator["attrs"] = attrs
	var old_max_mp := int(investigator.get("max_mp", _mp_max_from_pow(before)))
	_recalc_mp_max(true)
	var new_max_mp := int(investigator.get("max_mp", _mp_max_from_pow(after)))
	# POW affects SAN cap/derived stats in some flows; keep current SAN clamped to new cap.
	var san_cap := mini(after, _san_cap())
	investigator["max_san"] = san_cap
	investigator["san"] = clampi(int(investigator.get("san", 0)), 0, san_cap)
	if reason != "":
		_log("[color=#8ecae6]POW 永久變動[/color]：%s（%d -> %d，MP 上限 %d -> %d，目前 MP %d/%d）" % [reason, before, after, old_max_mp, new_max_mp, int(investigator.get("mp",0)), new_max_mp])
	_update_status()

func _sync_mp_exhaustion_state(log_change: bool = false) -> void:
	if investigator.is_empty():
		return
	var mp_cur := int(investigator.get("mp", 0))
	if mp_cur <= 0:
		if not bool(investigator.get("mp_exhausted", false)):
			investigator["mp_exhausted"] = true
			if log_change:
				_log("[color=#f4a261]魔法值歸零：你陷入極度虛弱與昏迷，直到自然恢復至少 1 點 MP 才會醒來。[/color]")
		if not bool(investigator.get("dying", false)) and int(investigator.get("hp", 0)) > 0:
			investigator["unconscious"] = true
	else:
		if bool(investigator.get("mp_exhausted", false)):
			investigator["mp_exhausted"] = false
			if log_change:
				_log("[color=#90be6d]魔法值恢復到 1 點以上，你從 MP 耗盡的昏迷中醒來。[/color]")
			var hp_cur := int(investigator.get("hp", 0))
			var dying := bool(investigator.get("dying", false))
			var temp_stab := bool(investigator.get("temp_hp_stabilized", false))
			var shock := bool(investigator.get("shock_unconscious", false))
			if not dying and not temp_stab and hp_cur > 0 and not shock:
				investigator["unconscious"] = false

func _spend_mp(cost: int, reason: String = "", allow_burn_hp: bool = true) -> bool:
	if investigator.is_empty() or cost <= 0:
		return true
	_ensure_inventory_state()
	var mp_cur := int(investigator.get("mp", 0))
	if mp_cur >= cost:
		investigator["mp"] = mp_cur - cost
		if reason != "":
			_log("[color=#8ecae6]消耗 MP %d[/color]：%s（MP %d/%d）" % [cost, reason, int(investigator.get("mp",0)), int(investigator.get("max_mp", _mp_max_from_pow()))])
		_sync_mp_exhaustion_state(true)
		_update_status()
		return true
	if not allow_burn_hp:
		_log("[color=#f4a261]MP 不足：需要 %d，目前 %d。[/color]" % [cost, mp_cur])
		return false
	var deficit := cost - mp_cur
	_log("[color=#f4a261]MP 不足（需要 %d，目前 %d），燃燒 HP %d 施法。[/color]" % [cost, mp_cur, deficit])
	investigator["mp"] = 0
	_sync_mp_exhaustion_state(true)
	_lose_hp(deficit, "燃燒生命值補足魔法消耗（%s）" % (reason if reason != "" else "施法"), "magic")
	_update_status()
	return int(investigator.get("hp", 0)) > 0 or bool(investigator.get("dying", false))

func _recover_mp(amount: int, reason: String = "") -> void:
	if investigator.is_empty() or amount <= 0:
		return
	_ensure_inventory_state()
	var max_mp := int(investigator.get("max_mp", _mp_max_from_pow()))
	var before := int(investigator.get("mp", 0))
	var after := before
	if before < max_mp:
		after = mini(max_mp, before + amount)
	# 已在上限或臨時超過上限時，恢復不再增加 MP
	if after == before:
		return
	investigator["mp"] = after
	if reason != "":
		_log("[color=#90be6d]恢復 MP %d[/color]：%s（MP %d/%d）" % [after - before, reason, after, max_mp])
	_sync_mp_exhaustion_state(true)
	_update_status()

func _derive_stats() -> void:
	var a: Dictionary = investigator.get("attrs", {})
	var con := int(a.get("CON", 50))
	var siz := int(a.get("SIZ", 50))
	var pow := int(a.get("POW", 50))
	var max_hp := int(floor((con + siz) / 10.0))
	var max_san := mini(pow, _san_cap())
	var mp := int(floor(pow / 5.0))
	investigator["max_hp"] = max_hp
	investigator["hp"] = max_hp
	investigator["max_san"] = max_san
	investigator["san"] = max_san
	investigator["max_mp"] = mp
	investigator["mp"] = mp
	investigator["mp_exhausted"] = false
	investigator["shock_unconscious"] = false
	investigator["luck"] = int(a.get("LUCK", 50))
	_ensure_weapon_state()

func _refresh_creation_ui() -> void:
	var occ := _current_occupation()
	creation_info_label.text = "%s\n%s\n職業技能點公式（簡化）：%s" % [str(occ["name"]), str(occ["desc"]), str(occ["skill_points"])]
	creation_points_label.text = "屬性調整點數：%d（每次 +/-5）" % adjust_pool
	for c in creation_stats_box.get_children():
		c.queue_free()
	if creation_skills_box != null:
		for c in creation_skills_box.get_children():
			c.queue_free()
	if investigator.is_empty():
		return
	var attrs: Dictionary = investigator.get("attrs", {})
	for key in ATTR_NAMES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		creation_stats_box.add_child(row)
		var lbl := Label.new()
		lbl.custom_minimum_size = Vector2(210, 0)
		lbl.add_theme_font_size_override("font_size", 17)
		lbl.text = "%s %s: %d" % [key, ATTR_ZH[key], int(attrs.get(key, 0))]
		row.add_child(lbl)
		var minus := Button.new()
		minus.text = "-"
		minus.custom_minimum_size = Vector2(44, 36)
		minus.add_theme_font_size_override("font_size", 18)
		minus.pressed.connect(func(): _adjust_attr(key, -5))
		row.add_child(minus)
		var plus := Button.new()
		plus.text = "+"
		plus.custom_minimum_size = Vector2(44, 36)
		plus.add_theme_font_size_override("font_size", 18)
		plus.pressed.connect(func(): _adjust_attr(key, 5))
		row.add_child(plus)

	var derived := Label.new()
	derived.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	derived.add_theme_font_size_override("font_size", 16)
	derived.add_theme_color_override("font_color", Color("#9fd3c7"))
	derived.text = "HP %d/%d  SAN %d/%d  MP %d/%d  LUCK %d" % [
		int(investigator.get("hp",0)), int(investigator.get("max_hp",0)),
		int(investigator.get("san",0)), int(investigator.get("max_san",0)),
		int(investigator.get("mp",0)), int(investigator.get("max_mp", _mp_max_from_pow())),
		int(investigator.get("luck",0))
	]
	creation_stats_box.add_child(derived)

	# Credit Rating / Occupational points
	var inv_occ := _investigator_occupation()
	var cr_min := _credit_rating_min(inv_occ)
	var cr_max := _credit_rating_max(inv_occ)
	var cr_val := _credit_rating_value()
	var occ_total := _occ_points_total(inv_occ)
	var occ_rem := _occ_points_remaining()
	var cr_hdr := Label.new()
	cr_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cr_hdr.add_theme_font_size_override("font_size", 16)
	cr_hdr.add_theme_color_override("font_color", Color("#f4d35e"))
	cr_hdr.text = "信用評級（職業點數分配，非興趣點數）"
	creation_stats_box.add_child(cr_hdr)
	var cr_info := Label.new()
	cr_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cr_info.add_theme_font_size_override("font_size", 15)
	cr_info.add_theme_color_override("font_color", Color("#c8d6d8"))
	cr_info.text = "職業範圍：%d-%d｜職業點數剩餘/總計：%d / %d（公式 %s）" % [cr_min, cr_max, occ_rem, occ_total, str(inv_occ.get("skill_points", ""))]
	creation_stats_box.add_child(cr_info)
	var cr_fin := Label.new()
	cr_fin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cr_fin.add_theme_font_size_override("font_size", 15)
	cr_fin.add_theme_color_override("font_color", Color("#90be6d"))
	var _cr_prof := _finance_profile_from_cr(cr_val)
	cr_fin.text = "起始財務（現代）：現金 $%d｜資產 $%d" % [int(_cr_prof.get("cash",0)), int(_cr_prof.get("assets",0))]
	creation_stats_box.add_child(cr_fin)
	var cr_row := HBoxContainer.new()
	cr_row.add_theme_constant_override("separation", 8)
	creation_stats_box.add_child(cr_row)
	var cr_lbl := Label.new()
	cr_lbl.custom_minimum_size = Vector2(210, 0)
	cr_lbl.add_theme_font_size_override("font_size", 17)
	cr_lbl.text = "信用評級 CR: %d" % cr_val
	cr_row.add_child(cr_lbl)
	var cr_minus := Button.new()
	cr_minus.text = "-"
	cr_minus.custom_minimum_size = Vector2(44, 36)
	cr_minus.add_theme_font_size_override("font_size", 18)
	cr_minus.disabled = cr_val <= cr_min
	cr_minus.pressed.connect(func(): _adjust_credit_rating(-5))
	cr_row.add_child(cr_minus)
	var cr_plus := Button.new()
	cr_plus.text = "+"
	cr_plus.custom_minimum_size = Vector2(44, 36)
	cr_plus.add_theme_font_size_override("font_size", 18)
	cr_plus.disabled = cr_val >= cr_max or occ_rem < 5
	cr_plus.pressed.connect(func(): _adjust_credit_rating(5))
	cr_row.add_child(cr_plus)

	# Interest skill points (INT*2)
	var interest_hdr := Label.new()
	interest_hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	interest_hdr.add_theme_font_size_override("font_size", 16)
	interest_hdr.add_theme_color_override("font_color", Color("#f4d35e"))
	interest_hdr.text = "興趣技能點數（INT×2，可自由分配；神祕學見聞除外）"
	creation_skills_box.add_child(interest_hdr)
	var interest_pts := Label.new()
	interest_pts.add_theme_font_size_override("font_size", 16)
	interest_pts.add_theme_color_override("font_color", Color("#e8dcc0"))
	interest_pts.text = "剩餘/總計：%d / %d（每次 +/-5）" % [_interest_points_remaining(), _interest_points_total()]
	creation_skills_box.add_child(interest_pts)

	var skills: Dictionary = investigator.get("skills", {})
	var alloc: Dictionary = investigator.get("interest_alloc", {})
	for sk in BASE_SKILLS.keys():
		var sk_name := str(sk)
		var row2 := HBoxContainer.new()
		row2.add_theme_constant_override("separation", 8)
		creation_skills_box.add_child(row2)
		var sl := Label.new()
		sl.custom_minimum_size = Vector2(250, 0)
		sl.add_theme_font_size_override("font_size", 16)
		var base_v := int(BASE_SKILLS.get(sk_name, 0))
		var cur_v := int(skills.get(sk_name, base_v))
		var alloc_v := int(alloc.get(sk_name, 0))
		sl.text = "%s: %d" % [sk_name, cur_v]
		if alloc_v > 0:
			sl.text += " (+%d)" % alloc_v
		if sk_name == "神祕學見聞":
			sl.text += " [不可分配]"
		row2.add_child(sl)
		var minus2 := Button.new()
		minus2.text = "-"
		minus2.custom_minimum_size = Vector2(40, 34)
		minus2.add_theme_font_size_override("font_size", 16)
		minus2.disabled = (sk_name == "神祕學見聞") or alloc_v <= 0
		minus2.pressed.connect(func(s=sk_name): _adjust_interest_skill(s, -5))
		row2.add_child(minus2)
		var plus2 := Button.new()
		plus2.text = "+"
		plus2.custom_minimum_size = Vector2(40, 34)
		plus2.add_theme_font_size_override("font_size", 16)
		plus2.disabled = (sk_name == "神祕學見聞") or _interest_points_remaining() < 5 or cur_v >= 99
		plus2.pressed.connect(func(s=sk_name): _adjust_interest_skill(s, 5))
		row2.add_child(plus2)


func _adjust_attr(key: String, delta: int) -> void:
	if investigator.is_empty():
		return
	var attrs: Dictionary = investigator.get("attrs", {})
	var cur := int(attrs.get(key, 0))
	var next := cur + delta
	if delta > 0:
		if adjust_pool < delta: return
		if next > 90: return
		adjust_pool -= delta
	else:
		if next < 15: return
		adjust_pool += -delta
	attrs[key] = next
	investigator["attrs"] = attrs
	# If INT changed, interest points total changes; clamp allocations if needed
	if key == "INT":
		_clamp_interest_alloc()
	_clamp_credit_rating()
	_sync_creation_finances_to_credit()
	_apply_occupation_skills()
	_derive_stats()
	_refresh_creation_ui()

func _adjust_credit_rating(delta: int) -> void:
	if investigator.is_empty():
		return
	var occ := _investigator_occupation()
	var cr_min := _credit_rating_min(occ)
	var cr_max := _credit_rating_max(occ)
	var cur := _credit_rating_value()
	var next := cur + delta
	if delta > 0:
		var rem := _occ_points_remaining()
		if rem < delta:
			next = cur + rem
		if next > cr_max:
			next = cr_max
		if next == cur:
			return
		investigator["credit_rating"] = next
	else:
		next = cur + delta
		if next < cr_min:
			next = cr_min
		if next == cur:
			return
		investigator["credit_rating"] = next
	_clamp_credit_rating()
	_sync_creation_finances_to_credit()
	_refresh_creation_ui()

func _clamp_interest_alloc() -> void:
	var alloc: Dictionary = investigator.get("interest_alloc", {}).duplicate(true)
	var total := _interest_points_total()
	var spent := 0
	for k in alloc.keys():
		spent += maxi(0, int(alloc[k]))
	var over := spent - total
	if over > 0:
		var keys := alloc.keys()
		keys.reverse()
		for k in keys:
			if over <= 0:
				break
			var cur := int(alloc.get(k, 0))
			var take := mini(cur, over)
			var nv := cur - take
			if nv <= 0:
				alloc.erase(k)
			else:
				alloc[k] = nv
			over -= take
	investigator["interest_alloc"] = alloc

func _adjust_interest_skill(skill: String, delta: int) -> void:
	if investigator.is_empty():
		return
	if skill == "神祕學見聞":
		return
	var alloc: Dictionary = investigator.get("interest_alloc", {})
	var cur := int(alloc.get(skill, 0))
	var next := cur + delta
	if delta > 0:
		if _interest_points_remaining() < delta:
			return
		# check skill cap
		var skills: Dictionary = investigator.get("skills", {})
		var cur_skill := int(skills.get(skill, int(BASE_SKILLS.get(skill, 0))))
		if cur_skill + delta > 99:
			return
		alloc[skill] = next
	else:
		if next < 0:
			return
		if next == 0:
			alloc.erase(skill)
		else:
			alloc[skill] = next
	investigator["interest_alloc"] = alloc
	_apply_occupation_skills()
	_refresh_creation_ui()

func _start_game() -> void:
	if investigator.is_empty():
		_roll_attributes()
	var nm := creation_name.text.strip_edges()
	if nm == "":
		nm = "無名調查員"
	investigator["name"] = nm
	if creation_gender != null:
		investigator["gender"] = "female" if creation_gender.selected == 1 else "male"
	elif not investigator.has("gender"):
		investigator["gender"] = "male"
	investigator["occupation"] = _current_occupation()["id"]
	investigator["occupation_name"] = _current_occupation()["name"]
	_normalize_investigator_credit_rating(investigator)
	_clamp_credit_rating()
	_sync_creation_finances_to_credit()
	_apply_occupation_skills()
	_derive_stats()
	investigator["creation_complete"] = true
	_ensure_investigator_finances()
	_ensure_inventory_state()
	_apply_occupation_starting_gear()
	# Starting gear for playability/testing: ensure at least one light source and basic armor option
	if not _has_light_source():
		_grant_gear("flashlight")
	var owned_armors: Array = investigator.get("armors", [])
	if owned_armors.is_empty():
		owned_armors.append("thick_winter_coat")
		investigator["armors"] = owned_armors
		_log("[color=#90be6d]獲得防具：%s[/color]（護甲 1，日常防護）" % _armor_display_name("thick_winter_coat"))
		var eq: Dictionary = investigator.get("equipment", {})
		if str(eq.get("armor_body", "")) == "":
			eq["armor_body"] = "thick_winter_coat"
			investigator["equipment"] = eq
	creation_panel.visible = false
	phase = Phase.PLAY
	current_event_index = 0
	escaped = false
	companion = {}
	companions = []
	companion_selected_index = 0
	investigator["skill_marks"] = {}
	_build_event_queue()
	var sc_name := str(_get_scenario().get("name", ""))
	if selected_scenario_id == "tomb_robber_case":
		_log_with_portrait(_get_investigator_portrait(), "[b]調查開始[/b]\n%s（%s）接受委託，追查近日頻繁出沒於古墓區的盜墓賊。委託人只留下一句話：「把他們帶回來，或至少找出真相。」" % [investigator["name"], investigator["occupation_name"]])
	elif selected_scenario_id == "fog_harbor_mystery":
		_log_with_portrait(_get_investigator_portrait(), "[b]調查開始[/b]\n%s（%s）抵達夜梟鎮。濃霧吞沒碼頭，鎮民低聲談論失蹤與怪異海聲。你必須調查疑雲，找出真相，並在危險降臨前安全離開。" % [investigator["name"], investigator["occupation_name"]])
	elif selected_scenario_id == "ancient_shrine_dream":
		_log_with_portrait(_get_investigator_portrait(), "[b]調查開始[/b]\n%s（%s）在夢境中墜入一座幽暗森林。四周被無形結界封鎖，遠方可見一座腐朽的古舊神社。尋找散落的神社信物，交給本殿的哆來咪·蘇伊特，才能從這場幽夢中逃離。" % [investigator["name"], investigator["occupation_name"]])
	elif selected_scenario_id == "whispers_fogport_drug":
		_log_with_portrait(_get_investigator_portrait(), "[b]調查開始[/b]\n%s（%s）抵達夜梟鎮。急診醫師艾琳·卡特委託你追查名為「蒼白之露」的異常藥物與靜謐之家教團。你必須在滿月儀式前取得樣本、保護關鍵證人，並阻止夢境侵蝕吞沒整座小鎮。" % [investigator["name"], investigator["occupation_name"]])
	elif selected_scenario_id == "combat_test_range":
		_log_with_portrait(_get_investigator_portrait(), "[b]測試劇本開始[/b]\n%s（%s）進入戰鬥測試場。這裡有 3 名測試隊友、可重複戰鬥的場地，以及免費武器商/道具商與恢復場所。" % [investigator["name"], investigator["occupation_name"]])
		_spawn_combat_test_companions()
	else:
		_log_with_portrait(_get_investigator_portrait(), "[b]調查開始[/b]\n%s（%s）進入劇本《%s》。你必須調查異象，找出真相，並活著離開。" % [investigator["name"], investigator["occupation_name"], sc_name])
	_update_status()
	_next_event()

func _format_game_time() -> String:
	var total := maxi(0, game_minutes)
	var day := int(total / 1440) + 1
	var mins_in_day := total % 1440
	var hh := int(mins_in_day / 60)
	var mm := mins_in_day % 60
	return "第%d天 %02d:%02d" % [day, hh, mm]

func _advance_game_time(minutes: int, reason: String = "") -> void:
	if minutes <= 0:
		return
	var before_minutes := maxi(0, game_minutes)
	var day_before := int(before_minutes / 1440) + 1
	var hour_before := int(before_minutes / 60)
	game_minutes += minutes
	var after_minutes := maxi(0, game_minutes)
	var day_after := int(after_minutes / 1440) + 1
	var hour_after := int(after_minutes / 60)
	if reason != "":
		_log("[color=#adb5bd]時間流逝 +%d 分鐘（%s）｜%s[/color]" % [minutes, reason, _format_game_time()])
	# MP 自然恢復：每經過 1 小時恢復 1 點 MP，直到回滿上限
	var hours_passed := maxi(0, hour_after - hour_before)
	if hours_passed > 0 and not investigator.is_empty():
		_recover_mp(hours_passed, "自然恢復（經過 %d 小時）" % hours_passed)
	# 每一天開始時恢復 1 HP（重傷時不可每日自然回血）
	if day_after > day_before:
		for _d in range(day_before, day_after):
			_daily_recovery_tick()
	# Whispers of Fogport: full moon countdown + Ina 48h mind-tracking risk
	if selected_scenario_id == "whispers_fogport_drug" and not house_map_state.is_empty() and phase == Phase.PLAY:
		var deadline := int(house_map_state.get("wf_full_moon_deadline", -1))
		if deadline >= 0:
			var left_min := maxi(0, deadline - game_minutes)
			house_map_state["wf_full_moon_days_left"] = int(ceil(float(left_min) / 1440.0))
		if not bool(house_map_state.get("wf_ritual_stopped", false)) and deadline >= 0 and game_minutes >= deadline:
			_wf_trigger_bad_ending()
			return
		var ina_rescue_deadline := int(house_map_state.get("wf_ina_rescue_deadline", -1))
		if ina_rescue_deadline >= 0 and game_minutes >= ina_rescue_deadline and not bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false)) and not bool(house_map_state.get("wf_ina_rescue_failed_news_shown", false)):
			house_map_state["wf_ina_rescue_failed_news_shown"] = true
			house_map_state["wf_ina_dead"] = true
			house_map_state["wf_ina_death_cause"] = "sewer_body_not_rescued"
			investigator["wf_ina_dead"] = true
			_wf_ina_remove_companion_if_needed("")
			_log("[b][color=#ff6b6b]手機震動了一下：本地新聞推播[/color][/b]")
			_log("[b]夜梟鎮新聞快訊[/b]
清晨清潔人員在舊城區下水道支線發現一具女性遺體。警方初步排除意外落水，已封鎖現場調查。經校方與家屬確認，死者身分為社區大學女學生。警方表示，詳細死因仍待進一步鑑識。")
			_log("[color=#f4a261]你盯著那則短短的新聞，心裡一沉——你來得太晚了。伊娜沒能等到你把她帶離那場惡夢。[/color]")
			_lose_san(rng.randi_range(1, 4), "得知伊娜遇害的新聞")
			if _check_end():
				return
		var ina_deadline := int(house_map_state.get("wf_ina_care_deadline", -1))
		if ina_deadline >= 0 and game_minutes >= ina_deadline and bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false)) and not bool(house_map_state.get("wf_ina_mind_tracked", false)):
			house_map_state["wf_ina_mind_tracked"] = true
			house_map_state["wf_ina_dead"] = true
			investigator["wf_ina_dead"] = true
			_wf_ina_remove_companion_if_needed("")
			_log("[b][color=#ff6b6b]深夜，伊娜的藏身處傳來破門聲。[/color][/b] 你未能在 48 小時內為伊娜施打中和劑或安置妥善，教團追蹤到她的夢境殘響。等你趕到時，只剩下翻倒的椅子與牆上的藍色塗痕。")
			_lose_san(rng.randi_range(1, 4), "伊娜遭教團殺手襲擊")
			if _check_end():
				return
	_sync_mp_exhaustion_state()
	_update_status()

func _daily_recovery_tick() -> void:
	_log("[color=#90be6d]新的一天開始，進行每日恢復。[/color]")
	if not investigator.is_empty():
		if bool(investigator.get("major_wound", false)):
			_log("你有重傷標記，無法進行每日自然 HP 回復。")
		else:
			var hp_before := int(investigator.get("hp", 0))
			var max_hp := int(investigator.get("max_hp", 0))
			if hp_before > 0 and hp_before < max_hp:
				investigator["hp"] = mini(max_hp, hp_before + 1)
				_log("每日恢復：你 HP +1（%d/%d）。" % [int(investigator.get("hp",0)), max_hp])
	if _companion_can_act() or (not companion.is_empty() and int(companion.get("hp",0)) > 0):
		var chp := int(companion.get("hp", 0))
		var cmax := int(companion.get("max_hp", 0))
		if chp > 0 and chp < cmax:
			companion["hp"] = mini(cmax, chp + 1)
			_log("每日恢復：%s HP +1（%d/%d）。" % [str(companion.get("name","同行者")), int(companion.get("hp",0)), cmax])

func _refresh_hud_party_status() -> void:
	if hud_party_box == null:
		return
	for c in hud_party_box.get_children():
		c.queue_free()
	if investigator.is_empty():
		return
	var entries: Array = []
	entries.append({"name":str(investigator.get("name","調查員")), "hp":int(investigator.get("hp",0)), "max_hp":maxi(1,int(investigator.get("max_hp",1))), "color":Color("#6ec6ff")})
	for c0 in _combat_party_for_distance():
		var cd: Dictionary = c0
		entries.append({"name":str(cd.get("name","同行者")), "hp":int(cd.get("hp",0)), "max_hp":maxi(1,int(cd.get("max_hp",1))), "color":Color("#90be6d")})
	for e0 in entries:
		var e: Dictionary = e0
		var card := VBoxContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_constant_override("separation", 2)
		hud_party_box.add_child(card)
		var lbl := Label.new()
		lbl.text = "%s  HP %d/%d" % [str(e.get("name","")), int(e.get("hp",0)), int(e.get("max_hp",1))]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", e.get("color", Color("#dce6ef")))
		card.add_child(lbl)
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(0, 12)
		bar.max_value = int(e.get("max_hp",1))
		bar.value = clamp(int(e.get("hp",0)), 0, int(e.get("max_hp",1)))
		bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var hp_bg := StyleBoxFlat.new()
		hp_bg.bg_color = Color(0.0, 0.0, 0.0, 0.95)
		hp_bg.set_corner_radius_all(2)
		bar.add_theme_stylebox_override("background", hp_bg)
		var hp_fill := StyleBoxFlat.new()
		hp_fill.bg_color = _hp_bar_color(int(e.get("hp",0)), int(e.get("max_hp",1)))
		hp_fill.set_corner_radius_all(2)
		bar.add_theme_stylebox_override("fill", hp_fill)
		card.add_child(bar)

func _update_status() -> void:
	if investigator.is_empty():
		status_label.text = _format_game_time()
		_refresh_hud_party_status()
		return
	_refresh_hud_party_status()
	var body_armor_val := _current_armor_value("physical", "body")
	var head_armor_val := _current_armor_value("physical", "head")
	var armor_parts: Array[String] = []
	if body_armor_val > 0:
		armor_parts.append("身%d" % body_armor_val)
	if head_armor_val > 0:
		armor_parts.append("頭%d" % head_armor_val)
	var armor_txt := ("  護甲 %s" % "/".join(armor_parts)) if not armor_parts.is_empty() else ""
	var state_parts: Array[String] = []
	if bool(investigator.get("dying", false)):
		state_parts.append("瀕死")
	if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
		state_parts.append("MP耗盡昏迷")
	elif bool(investigator.get("unconscious", false)):
		state_parts.append("昏迷")
	if bool(investigator.get("major_wound", false)):
		state_parts.append("重傷")
	var state_txt := ("  【%s】" % "、".join(state_parts)) if not state_parts.is_empty() else ""
	var hp := int(investigator.get("hp", 0))
	var hp_max := int(investigator.get("max_hp", 0))
	var san := int(investigator.get("san", 0))
	var san_max := int(investigator.get("max_san", 0))
	var mp := int(investigator.get("mp", 0))
	var mp_max := int(investigator.get("max_mp", _mp_max_from_pow()))
	var luck := int(investigator.get("luck", 0))
	var txt := "%s  ·  %s  ·  HP %d/%d  SAN %d/%d  MP %d/%d  LUCK %d%s%s  ·  %s" % [
		str(investigator.get("name", "")),
		str(investigator.get("occupation_name", "")),
		hp, hp_max,
		san, san_max,
		mp, mp_max,
		luck,
		armor_txt,
		state_txt,
		_format_game_time()
	]
	if not companions.is_empty():
		var names: Array[String] = []
		for c in companions:
			names.append(str((c as Dictionary).get("name", "NPC")))
		txt += "  |  同行(%d/3)：%s" % [companions.size(), "、".join(names)]
	status_label.text = txt

func _skill_value(skill: String) -> int:
	var skills: Dictionary = investigator.get("skills", {})
	if skills.has(skill):
		return int(skills[skill])
	return int(BASE_SKILLS.get(skill, 10))

func _roll_d100() -> int:
	return rng.randi_range(1, 100)

func _check(skill_or_attr: String, bonus: int = 0) -> Dictionary:
	var target := 0
	var is_credit := (skill_or_attr == "信用評級" or skill_or_attr == "CR")
	if ATTR_NAMES.has(skill_or_attr):
		target = int(investigator["attrs"].get(skill_or_attr, 50))
	elif is_credit:
		target = _credit_rating_value()
	else:
		target = _skill_value(skill_or_attr)
	var armor_penalty := _armor_skill_penalty(skill_or_attr)
	target = clampi(target + bonus - armor_penalty, 1, 99)
	var roll := _roll_d100()
	var result := "失敗"
	var success := false
	if roll == 1:
		result = "大成功"; success = true
	elif roll == 100:
		result = "大失敗"; success = false
	elif roll <= int(target / 5):
		result = "極限成功"; success = true
	elif roll <= int(target / 2):
		result = "困難成功"; success = true
	elif roll <= target:
		result = "成功"; success = true
	var penalty_note := ("（護甲懲罰 -%d）" % armor_penalty) if armor_penalty > 0 else ""
	_log("[color=#8ecae6]檢定 %s[/color]：擲出 %d / 目標 %d%s → [b]%s[/b]" % [skill_or_attr, roll, target, penalty_note, result])
	# 技能成長標記：技能檢定成功時標記（屬性檢定/信用評級不標記）
	if success and not ATTR_NAMES.has(skill_or_attr) and not is_credit:
		var marks: Dictionary = investigator.get("skill_marks", {})
		marks[skill_or_attr] = true
		investigator["skill_marks"] = marks
	# POW 成長資格：通過 POW/意志對抗的精神考驗檢定成功時標記
	if success and (skill_or_attr == "POW" or skill_or_attr == "意志對抗"):
		investigator["pow_growth_eligible"] = true
	return {"roll": roll, "target": target, "success": success, "result": result}


func _sync_primary_companion() -> void:
	if companions.is_empty():
		companion = {}
		companion_selected_index = 0
		return
	if companion_selected_index < 0 or companion_selected_index >= companions.size():
		companion_selected_index = 0
	companion = companions[companion_selected_index]

func _companion_count() -> int:
	return companions.size()

func _has_companion_slot() -> bool:
	return companions.size() < 3

func _show_party_formation_menu() -> void:
	_clear_choices()
	_log("[b]隊伍編成[/b]（最多 3 人）")
	if companions.is_empty():
		_log("目前沒有同行隊友。")
	else:
		for i in range(companions.size()):
			var c: Dictionary = companions[i]
			var cid := str(c.get("id", ""))
			var cname := str(c.get("name", "同伴"))
			var mark := "（目前操作）" if i == companion_selected_index else ""
			_log("・%s%s  HP %d/%d  SAN %d/%d" % [cname, mark, int(c.get("hp",0)), int(c.get("max_hp",0)), int(c.get("san",0)), int(c.get("max_san",0))])

	# Leave options
	for i in range(companions.size()):
		var c: Dictionary = companions[i]
		var cid := str(c.get("id", ""))
		var cname := str(c.get("name", "同伴"))
		if cid == "ina_lane":
			_add_choice("請伊娜離隊（留在安全處）", func():
				_wf_ina_leave_companion("[color=#adb5bd]伊娜點頭：『好吧……我會在這裡休息。路上小心。』[/color]")
				_show_party_formation_menu()
			, false, -1, "", [], Color("#c97c7c"))
		elif cid == "evelyn_carter":
			_add_choice("請艾琳離隊（返回醫院待命）", func():
				_wf_evelyn_leave_companion("[color=#adb5bd]艾琳點頭：『好，我先回醫院待命，有需要再來找我。』[/color]")
				_show_party_formation_menu()
			, false, -1, "", [], Color("#c97c7c"))
		else:
			_add_choice("請%s離隊" % cname, func():
				_remove_companion_member(cid)
				_log("[color=#adb5bd]%s 離開了隊伍。[/color]" % cname)
				_show_party_formation_menu()
			, false, -1, "", [], Color("#c97c7c"))

	# Join options (WF)
	if selected_scenario_id == "whispers_fogport_drug":
		# Ina
		var ina_can_join := bool(house_map_state.get("wf_ina_antidote_injected", false)) and bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false))
		if ina_can_join and not _has_companion_id("ina_lane"):
			_add_choice("邀請伊娜加入隊伍", func():
				if not _wf_ina_available():
					_log("[color=#f4a261]伊娜目前不在可同行狀態。[/color]")
				elif _has_companion_id("ina_lane"):
					_log("伊娜已經在隊伍中了。")
				elif not _has_companion_slot():
					_log("[color=#f4a261]隊伍已滿（最多 3 人），請先讓一位同行者離隊。[/color]")
				else:
					_wf_ina_join_companion()
				_show_party_formation_menu()
			, false, -1, "", [], Color("#9ad1a3"))
		# Evelyn
		var eve_can_join := bool(house_map_state.get("wf_antidote_ready", false)) and not bool(house_map_state.get("wf_evelyn_dead", false))
		if eve_can_join and not _has_companion_id("evelyn_carter"):
			_add_choice("邀請艾琳加入隊伍（醫師/支援）", func():
				if bool(house_map_state.get("wf_evelyn_dead", false)):
					_log("[color=#f4a261]艾琳已無法同行。[/color]")
				elif _has_companion_id("evelyn_carter"):
					_log("艾琳已經在隊伍中了。")
				elif not _has_companion_slot():
					_log("[color=#f4a261]隊伍已滿（最多 3 人），請先讓一位同行者離隊。[/color]")
				else:
					_wf_evelyn_join_companion()
				_show_party_formation_menu()
			, false, -1, "", [], Color("#9ad1a3"))

	_add_choice("返回地圖", func():
		if not house_map_state.is_empty():
			_show_house_map()
		else:
			_show_title()
	)

func _get_companion_by_id(cid: String) -> Dictionary:
	for c in companions:
		if str((c as Dictionary).get("id", "")) == cid:
			return c
	return {}

func _has_companion_id(cid: String) -> bool:
	return not _get_companion_by_id(cid).is_empty()

func _add_companion_member(c: Dictionary) -> bool:
	var nc := _normalize_companion(c)
	var cid := str(nc.get("id", ""))
	if cid != "" and _has_companion_id(cid):
		# replace existing
		for i in range(companions.size()):
			if str((companions[i] as Dictionary).get("id", "")) == cid:
				companions[i] = nc
				_sync_primary_companion()
				return true
	if companions.size() >= 3:
		return false
	companions.append(nc)
	_sync_primary_companion()
	return true

func _remove_companion_member(cid: String) -> bool:
	for i in range(companions.size()):
		if str((companions[i] as Dictionary).get("id", "")) == cid:
			companions.remove_at(i)
			_sync_primary_companion()
			return true
	return false
func _normalize_companion(c: Dictionary) -> Dictionary:
	var out := c.duplicate(true)
	var attrs: Dictionary = out.get("attrs", {})
	for k in ATTR_NAMES:
		if not attrs.has(k):
			attrs[k] = 50
	out["attrs"] = attrs
	if not out.has("max_hp"):
		out["max_hp"] = maxi(1, int(out.get("hp", 10)))
	if not out.has("hp"):
		out["hp"] = int(out.get("max_hp", 10))
	if not out.has("san"):
		out["san"] = int(attrs.get("POW", 50))
	if not out.has("max_san"):
		out["max_san"] = int(out.get("san", int(attrs.get("POW", 50))))
	if not out.has("max_mp"):
		out["max_mp"] = int(floor(int(attrs.get("POW", 50)) / 5.0))
	if not out.has("mp"):
		out["mp"] = int(out.get("max_mp", int(floor(int(attrs.get("POW", 50)) / 5.0))))
	if not out.has("luck"):
		out["luck"] = int(attrs.get("LUCK", 50))
	if not out.has("role"):
		out["role"] = str(out.get("occupation_name", "同行者"))
	if not out.has("skills"):
		out["skills"] = {}
	# inventory / equipment
	if not out.has("items") or not (out.get("items") is Array):
		out["items"] = []
	if not out.has("max_item_slots"):
		out["max_item_slots"] = 8
	if not out.has("weapons") or not (out.get("weapons") is Array):
		out["weapons"] = ["unarmed"]
	var cws: Array = out.get("weapons", [])
	if not cws.has("unarmed"):
		cws.insert(0, "unarmed")
	out["weapons"] = cws
	if not out.has("armors") or not (out.get("armors") is Array):
		out["armors"] = []
	if not out.has("first_aid_treated_this_injury"):
		out["first_aid_treated_this_injury"] = false
	if not out.has("medicine_treated_this_injury"):
		out["medicine_treated_this_injury"] = false
	if not out.has("last_injury_game_minutes"):
		out["last_injury_game_minutes"] = -999999
	var ceq: Dictionary = out.get("equipment", {})
	if not ceq.has("weapon"):
		ceq["weapon"] = str(out.get("equipped_weapon", "unarmed"))
	if not ceq.has("armor_head"): ceq["armor_head"] = ""
	if not ceq.has("armor_body"): ceq["armor_body"] = ""
	var cw := str(ceq.get("weapon", "unarmed"))
	if _get_weapon(cw).is_empty() or not out.get("weapons", []).has(cw):
		cw = "unarmed"
	ceq["weapon"] = cw
	out["equipped_weapon"] = cw
	for slot_key in ["armor_head", "armor_body"]:
		var aid := str(ceq.get(slot_key, ""))
		if aid == "":
			continue
		var ad := _get_armor(aid)
		if ad.is_empty() or not out.get("armors", []).has(aid):
			ceq[slot_key] = ""
			continue
		var atype := str(ad.get("type", "body"))
		if slot_key == "armor_head" and atype != "head":
			ceq[slot_key] = ""
		elif slot_key == "armor_body" and atype not in ["body", "shield"]:
			ceq[slot_key] = ""
	out["equipment"] = ceq
	return out

func _ensure_companion_complete() -> void:
	if companion.is_empty():
		return
	var cid := str(companion.get("id", ""))
	companion = _normalize_companion(companion)
	var wrote := false
	if cid != "":
		for i in range(companions.size()):
			if str((companions[i] as Dictionary).get("id", "")) == cid:
				companions[i] = companion
				companion_selected_index = i
				wrote = true
				break
	if not wrote and not companions.is_empty() and companion_selected_index >= 0 and companion_selected_index < companions.size():
		companions[companion_selected_index] = companion

func _ensure_companion_inventory_state() -> void:
	if companion.is_empty():
		return
	var cid := str(companion.get("id", ""))
	companion = _normalize_companion(companion)
	var wrote := false
	if cid != "":
		for i in range(companions.size()):
			if str((companions[i] as Dictionary).get("id", "")) == cid:
				companions[i] = companion
				companion_selected_index = i
				wrote = true
				break
	if not wrote and not companions.is_empty() and companion_selected_index >= 0 and companion_selected_index < companions.size():
		companions[companion_selected_index] = companion

func _companion_items() -> Array:
	_ensure_companion_inventory_state()
	return companion.get("items", []) if not companion.is_empty() else []

func _companion_weapons() -> Array:
	_ensure_companion_inventory_state()
	return companion.get("weapons", []) if not companion.is_empty() else []

func _companion_armors() -> Array:
	_ensure_companion_inventory_state()
	return companion.get("armors", []) if not companion.is_empty() else []

func _companion_can_carry_item() -> bool:
	if companion.is_empty():
		return false
	_ensure_companion_inventory_state()
	return _companion_items().size() < int(companion.get("max_item_slots", 8))

func _companion_add_item(item_id: String) -> bool:
	if companion.is_empty():
		return false
	_ensure_companion_inventory_state()
	var items: Array = companion.get("items", [])
	if items.size() >= int(companion.get("max_item_slots", 8)):
		_log("[color=#f4a261]%s 的物品欄已滿，無法取得 %s。[/color]" % [str(companion.get("name","同行者")), _item_display_name_any(item_id)])
		return false
	items.append(item_id)
	companion["items"] = items
	return true

func _companion_remove_item(item_id: String) -> bool:
	if companion.is_empty():
		return false
	_ensure_companion_inventory_state()
	var items: Array = companion.get("items", [])
	if not items.has(item_id):
		return false
	items.erase(item_id)
	companion["items"] = items
	return true

func _companion_add_weapon(weapon_id: String) -> bool:
	if companion.is_empty() or _get_weapon(weapon_id).is_empty():
		return false
	_ensure_companion_inventory_state()
	var ws: Array = companion.get("weapons", [])
	if not ws.has(weapon_id):
		ws.append(weapon_id)
		companion["weapons"] = ws
	return true

func _companion_add_armor(armor_id: String) -> bool:
	if companion.is_empty() or _get_armor(armor_id).is_empty():
		return false
	_ensure_companion_inventory_state()
	var ars: Array = companion.get("armors", [])
	if not ars.has(armor_id):
		ars.append(armor_id)
		companion["armors"] = ars
	return true

func _companion_remove_weapon(weapon_id: String) -> bool:
	if companion.is_empty(): return false
	_ensure_companion_inventory_state()
	var ws: Array = companion.get("weapons", [])
	if not ws.has(weapon_id): return false
	if str(companion.get("equipped_weapon", "unarmed")) == weapon_id:
		companion["equipped_weapon"] = "unarmed"
		var ceq: Dictionary = companion.get("equipment", {})
		ceq["weapon"] = "unarmed"
		companion["equipment"] = ceq
	if weapon_id != "unarmed":
		ws.erase(weapon_id)
		companion["weapons"] = ws
	return true

func _companion_remove_armor(armor_id: String) -> bool:
	if companion.is_empty(): return false
	_ensure_companion_inventory_state()
	var ars: Array = companion.get("armors", [])
	if not ars.has(armor_id): return false
	var ceq: Dictionary = companion.get("equipment", {})
	for slot_key in ["armor_head", "armor_body"]:
		if str(ceq.get(slot_key, "")) == armor_id:
			ceq[slot_key] = ""
	companion["equipment"] = ceq
	ars.erase(armor_id)
	companion["armors"] = ars
	return true

func _is_companion_item_equipped(item_id: String) -> bool:
	if companion.is_empty(): return false
	_ensure_companion_inventory_state()
	if str(companion.get("equipped_weapon", "unarmed")) == item_id:
		return true
	var ceq: Dictionary = companion.get("equipment", {})
	return str(ceq.get("armor_head", "")) == item_id or str(ceq.get("armor_body", "")) == item_id

func _is_player_item_equipped(item_id: String) -> bool:
	_ensure_inventory_state()
	if str(investigator.get("equipped_weapon", "unarmed")) == item_id:
		return true
	var eq: Dictionary = investigator.get("equipment", {})
	return str(eq.get("armor_head", "")) == item_id or str(eq.get("armor_body", "")) == item_id

func _transfer_item_player_to_companion_to_id(item_id: String, cid: String) -> bool:
	var target_idx := -1
	for i in range(companions.size()):
		if str((companions[i] as Dictionary).get("id", "")) == cid:
			target_idx = i
			break
	if target_idx < 0:
		return false
	var prev_idx := companion_selected_index
	companion_selected_index = target_idx
	companion = companions[target_idx]
	var ok := _transfer_item_player_to_companion(item_id)
	# restore previous primary selection
	if prev_idx >= 0 and prev_idx < companions.size():
		companion_selected_index = prev_idx
		companion = companions[prev_idx]
	else:
		_sync_primary_companion()
	return ok

func _transfer_item_player_to_companion(item_id: String) -> bool:
	if companion.is_empty(): return false
	_ensure_inventory_state(); _ensure_companion_inventory_state()
	if _is_key_progress_item(item_id):
		_log("[color=#f4a261]關鍵物品不能交換：%s[/color]" % _item_display_name_any(item_id))
		return false
	if _is_player_item_equipped(item_id):
		_log("[color=#f4a261]請先卸下已裝備的物品再交換：%s[/color]" % _item_display_name_any(item_id))
		return false
	var moved := false
	var items: Array = investigator.get("items", [])
	var ws: Array = investigator.get("weapons", [])
	var ars: Array = investigator.get("armors", [])
	if items.has(item_id):
		if not _companion_can_carry_item():
			_log("[color=#f4a261]%s 的物品欄已滿。[/color]" % str(companion.get("name","同行者")))
			return false
		items.erase(item_id); investigator["items"] = items
		_companion_add_item(item_id)
		moved = true
	elif ws.has(item_id) and item_id != "unarmed":
		ws.erase(item_id); investigator["weapons"] = ws
		_companion_add_weapon(item_id)
		moved = true
	elif ars.has(item_id):
		ars.erase(item_id); investigator["armors"] = ars
		_companion_add_armor(item_id)
		moved = true
	if moved:
		_log("[color=#90be6d]已將 %s 交給 %s。[/color]" % [_item_display_name_any(item_id), str(companion.get("name","同行者"))])
		_show_weapon_panel()
	return moved

func _transfer_item_companion_to_player(item_id: String) -> bool:
	if companion.is_empty(): return false
	_ensure_inventory_state(); _ensure_companion_inventory_state()
	if _is_key_progress_item(item_id):
		_log("[color=#f4a261]關鍵物品不能交換：%s[/color]" % _item_display_name_any(item_id))
		return false
	if _is_companion_item_equipped(item_id):
		_log("[color=#f4a261]請先卸下同行者已裝備的物品再交換：%s[/color]" % _item_display_name_any(item_id))
		return false
	var moved := false
	var items: Array = companion.get("items", [])
	var ws: Array = companion.get("weapons", [])
	var ars: Array = companion.get("armors", [])
	var p_items: Array = investigator.get("items", [])
	var p_ws: Array = investigator.get("weapons", [])
	var p_ars: Array = investigator.get("armors", [])
	if items.has(item_id):
		if p_items.size() >= int(investigator.get("max_item_slots", 12)):
			_log("[color=#f4a261]你的物品欄已滿。[/color]")
			return false
		items.erase(item_id); companion["items"] = items
		p_items.append(item_id); investigator["items"] = p_items
		moved = true
	elif ws.has(item_id) and item_id != "unarmed":
		ws.erase(item_id); companion["weapons"] = ws
		if not p_ws.has(item_id): p_ws.append(item_id); investigator["weapons"] = p_ws
		moved = true
	elif ars.has(item_id):
		ars.erase(item_id); companion["armors"] = ars
		if not p_ars.has(item_id): p_ars.append(item_id); investigator["armors"] = p_ars
		moved = true
	if moved:
		_log("[color=#90be6d]已從 %s 取得 %s。[/color]" % [str(companion.get("name","同行者")), _item_display_name_any(item_id)])
		_show_weapon_panel()
	return moved

func _companion_equip_weapon(weapon_id: String) -> void:
	if companion.is_empty(): return
	_ensure_companion_inventory_state()
	if _get_weapon(weapon_id).is_empty(): return
	if not _companion_weapons().has(weapon_id):
		_log("[color=#f4a261]%s 尚未擁有這把武器。[/color]" % str(companion.get("name","同行者")))
		_show_weapon_panel(); return
	companion["equipped_weapon"] = weapon_id
	var ceq: Dictionary = companion.get("equipment", {})
	ceq["weapon"] = weapon_id
	companion["equipment"] = ceq
	_log("[color=#90be6d]%s 已裝備武器：%s[/color]" % [str(companion.get("name","同行者")), _weapon_display_name(weapon_id)])
	_show_weapon_panel()

func _companion_equip_armor(armor_id: String, slot: String = "") -> void:
	if companion.is_empty(): return
	_ensure_companion_inventory_state()
	var ceq: Dictionary = companion.get("equipment", {})
	var cname := str(companion.get("name","同行者"))
	if armor_id == "":
		if slot == "head":
			ceq["armor_head"] = ""
			_log("[color=#90be6d]%s 已卸下頭部護甲。[/color]" % cname)
		elif slot == "body":
			ceq["armor_body"] = ""
			_log("[color=#90be6d]%s 已卸下身體護甲。[/color]" % cname)
		else:
			if str(ceq.get("armor_body","")) != "": ceq["armor_body"] = ""
			elif str(ceq.get("armor_head","")) != "": ceq["armor_head"] = ""
		companion["equipment"] = ceq
		_show_weapon_panel(); return
	if _get_armor(armor_id).is_empty(): return
	if not _companion_armors().has(armor_id):
		_log("[color=#f4a261]%s 尚未擁有這件護甲。[/color]" % cname)
		_show_weapon_panel(); return
	var a := _get_armor(armor_id)
	var atype := str(a.get("type", "body"))
	var target_slot := slot
	if target_slot == "":
		target_slot = "head" if atype == "head" else "body"
	if target_slot == "head" and atype != "head":
		_log("[color=#f4a261]這件護甲不能裝備在頭部欄位。[/color]"); _show_weapon_panel(); return
	if target_slot == "body" and atype not in ["body", "shield"]:
		_log("[color=#f4a261]這件護甲不能裝備在身體欄位。[/color]"); _show_weapon_panel(); return
	var slot_key := "armor_head" if target_slot == "head" else "armor_body"
	ceq[slot_key] = armor_id
	companion["equipment"] = ceq
	var slot_name := "頭部" if target_slot == "head" else "身體"
	_log("[color=#90be6d]%s 已裝備%s護甲：%s[/color]" % [cname, slot_name, str(a.get("name",""))])
	_show_weapon_panel()

func _companion_can_act() -> bool:
	return not companion.is_empty() and int(companion.get("hp", 0)) > 0

func _companion_skill_value(skill_or_attr: String) -> int:
	if companion.is_empty():
		return 0
	if skill_or_attr == "信用評級" or skill_or_attr == "CR":
		return int(companion.get("credit_rating", 20))
	if ATTR_NAMES.has(skill_or_attr):
		var attrs: Dictionary = companion.get("attrs", {})
		return int(attrs.get(skill_or_attr, 30))
	var skills: Dictionary = companion.get("skills", {})
	return int(skills.get(skill_or_attr, 25))


func _companion_skill_value_from_data(cd: Dictionary, skill_or_attr: String) -> int:
	var cskills: Dictionary = cd.get("skills", {})
	var cattrs: Dictionary = cd.get("attrs", {})
	if cskills.has(skill_or_attr):
		return int(cskills.get(skill_or_attr, 0))
	if cattrs.has(skill_or_attr):
		return int(cattrs.get(skill_or_attr, 0))
	if skill_or_attr == "credit_rating" or skill_or_attr == "信用評級" or skill_or_attr == "信用":
		return int(cd.get("credit_rating", cskills.get("信用", 0)))
	return int(cskills.get(skill_or_attr, 25))

func _check_with_companion(skill_or_attr: String, bonus: int = 0) -> Dictionary:
	# 優先用玩家與同伴中能力最高者進行檢定（套用 bonus/penalty）
	var best_name := str(investigator.get("name", "調查員"))
	var best_target := clampi(_skill_value(skill_or_attr), 1, 99)
	var best_is_player := true
	var candidates: Array = []
	if not companions.is_empty():
		candidates = companions
	elif _companion_can_act():
		candidates = [companion]
	for c in candidates:
		if not (c is Dictionary):
			continue
		var cd: Dictionary = c
		var cid := str(cd.get("id", ""))
		if cid == "":
			continue
		if int(cd.get("hp", 0)) <= 0:
			continue
		var ctarget := clampi(_companion_skill_value_from_data(cd, skill_or_attr), 1, 99)
		if ctarget > best_target:
			best_target = ctarget
			best_name = str(cd.get("name", "同伴"))
			best_is_player = false
	var final_target := clampi(best_target + bonus, 1, 99)
	if best_is_player:
		return _check(skill_or_attr, bonus)
	var roll := _roll_d100()
	var success := roll <= final_target
	var result := "成功" if success else "失敗"
	_log("[color=#b8c0ff]由 %s 進行檢定 %s[/color]（取全隊最高者）：擲出 %d / 目標 %d → [b]%s[/b]" % [best_name, skill_or_attr, roll, final_target, result])
	return {"roll": roll, "target": final_target, "success": success, "result": result}

func _best_social_check_with_companion(bonus: int = 0) -> Dictionary:
	# 與 NPC 交涉：可使用 話術 / 心理學 / 外貌(APP) / 信用評級（全隊取最高者）
	var candidates := ["話術", "心理學", "APP", "信用評級"]
	var best_skill := "話術"
	var best_target := -1
	var party: Array = []
	if not companions.is_empty():
		party = companions
	elif _companion_can_act():
		party = [companion]
	for sk in candidates:
		var t := 0
		if sk == "APP":
			t = int(investigator.get("attrs", {}).get("APP", 50))
		elif sk == "信用評級":
			t = _credit_rating_value()
		else:
			t = _skill_value(sk)
		for c in party:
			if not (c is Dictionary):
				continue
			var cd: Dictionary = c
			if int(cd.get("hp", 0)) <= 0:
				continue
			var ct := 0
			if sk == "APP":
				ct = int(cd.get("attrs", {}).get("APP", 0))
			elif sk == "信用評級":
				ct = int(cd.get("credit_rating", cd.get("skills", {}).get("信用", 0)))
			else:
				ct = _companion_skill_value_from_data(cd, sk)
			if ct > t:
				t = ct
		if t > best_target:
			best_target = t
			best_skill = sk
	_log("[color=#c8d6d8]社交判定：自動採用全隊最有利方式（話術/心理學/外貌/信用評級）→ %s[/color]" % best_skill)
	return _check_with_companion(best_skill, bonus)

func _lose_san(amount: int, reason: String) -> void:
	var san := int(investigator.get("san", 0)) - amount
	investigator["san"] = maxi(san, 0)
	_log("[color=#f4a261]理智損失 %d[/color]：%s（SAN %d/%d）" % [amount, reason, investigator["san"], investigator["max_san"]])
	_update_status()

func _heal_san(amount: int, reason: String) -> void:
	var san := mini(int(investigator.get("max_san", 0)), int(investigator.get("san", 0)) + amount)
	investigator["san"] = san
	_log("[color=#90be6d]理智恢復 %d[/color]：%s（SAN %d/%d）" % [amount, reason, san, investigator["max_san"]])
	_update_status()

func _major_wound_threshold() -> int:
	var max_hp := maxi(1, int(investigator.get("max_hp", 1)))
	return int(floor(float(max_hp) / 2.0))

func _is_major_wound_damage(amount: int) -> bool:
	return amount >= _major_wound_threshold()

func _check_major_wound_recovery() -> void:
	if not bool(investigator.get("major_wound", false)):
		return
	var max_hp := maxi(1, int(investigator.get("max_hp", 1)))
	var hp := int(investigator.get("hp", 0))
	if hp > _major_wound_threshold():
		investigator["major_wound"] = false
		_log("[color=#90be6d]重傷標記已解除（HP 已恢復到最大HP的一半以上）。[/color]")

func _clear_dying_state() -> void:
	investigator["dying"] = false
	investigator["temp_hp_stabilized"] = false
	investigator["death_check_failed"] = false
	investigator["shock_unconscious"] = false
	if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
		investigator["unconscious"] = true
	else:
		investigator["unconscious"] = false

func _check_temp_hp_worsen() -> void:
	# 臨時HP脆弱：場景結束後可能再次惡化
	if not bool(investigator.get("temp_hp_stabilized", false)):
		return
	if int(investigator.get("hp", 0)) <= 0:
		return
	if rng.randf() < 0.5:
		_log("[color=#f4a261]臨時穩定的傷勢惡化了！你需要醫學治療。[/color]")
		investigator["hp"] = 0
		if bool(investigator.get("major_wound", false)):
			investigator["dying"] = true
			investigator["unconscious"] = true
			investigator["temp_hp_stabilized"] = false
			_log("[color=#ff4d4f]你再次陷入瀕死狀態。[/color]")
		else:
			investigator["unconscious"] = true
			investigator["temp_hp_stabilized"] = false
			_log("[color=#f4a261]你再次陷入昏迷。[/color]")
		_update_status()

func _lose_hp(amount: int, reason: String, damage_type: String = "physical", hit_location: String = "body") -> void:
	var max_hp := maxi(1, int(investigator.get("max_hp", 1)))

	var armor := _current_armor_value(damage_type, hit_location)
	var final_amount := maxi(0, amount - armor)
	var seal := int(investigator.get("guardian_seal_active", 0))
	if seal > 0 and final_amount > 0:
		var seal_reduce := 1
		final_amount = maxi(0, final_amount - seal_reduce)
		investigator["guardian_seal_active"] = maxi(0, seal - 1)
		_log("[color=#90be6d]守護結界印吸收了部分衝擊（-1 傷害，剩餘 %d 次）。[/color]" % int(investigator.get("guardian_seal_active",0)))
	var ward := int(investigator.get("flesh_ward_hp", 0))
	var ward_absorb := 0
	if ward > 0 and final_amount > 0:
		ward_absorb = mini(ward, final_amount)
		final_amount -= ward_absorb
		investigator["flesh_ward_hp"] = ward - ward_absorb
		_log("[color=#90be6d]肉身護幕吸收 %d 傷害（剩餘護幕 %d）。[/color]" % [ward_absorb, int(investigator.get("flesh_ward_hp",0))])

	# 規則3：單次實際傷害（減傷後）>= 最大HP上限 -> 直接死亡
	if final_amount >= max_hp:
		investigator["hp"] = 0
		_log("[color=#ff4d4f]致命傷害 %d[/color]：%s（單次實際傷害 >= 最大HP %d；原始傷害 %d）" % [final_amount, reason, max_hp, amount])
		_update_status()
		_end_game(false, "[b]結局：當場死亡[/b]
你承受了超過肉體極限的單次傷害（實際傷害 %d >= 最大HP %d），當場死亡，無法挽回。
[b]結果：死亡[/b]" % [final_amount, max_hp], "dead")
		return
	var hp_before := int(investigator.get("hp", 0))
	var hp := hp_before - final_amount
	investigator["hp"] = maxi(hp, 0)
	if final_amount > 0:
		investigator["last_injury_game_minutes"] = game_minutes
		investigator["medicine_treated_this_injury"] = false
		investigator["first_aid_treated_this_injury"] = false
		investigator["injured_in_combat"] = bool(combat_state.get("active", false))
		if bool(combat_state.get("active", false)):
			combat_state["someone_injured"] = true
	if armor > 0 and amount > 0:
		var loc_txt := "頭部護甲" if hit_location == "head" else "身體護甲"
		_log("[color=#e76f51]生命損失 %d[/color]：%s（原始 %d - %s %d - 護幕/結界 %d = %d，HP %d/%d）" % [final_amount, reason, amount, loc_txt, armor, ward_absorb, final_amount, investigator["hp"], max_hp])
	else:
		_log("[color=#e76f51]生命損失 %d[/color]：%s（HP %d/%d）" % [final_amount, reason, investigator["hp"], max_hp])
	# 重傷判定：單次傷害 >= 最大HP的一半（無條件捨去）
	var got_major_wound := false
	if _is_major_wound_damage(final_amount):
		var was_major := bool(investigator.get("major_wound", false))
		investigator["major_wound"] = true
		_log("[color=#f4a261]你受到重傷（Major Wound）！[/color]（單次傷害 %d >= 重傷門檻 %d）" % [amount, _major_wound_threshold()])
		if not was_major:
			# 立刻進行 CON 檢定
			var con_val := int(investigator.get("attrs", {}).get("CON", 50))
			var con_roll := _roll_d100()
			var con_ok := con_roll <= clampi(con_val, 1, 99)
			_log("[color=#8ecae6]重傷 CON 檢定[/color]：擲出 %d / 目標 %d → %s" % [con_roll, clampi(con_val,1,99), "成功" if con_ok else "失敗"])
			if con_ok:
				_log("你靠著意志力撐住，保持清醒。")
			else:
				_log("[color=#f4a261]你因劇痛或休克當場倒地昏迷。[/color]")
				investigator["unconscious"] = true
				investigator["shock_unconscious"] = true
				# 若HP尚未歸零，這是重傷昏迷（非瀕死）除非之後HP歸零
	_update_status()

	if int(investigator.get("hp", 0)) <= 0:
		if bool(investigator.get("major_wound", false)):
			# 規則1：重傷 + HP歸零 -> 瀕死
			investigator["dying"] = true
			investigator["unconscious"] = true
			investigator["temp_hp_stabilized"] = false
			_log("[color=#ff4d4f]你陷入瀕死（Dying）！[/color]你倒地昏迷且生命正在流逝。每個戰鬥回合結束需進行 CON 檢定，失敗一次即死亡。隊友可用急救穩定，再用醫學正式治療。")
		else:
			# 規則2：無重傷 + HP歸零 -> 單純昏迷
			investigator["dying"] = false
			investigator["unconscious"] = true
			investigator["temp_hp_stabilized"] = false
			_log("[color=#f4a261]你陷入昏迷！[/color]（無重傷狀態）不需要死亡檢定。隊友可用急救(+1 HP)或醫學(+1D3 HP)喚醒。")
		_update_status()

func _heal_hp(amount: int, reason: String) -> void:
	var hp := mini(int(investigator.get("max_hp",0)), int(investigator.get("hp",0)) + amount)
	investigator["hp"] = hp
	_log("[color=#90be6d]回復 %d HP[/color]：%s（HP %d/%d）" % [amount, reason, hp, investigator["max_hp"]])
	_check_major_wound_recovery()
	_update_status()

func _item_is_medical_equipment(item_id: String) -> bool:
	var sid := str(item_id)
	if sid == "first_aid_kit":
		return true
	var g := _get_gear(sid)
	return not g.is_empty() and str(g.get("type","")) == "medical"

func _has_medical_equipment() -> bool:
	_ensure_inventory_state()
	# medical environment/location counts
	var loc := ""
	if not house_map_state.is_empty():
		loc = str(house_map_state.get("current_landmark", ""))
	if loc in ["fogport_hospital", "hospital_entrance", "back_alley_clinic"]:
		return true
	# protagonist inventory/warehouse via normal item checks
	if _has_item("first_aid_kit"):
		return true
	for it in investigator.get("items", []):
		if _item_is_medical_equipment(str(it)):
			return true
	for it in investigator.get("warehouse", []):
		if _item_is_medical_equipment(str(it)):
			return true
	# companions inventory
	for c in companions:
		if not (c is Dictionary):
			continue
		for it in (c as Dictionary).get("items", []):
			if _item_is_medical_equipment(str(it)):
				return true
	return false

func _pick_medicine_target() -> Dictionary:
	var candidates: Array[Dictionary] = []
	if _first_aid_missing_hp(investigator) > 0 and not bool(investigator.get("medicine_treated_this_injury", false)):
		candidates.append({"kind":"investigator", "ref": investigator, "name": str(investigator.get("name", "調查員")), "missing": _first_aid_missing_hp(investigator)})
	for c in companions:
		if not (c is Dictionary):
			continue
		var cd: Dictionary = c
		if bool(cd.get("dead", false)):
			continue
		var missing := _first_aid_missing_hp(cd)
		if missing <= 0 or bool(cd.get("medicine_treated_this_injury", false)):
			continue
		candidates.append({"kind":"companion", "ref": cd, "name": str(cd.get("name", "同伴")), "missing": missing})
	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a, b): return int(a.get("missing", 0)) > int(b.get("missing", 0)))
	return candidates[0]

func _player_medicine_treatment() -> void:
	if investigator.is_empty():
		return
	if not _has_medical_equipment():
		_log("[color=#f4a261]醫學治療需要至少 1 小時，且需在醫院/診所或具備合適的醫療器材與藥品。[/color]")
		return
	var target := _pick_medicine_target()
	if target.is_empty():
		_log("[color=#f4a261]目前沒有可接受醫學治療的傷者（可能無人受傷或本次傷勢已治療過）。[/color]")
		return
	var kind := str(target.get("kind", ""))
	var tref: Dictionary = target.get("ref", {})
	var tname := str(target.get("name", "目標"))

	var any_companion_can_act := false
	var party: Array = []
	if not companions.is_empty():
		party = companions
	elif not companion.is_empty():
		party = [companion]
	for c in party:
		if c is Dictionary and not bool((c as Dictionary).get("dead", false)) and not bool((c as Dictionary).get("unconscious", false)):
			any_companion_can_act = true
			break
	if kind == "investigator" and bool(investigator.get("unconscious", false)) and not bool(investigator.get("temp_hp_stabilized", false)) and not any_companion_can_act:
		_log("[color=#f4a261]你目前無法自行進行醫學治療，且沒有可行動的同伴協助。[/color]")
		return
	var dying := bool(tref.get("dying", false))
	var stabilized := bool(tref.get("temp_hp_stabilized", false))
	if dying and not stabilized:
		_log("[color=#f4a261]%s 處於瀕死，無法以一般醫學治療直接處理，需先急救穩定。[/color]" % tname)
		return
	if bool(tref.get("medicine_treated_this_injury", false)):
		_log("[color=#f4a261]%s 這一波傷勢已接受過一次醫學治療；需等到再次受傷後才能再接受醫學治療。[/color]" % tname)
		return

	# Takes at least 1 hour
	_advance_game_time(60, "醫學治療")
	var med_bonus := 0
	var has_chem := _has_item("chemistry_kit")
	var has_pharm := _has_item("pharmacology_manual")
	var has_anti := _has_item("antiseptic")
	for _c in companions:
		if _c is Dictionary:
			var _items: Array = (_c as Dictionary).get("items", [])
			if _items.has("chemistry_kit"): has_chem = true
			if _items.has("pharmacology_manual"): has_pharm = true
			if _items.has("antiseptic"): has_anti = true
	if has_chem: med_bonus += 20
	if has_pharm: med_bonus += 10
	if has_anti: med_bonus += 5
	if med_bonus > 0:
		_log("運用了藥品/器材/藥學工具輔助治療。")

	var injury_min := int(tref.get("last_injury_game_minutes", -999999))
	var minutes_since := 999999
	if tref.has("last_injury_game_minutes"):
		minutes_since = maxi(0, game_minutes - injury_min)
	var hard := minutes_since > 1440
	if hard:
		_log("[color=#f4a261]距離受傷已超過 24 小時，醫學檢定難度提升為困難（需一半以下）。[/color]")

	# pick best medicine actor (party)
	var best_name := str(investigator.get("name", "調查員"))
	var best_target := clampi(_skill_value("醫學") + med_bonus, 1, 99)
	var party2: Array = []
	if not companions.is_empty():
		party2 = companions
	elif not companion.is_empty():
		party2 = [companion]
	for c in party2:
		if not (c is Dictionary):
			continue
		var cd: Dictionary = c
		if bool(cd.get("dead", false)) or bool(cd.get("unconscious", false)):
			continue
		var tv := clampi(_companion_skill_value_from_data(cd, "醫學") + med_bonus, 1, 99)
		if tv > best_target:
			best_target = tv
			best_name = str(cd.get("name", "同伴"))
	var need := maxi(1, int(best_target / 2)) if hard else best_target
	var roll := _roll_d100()
	var success := roll <= need
	_log("[color=#b8c0ff]由 %s 進行醫學檢定%s[/color]：擲出 %d / 目標 %d → [b]%s[/b]" % [best_name, "（困難）" if hard else "", roll, need, "成功" if success else "失敗"])
	_log("[color=#adb5bd]醫學治療目標：%s（優先處理 HP 損失較多者）[/color]" % tname)
	if not success:
		_log("醫學治療未成功，傷勢沒有明顯改善。")
		_update_status()
		return

	var heal := rng.randi_range(1, 3)
	var hp_before := int(tref.get("hp", 0))
	var max_hp := int(tref.get("max_hp", 0))
	var new_hp := mini(max_hp, hp_before + heal)
	tref["hp"] = new_hp
	tref["medicine_treated_this_injury"] = true
	if kind == "investigator":
		if bool(tref.get("temp_hp_stabilized", false)) or bool(tref.get("dying", false)):
			_clear_dying_state()
			if bool(tref.get("unconscious", false)) and not (bool(tref.get("mp_exhausted", false)) and int(tref.get("mp", 0)) <= 0):
				tref["unconscious"] = false
				tref["shock_unconscious"] = false
		_log("[color=#90be6d]醫學治療成功：%s 恢復 %d HP（HP %d/%d）。[/color]" % [tname, heal, int(tref.get("hp",0)), max_hp])
	else:
		_log("[color=#90be6d]醫學治療成功：%s 恢復 %d HP（HP %d/%d）。[/color]" % [tname, heal, int(tref.get("hp",0)), max_hp])
		_sync_primary_companion()
	_check_major_wound_recovery()
	_update_status()

func _companion_armor_value(damage_type: String = "physical", hit_location: String = "body") -> int:
	if companion.is_empty():
		return 0
	_ensure_companion_inventory_state()
	var slot := "head" if hit_location == "head" else "body"
	var ceq: Dictionary = companion.get("equipment", {})
	var armor_id := str(ceq.get("armor_head" if slot == "head" else "armor_body", ""))
	if armor_id == "":
		return 0
	var a := _get_armor(armor_id)
	if a.is_empty():
		return 0
	var val := int(a.get("armor", 0))
	if armor_id == "stab_vest" and damage_type == "bullet":
		val = 1
	if armor_id == "thick_winter_coat" and damage_type == "bullet":
		val = 0
	if armor_id == "safety_helmet" and damage_type == "bullet":
		val = 0
	return maxi(0, val)

func _wf_handle_evelyn_death(cause: String = "") -> void:
	if selected_scenario_id != "whispers_fogport_drug":
		return
	if bool(house_map_state.get("wf_evelyn_dead", false)):
		return
	house_map_state["wf_evelyn_dead"] = true
	house_map_state["wf_evelyn_last_words_done"] = true
	investigator["wf_evelyn_dead"] = true
	var kept: Array = []
	for c in companions:
		if c is Dictionary and str((c as Dictionary).get("id", "")) == "evelyn_carter":
			continue
		kept.append(c)
	companions = kept
	if str(companion.get("id", "")) == "evelyn_carter":
		companion = companions[0] if not companions.is_empty() else {}
	_sync_primary_companion()
	_log("[b][color=#f4a261]主線劇情：艾琳的遺言[/color][/b]")
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n她的呼吸變得又淺又急，手卻還緊緊抓著你的衣袖，像是怕你在她說完之前就轉身離開。血色從她臉上退去，但她的眼神還死死撐著，硬把最後一點清醒留給你。")
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『聽我說……咳……別慌。』她勉強扯出一點像安撫病人的笑意，聲音卻已經斷斷續續。『我知道自己撐不過去了。這次……輪到我失敗了。』")
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『我家裡……公寓天花板上，有一塊鬆動的暗格。以前我怕被人盯上，才把最重要的東西藏在那裡。』她喘了口氣，像是用盡力氣才把話接上。『那裡有我整理好的研究資料副本。』")
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『裡面有蒼白之露的樣本觀察、受害者症狀比對、失蹤者時間線，還有我懷疑的據點和交會規律……不是完整答案，但夠你少走很多死路。』")
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『拜託你……一定要找到它。把中和劑做完，把靜謐之家查到底。不要讓那些人繼續把別人拖進夢裡……也不要讓伊娜和那些受害者，就這樣白白消失。』")
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n她最後看了你一眼，像是終於把最重要的事交了出去。手指慢慢鬆開，胸口起伏停住，醫師最後的囑託留在了你手裡。")
	_log("[color=#adb5bd]艾琳·卡特嚥下最後一口氣。她留下的研究與執念，現在只能由你帶著走下去了。（可前往艾琳公寓調查天花板暗格）[/color]")
	_update_status()

func _companion_lose_hp(amount: int, reason: String, damage_type: String = "physical", hit_location: String = "body") -> void:
	if companion.is_empty():
		return
	if bool(combat_state.get("active", false)):
		combat_state["someone_injured"] = true
	_ensure_companion_inventory_state()
	var armor := _companion_armor_value(damage_type, hit_location)
	var final_amount := maxi(0, amount - armor)
	var hp := maxi(0, int(companion.get("hp", 0)) - final_amount)
	companion["hp"] = hp
	if armor > 0 and amount > 0:
		var loc_txt := "頭部護甲" if hit_location == "head" else "身體護甲"
		_log("[color=#e76f51]%s 生命值損失 %d[/color]：%s（原傷 %d - %s %d = %d，HP %d/%d）" % [str(companion.get("name","同伴")), final_amount, reason, amount, loc_txt, armor, final_amount, hp, int(companion.get("max_hp",0))])
	else:
		_log("[color=#e76f51]%s 生命值損失 %d[/color]：%s（HP %d/%d）" % [str(companion.get("name","同伴")), final_amount, reason, hp, int(companion.get("max_hp",0))])
	if hp <= 0:
		var cid := str(companion.get("id", ""))
		if cid == "evelyn_carter":
			_log("[color=#ff6b6b]%s 倒下了。[/color]" % str(companion.get("name","艾琳·卡特")))
			_wf_handle_evelyn_death(reason)
		else:
			_log("[color=#f4a261]%s 無法繼續戰鬥，只能暫時撤離。[/color]" % str(companion.get("name","同伴")))
	_update_status()


func _combat_scale() -> float:
	return COMBAT_SCALE_BASE * clampf(_combat_zoom, COMBAT_MIN_ZOOM, COMBAT_MAX_ZOOM)

func _combat_world_to_screen(p: Vector2) -> Vector2:
	return _combat_pan + p * _combat_scale()

func _combat_screen_to_world(p: Vector2) -> Vector2:
	var sc := _combat_scale()
	if sc <= 0.001:
		return Vector2.ZERO
	return (p - _combat_pan) / sc

func _combat_clamp_to_field(p: Vector2, margin: float = 1.0) -> Vector2:
	return Vector2(clampf(p.x, margin, COMBAT_FIELD_YARDS - margin), clampf(p.y, margin, COMBAT_FIELD_YARDS - margin))

func _combat_unit_pos(key: String) -> Vector2:
	var pos: Dictionary = combat_state.get("unit_pos", {})
	var v = pos.get(key, null)
	if v is Vector2:
		return v
	return Vector2(-1, -1)

func _combat_set_unit_pos(key: String, p: Vector2) -> void:
	var pos: Dictionary = combat_state.get("unit_pos", {})
	pos[key] = _combat_clamp_to_field(p)
	combat_state["unit_pos"] = pos

func _combat_unit_cell(key: String) -> Vector2:
	# compatibility name
	return _combat_unit_pos(key)

func _combat_set_unit_cell(key: String, cell) -> void:
	if cell is Vector2:
		_combat_set_unit_pos(key, cell)

func _combat_cell_distance(a, b) -> float:
	var va: Vector2 = a if a is Vector2 else _combat_unit_pos(str(a))
	var vb: Vector2 = b if b is Vector2 else _combat_unit_pos(str(b))
	if va.x < 0 or vb.x < 0:
		return 9999.0
	return va.distance_to(vb)

func _combat_calc_mov(attrs: Dictionary, explicit_mov: int = 0, age: int = 0) -> int:
	var mov := explicit_mov
	if mov <= 0:
		var str_v := int(attrs.get("STR", 50))
		var dex_v := int(attrs.get("DEX", 50))
		var siz_v := int(attrs.get("SIZ", 50))
		if str_v < siz_v and dex_v < siz_v:
			mov = 7
		elif str_v >= siz_v and dex_v >= siz_v:
			mov = 9
		else:
			mov = 8
	if age >= 40:
		mov -= 1 + int((age - 40) / 10)
	return clampi(mov, 1, 20)

func _combat_actor_mov_for_key(key: String) -> int:
	var data: Dictionary = {}
	if key == "player":
		data = investigator
	elif key.begins_with("ally:"):
		data = _get_companion_by_id(key.trim_prefix("ally:"))
	elif key.begins_with("enemy:"):
		var idx := int(key.trim_prefix("enemy:"))
		var enemies: Array = combat_state.get("enemies", [])
		if idx >= 0 and idx < enemies.size() and enemies[idx] is Dictionary:
			data = enemies[idx]
	var attrs: Dictionary = data.get("attrs", {})
	return _combat_calc_mov(attrs, int(data.get("mov", 0)), int(data.get("age", 0)))

func _combat_actor_move_max(key: String) -> int:
	return _combat_actor_mov_for_key(key)

func _combat_actor_move_left(key: String) -> float:
	var mv: Dictionary = combat_state.get("unit_move_left", {})
	return maxf(0.0, float(mv.get(key, 0.0)))

func _combat_set_actor_move_left(key: String, value: float) -> void:
	var mv: Dictionary = combat_state.get("unit_move_left", {})
	mv[key] = maxf(0.0, float(value))
	combat_state["unit_move_left"] = mv

func _combat_reset_move_for_actor(actor: Dictionary) -> void:
	var key := _combat_unit_key_for_actor(actor)
	if key == "":
		return
	_combat_set_actor_move_left(key, float(_combat_actor_move_max(key)))
	var dis: Dictionary = combat_state.get("disengaged_keys", {})
	dis.erase(key)
	combat_state["disengaged_keys"] = dis


func _combat_in_melee_range(key: String) -> bool:
	var p := _combat_unit_pos(key)
	if p.x < 0:
		return false
	if key.begins_with("enemy:"):
		var targets: Array = ["player"]
		for c in _combat_party_for_distance():
			if c is Dictionary:
				targets.append("ally:" + str((c as Dictionary).get("id","")))
		for ak in targets:
			var ak2 := str(ak)
			if not _combat_unit_key_alive(ak2):
				continue
			var ap := _combat_unit_pos(ak2)
			if ap.x >= 0 and p.distance_to(ap) <= 2.2:
				return true
		return false
	# party member: threatened by any enemy
	var enemies: Array = combat_state.get("enemies", [])
	for i in range(enemies.size()):
		var ek := "enemy:%d" % i
		if not _combat_unit_key_alive(ek):
			continue
		var ep := _combat_unit_pos(ek)
		if ep.x >= 0 and p.distance_to(ep) <= 2.2:
			return true
	return false

func _combat_move_leaves_melee(key: String, dest: Vector2) -> bool:
	var origin := _combat_unit_pos(key)
	if origin.x < 0:
		return false
	if key.begins_with("enemy:"):
		var targets: Array = ["player"]
		for c in _combat_party_for_distance():
			if c is Dictionary:
				targets.append("ally:" + str((c as Dictionary).get("id","")))
		for ak in targets:
			var ak2 := str(ak)
			if not _combat_unit_key_alive(ak2):
				continue
			var ap := _combat_unit_pos(ak2)
			if ap.x < 0:
				continue
			if origin.distance_to(ap) <= 2.2 and dest.distance_to(ap) > 2.2:
				return true
		return false
	var enemies: Array = combat_state.get("enemies", [])
	for i in range(enemies.size()):
		var ek := "enemy:%d" % i
		if not _combat_unit_key_alive(ek):
			continue
		var ep := _combat_unit_pos(ek)
		if ep.x < 0:
			continue
		if origin.distance_to(ep) <= 2.2 and dest.distance_to(ep) > 2.2:
			return true
	return false

func _combat_try_disengage_for_move(key: String) -> bool:
	var name_s := str(_combat_unit_info(key).get("name", "??"))
	var dodge_skill := 30
	if key == "player":
		dodge_skill = _skill_value("??")
	elif key.begins_with("ally:"):
		dodge_skill = _companion_skill_value_from_data(_combat_actor_data_for_key(key), "閃避")
	else:
		dodge_skill = int(_combat_actor_data_for_key(key).get("dodge_skill", 30))
	dodge_skill = clampi(dodge_skill, 1, 99)
	var roll := rng.randi_range(1, 100)
	if roll <= dodge_skill:
		_log("[color=#90be6d]%s 脫離近戰（閃避 %d%%，擲骰 %d）成功。[/color]" % [name_s, dodge_skill, roll])
		return true
	_log("[color=#f4a261]%s 試圖脫離近戰（閃避 %d%%，擲骰 %d）失敗，被牽制。[/color]" % [name_s, dodge_skill, roll])
	return false

func _combat_pos_blocked(p: Vector2, ignore_key: String = "") -> bool:
	if p.x < 0.0 or p.y < 0.0 or p.x > COMBAT_FIELD_YARDS or p.y > COMBAT_FIELD_YARDS:
		return true
	var pos: Dictionary = combat_state.get("unit_pos", {})
	for k in pos.keys():
		var ks := str(k)
		if ks == ignore_key:
			continue
		if not _combat_unit_key_alive(ks):
			continue
		var op := _combat_unit_pos(ks)
		if op.x >= 0 and op.distance_to(p) < COMBAT_TOKEN_COLLISION_YARDS * 2.0:
			return true
	return false

func _combat_unit_at_pos(p: Vector2, radius: float) -> String:
	var best := ""
	var best_d := radius + 0.001
	for k0 in _combat_all_unit_keys():
		var k := str(k0)
		if not _combat_unit_key_alive(k):
			continue
		var up := _combat_unit_pos(k)
		if up.x < 0:
			continue
		var d := up.distance_to(p)
		if d <= best_d:
			best_d = d
			best = k
	return best

func _combat_all_unit_keys() -> Array:
	var keys: Array = ["player"]
	for a0 in _combat_party_for_distance():
		if a0 is Dictionary:
			keys.append("ally:" + str((a0 as Dictionary).get("id", "")))
	var enemies: Array = combat_state.get("enemies", [])
	for i in range(enemies.size()):
		keys.append("enemy:%d" % i)
	return keys

func _combat_unit_key_alive(key: String) -> bool:
	if key == "player":
		return int(investigator.get("hp", 0)) > 0
	if key.begins_with("ally:"):
		var c := _get_companion_by_id(key.trim_prefix("ally:"))
		return not c.is_empty() and int(c.get("hp", 0)) > 0
	if key.begins_with("enemy:"):
		var idx := int(key.trim_prefix("enemy:"))
		var enemies: Array = combat_state.get("enemies", [])
		if idx >= 0 and idx < enemies.size() and enemies[idx] is Dictionary:
			return int((enemies[idx] as Dictionary).get("hp", 0)) > 0
	return false

func _combat_unit_info(key: String) -> Dictionary:
	if key == "player":
		return {"name": str(investigator.get("name", "調查員")), "hp": int(investigator.get("hp", 0)), "max_hp": int(investigator.get("max_hp", 1)), "team": "player", "portrait": _portrait_for_character(investigator), "initial": str(investigator.get("name", "調")).substr(0,1)}
	if key.begins_with("ally:"):
		var c := _get_companion_by_id(key.trim_prefix("ally:"))
		if c.is_empty():
			return {}
		return {"name": str(c.get("name", "同行者")), "hp": int(c.get("hp", 0)), "max_hp": int(c.get("max_hp", 1)), "team": "player", "portrait": str(c.get("portrait", "")), "initial": str(c.get("name", "同")).substr(0,1)}
	if key.begins_with("enemy:"):
		var idx := int(key.trim_prefix("enemy:"))
		var enemies: Array = combat_state.get("enemies", [])
		if idx >= 0 and idx < enemies.size() and enemies[idx] is Dictionary:
			var e: Dictionary = enemies[idx]
			return {"name": str(e.get("name", "??")), "hp": int(e.get("hp", 0)), "max_hp": int(e.get("max_hp", 1)), "team": "enemy", "portrait": str(e.get("portrait", "")), "initial": str(e.get("name", "?")).substr(0,1)}
	return {}

func _combat_weapon_range_yards_simple(weapon: Dictionary, actor: Dictionary = {}) -> float:
	var r := str(weapon.get("base_range", "接觸")).strip_edges()
	# touch/melee: adjacent (1 grid = 2 yards)
	if r == "接觸" or r == "":
		return 2.0
	if r.find("STR/5") != -1:
		var sstr := int(actor.get("attrs", {}).get("STR", investigator.get("attrs", {}).get("STR", 50)))
		return maxf(1.0, float(sstr) / 5.0)
	# take first number
	var num := ""
	var found := false
	for ch in r:
		if (ch >= "0" and ch <= "9") or (ch == "." and found):
			num += ch
			found = true
		elif found:
			break
	if num != "":
		return maxf(1.0, float(num))
	return 10.0

func _combat_range_band_info(weapon: Dictionary, actor: Dictionary, dist_yards: float) -> Dictionary:
	var wcat := str(weapon.get("category", "melee"))
	var r := str(weapon.get("base_range", "接觸")).strip_edges()
	var is_thrown := (wcat == "throwing" or wcat == "explosive" or str(weapon.get("skill", "")) == "投擲" or r.find("STR/5") != -1)
	var is_explosive := bool(weapon.get("explosive", false)) or wcat == "explosive"
	var dmg_expr := str(weapon.get("damage", "1D3+DB"))
	if r == "接觸" or r == "":
		var in_reach := dist_yards <= 2.0
		return {"in_range": in_reach, "required_level": 1, "band": "接觸" if in_reach else "過遠", "damage_expr": dmg_expr, "point_blank": false, "base_yards": 2.0, "max_yards": 2.0, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}
	if r.find("/") != -1:
		var rparts := r.replace("碼", "").replace("m", "").split("/")
		var b0 := float(int(rparts[0].strip_edges())) if rparts.size() > 0 else 10.0
		var b1 := float(int(rparts[1].strip_edges())) if rparts.size() > 1 else b0 * 2.0
		var b2 := float(int(rparts[2].strip_edges())) if rparts.size() > 2 else b0 * 4.0
		var dp := dmg_expr.replace("碼","").split("/")
		var d0 := str(dp[0]).strip_edges()
		var d1 := str(dp[1]).strip_edges() if dp.size() > 1 else d0
		var d2 := str(dp[2]).strip_edges() if dp.size() > 2 else d1
		if dist_yards <= b0:
			return {"in_range": true, "required_level": 1, "band": "基本射程（%s）" % r, "damage_expr": d0, "point_blank": false, "base_yards": b0, "max_yards": b2, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}
		if dist_yards <= b1:
			return {"in_range": true, "required_level": 2, "band": "中距離（困難）", "damage_expr": d1, "point_blank": false, "base_yards": b0, "max_yards": b2, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}
		if dist_yards <= b2:
			return {"in_range": true, "required_level": 3, "band": "遠距離（極限）", "damage_expr": d2, "point_blank": false, "base_yards": b0, "max_yards": b2, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}
		return {"in_range": false, "required_level": 0, "band": "超出射程", "damage_expr": d2, "point_blank": false, "base_yards": b0, "max_yards": b2, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}
	var base_yards := _combat_weapon_range_yards_simple(weapon, actor)
	var max_yards := base_yards * 4.0
	var pb := (not is_thrown and not is_explosive and dist_yards <= maxf(1.0, float(int(actor.get("attrs", {}).get("DEX", 50))) / 15.0))
	if dist_yards <= base_yards:
		return {"in_range": true, "required_level": 1, "band": "基本射程（%d 碼）" % int(base_yards), "damage_expr": dmg_expr, "point_blank": pb, "base_yards": base_yards, "max_yards": max_yards, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}
	if dist_yards <= base_yards * 2.0:
		return {"in_range": true, "required_level": 2, "band": "長距離（困難）", "damage_expr": dmg_expr, "point_blank": false, "base_yards": base_yards, "max_yards": max_yards, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}
	if dist_yards <= base_yards * 4.0:
		return {"in_range": true, "required_level": 3, "band": "極限射程（極限）", "damage_expr": dmg_expr, "point_blank": false, "base_yards": base_yards, "max_yards": max_yards, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}
	return {"in_range": false, "required_level": 0, "band": "超出射程", "damage_expr": dmg_expr, "point_blank": false, "base_yards": base_yards, "max_yards": max_yards, "dist_yards": dist_yards, "is_thrown": is_thrown, "is_explosive": is_explosive}


func _combat_build_ui() -> void:
	if combat_overlay != null:
		return
	combat_overlay = PanelContainer.new()
	combat_overlay.name = "CombatOverlay"
	combat_overlay.position = Vector2(10, 8)
	combat_overlay.size = Vector2(926, 704)
	combat_overlay.visible = false
	combat_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	combat_overlay.add_theme_stylebox_override("panel", _panel_style(Color("#0b1219"), Color("#4a6580"), 12, 1, true))
	add_child(combat_overlay)
	var cm := MarginContainer.new()
	cm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cm.add_theme_constant_override("margin_left", 10)
	cm.add_theme_constant_override("margin_right", 10)
	cm.add_theme_constant_override("margin_top", 8)
	cm.add_theme_constant_override("margin_bottom", 8)
	combat_overlay.add_child(cm)
	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	cm.add_child(root_v)
	var banner_panel := PanelContainer.new()
	banner_panel.custom_minimum_size = Vector2(0, 48)
	banner_panel.add_theme_stylebox_override("panel", _panel_style(Color("#131d28"), Color("#3f5c78"), 8, 1, false))
	root_v.add_child(banner_panel)
	var bm := MarginContainer.new()
	bm.add_theme_constant_override("margin_left", 12)
	bm.add_theme_constant_override("margin_right", 12)
	bm.add_theme_constant_override("margin_top", 4)
	bm.add_theme_constant_override("margin_bottom", 4)
	banner_panel.add_child(bm)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 8)
	bm.add_child(bh)
	combat_turn_portrait = TextureRect.new()
	combat_turn_portrait.custom_minimum_size = Vector2(52, 52)
	combat_turn_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	combat_turn_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	combat_turn_portrait.visible = false
	bh.add_child(combat_turn_portrait)
	var bv := VBoxContainer.new()
	bv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(bv)
	combat_banner_label = Label.new()
	combat_banner_label.text = "戰鬥"
	combat_banner_label.add_theme_font_size_override("font_size", 19)
	combat_banner_label.add_theme_color_override("font_color", Color("#f1dfb4"))
	bv.add_child(combat_banner_label)
	combat_sub_label = Label.new()
	combat_sub_label.text = ""
	combat_sub_label.add_theme_font_size_override("font_size", 12)
	combat_sub_label.add_theme_color_override("font_color", Color("#9fb3c8"))
	bv.add_child(combat_sub_label)

	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 8)
	root_v.add_child(mid)
	var field_panel := PanelContainer.new()
	field_panel.add_theme_stylebox_override("panel", _panel_style(Color("#0a1017"), Color("#35506a"), 8, 1, false))
	mid.add_child(field_panel)
	var fm := MarginContainer.new()
	fm.add_theme_constant_override("margin_left", 8)
	fm.add_theme_constant_override("margin_right", 8)
	fm.add_theme_constant_override("margin_top", 8)
	fm.add_theme_constant_override("margin_bottom", 8)
	field_panel.add_child(fm)
	combat_field = Control.new()
	combat_field.custom_minimum_size = Vector2(620, 430)
	combat_field.size = Vector2(620, 430)
	combat_field.mouse_filter = Control.MOUSE_FILTER_STOP
	combat_field.clip_contents = true
	combat_field.draw.connect(_combat_field_draw)
	combat_field.gui_input.connect(_on_combat_field_input)
	combat_field.mouse_exited.connect(func(): _combat_hover_pos = Vector2(-1,-1); if combat_field: combat_field.queue_redraw())
	fm.add_child(combat_field)

	var side := PanelContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_theme_stylebox_override("panel", _panel_style(Color("#111a24"), Color("#35506a"), 8, 1, false))
	mid.add_child(side)
	var sm := MarginContainer.new()
	sm.add_theme_constant_override("margin_left", 10)
	sm.add_theme_constant_override("margin_right", 10)
	sm.add_theme_constant_override("margin_top", 8)
	sm.add_theme_constant_override("margin_bottom", 8)
	side.add_child(sm)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	sm.add_child(sv)
	var lt := Label.new()
	lt.text = "戰鬥紀錄"
	lt.add_theme_font_size_override("font_size", 15)
	lt.add_theme_color_override("font_color", Color("#f4d35e"))
	sv.add_child(lt)
	combat_hint_label = null
	combat_combat_log = RichTextLabel.new()
	combat_combat_log.bbcode_enabled = true
	combat_combat_log.scroll_following = true
	combat_combat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	combat_combat_log.add_theme_font_size_override("normal_font_size", 13)
	combat_combat_log.add_theme_color_override("default_color", UI_TEXT)
	sv.add_child(combat_combat_log)

	# party status under battlefield
	var party_panel := PanelContainer.new()
	party_panel.add_theme_stylebox_override("panel", _panel_style(Color("#111a24"), Color("#35506a"), 8, 1, false))
	root_v.add_child(party_panel)
	var pm := MarginContainer.new()
	pm.add_theme_constant_override("margin_left", 10)
	pm.add_theme_constant_override("margin_right", 10)
	pm.add_theme_constant_override("margin_top", 6)
	pm.add_theme_constant_override("margin_bottom", 6)
	party_panel.add_child(pm)
	combat_party_status_box = HBoxContainer.new()
	combat_party_status_box.add_theme_constant_override("separation", 14)
	combat_party_status_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pm.add_child(combat_party_status_box)

func _combat_ui_show() -> void:
	_combat_build_ui()
	if combat_overlay == null:
		return
	combat_overlay.visible = true
	_combat_hover_pos = Vector2(-1, -1)
	_combat_dragging = false
	_combat_drag_moved = false
	if _combat_zoom <= 0.01:
		_combat_zoom = COMBAT_MAX_ZOOM
	if combat_field != null:
		# center on party midpoint (fallback to field center)
		var focus := _combat_unit_pos("player")
		var sum := Vector2.ZERO
		var cnt := 0
		for k in ["player"]:
			var p := _combat_unit_pos(k)
			if p.x >= 0:
				sum += p; cnt += 1
		for a0 in _combat_party_for_distance():
			var c: Dictionary = a0
			var ak := "ally:" + str(c.get("id",""))
			var ap := _combat_unit_pos(ak)
			if ap.x >= 0:
				sum += ap; cnt += 1
		if cnt > 0:
			focus = sum / float(cnt)
		if focus.x < 0:
			var fw := COMBAT_FIELD_YARDS * _combat_scale()
			var fh := COMBAT_FIELD_YARDS * _combat_scale()
			_combat_pan = Vector2((combat_field.size.x - fw) * 0.5, (combat_field.size.y - fh) * 0.5)
		else:
			var sc := _combat_scale()
			_combat_pan = Vector2(combat_field.size.x * 0.5 - focus.x * sc, combat_field.size.y * 0.5 - focus.y * sc)
		_combat_clamp_pan()
	_combat_ui_refresh()

func _combat_ui_hide() -> void:
	if combat_overlay != null:
		combat_overlay.visible = false
	_combat_hover_pos = Vector2(-1, -1)
	_combat_dragging = false
	_combat_drag_moved = false

func _combat_refresh_party_status() -> void:
	if combat_party_status_box == null:
		return
	for c in combat_party_status_box.get_children():
		c.queue_free()

	var entries: Array = []
	var php := int(investigator.get("hp", 0))
	var pmax := maxi(1, int(investigator.get("max_hp", 1)))
	entries.append({"name":"調查員", "hp":php, "max_hp":pmax, "ally":false})
	for c0 in _combat_party_for_distance():
		var cd: Dictionary = c0
		entries.append({"name":str(cd.get("name","同行者")), "hp":int(cd.get("hp",0)), "max_hp":maxi(1,int(cd.get("max_hp",1))), "ally":true})

	for e0 in entries:
		var e: Dictionary = e0
		var nm := str(e.get("name",""))
		var hp := int(e.get("hp",0))
		var mx := maxi(1, int(e.get("max_hp",1)))
		var ratio := clampf(float(hp) / float(mx), 0.0, 1.0)
		var down := hp <= 0

		var card := VBoxContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_constant_override("separation", 2)
		combat_party_status_box.add_child(card)

		var lbl := Label.new()
		lbl.text = "%s  HP %d/%d%s" % [nm, hp, mx, "（倒地）" if down else ""]
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color("#f4a261") if down else (Color("#dce6ef") if not bool(e.get("ally",false)) else Color("#90be6d")))
		card.add_child(lbl)

		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(0, 12)
		bar.max_value = mx
		bar.value = clamp(hp, 0, mx)
		bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var hp_bg := StyleBoxFlat.new()
		hp_bg.bg_color = Color(0.0, 0.0, 0.0, 0.95)
		hp_bg.set_corner_radius_all(2)
		bar.add_theme_stylebox_override("background", hp_bg)
		var hp_fill := StyleBoxFlat.new()
		hp_fill.bg_color = _hp_bar_color(hp, mx)
		hp_fill.set_corner_radius_all(2)
		bar.add_theme_stylebox_override("fill", hp_fill)
		card.add_child(bar)

func _combat_ui_refresh() -> void:
	if not bool(combat_state.get("active", false)):
		_combat_ui_hide()
		return
	_combat_refresh_party_status()
	if combat_field != null:
		combat_field.queue_redraw()
	if combat_banner_label != null:
		var actor := _combat_current_actor()
		if not actor.is_empty():
			var ainfo := _combat_unit_info(_combat_unit_key_for_actor(actor))
			combat_banner_label.text = "第 %d 回合" % int(combat_state.get("round", 1))
			var nm := str(ainfo.get("name", ""))
			if nm != "":
				combat_sub_label.text = "行動中：%s" % nm
			if combat_turn_portrait != null:
				var ppath := str(ainfo.get("portrait", ""))
				var tex := _combat_get_texture(ppath)
				if tex != null:
					combat_turn_portrait.texture = tex
					combat_turn_portrait.visible = true
				else:
					combat_turn_portrait.texture = null
					combat_turn_portrait.visible = false
		else:
			if combat_turn_portrait != null:
				combat_turn_portrait.visible = false
	if combat_combat_log == null:
		pass

func _combat_clamp_pan() -> void:
	if combat_field == null:
		return
	var s := _combat_scale()
	var fw := COMBAT_FIELD_YARDS * s
	var fh := COMBAT_FIELD_YARDS * s
	var vw := combat_field.size.x
	var vh := combat_field.size.y
	var margin := 80.0
	if fw <= vw:
		_combat_pan.x = (vw - fw) * 0.5
	else:
		_combat_pan.x = clampf(_combat_pan.x, vw - fw - margin, margin)
	if fh <= vh:
		_combat_pan.y = (vh - fh) * 0.5
	else:
		_combat_pan.y = clampf(_combat_pan.y, vh - fh - margin, margin)

func _combat_zoom_at(factor: float, screen_pos: Vector2) -> void:
	var old_zoom := _combat_zoom
	_combat_zoom = clampf(_combat_zoom * factor, COMBAT_MIN_ZOOM, COMBAT_MAX_ZOOM)
	if is_equal_approx(old_zoom, _combat_zoom):
		return
	var old_scale := COMBAT_SCALE_BASE * old_zoom
	var new_scale := COMBAT_SCALE_BASE * _combat_zoom
	if old_scale <= 0.001:
		return
	var world_before := (screen_pos - _combat_pan) / old_scale
	_combat_pan = screen_pos - world_before * new_scale
	_combat_clamp_pan()
	if combat_field != null:
		combat_field.queue_redraw()


func _on_combat_field_input(event: InputEvent) -> void:
	if not bool(combat_state.get("active", false)):
		return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _combat_dragging:
			if not _combat_drag_moved and mm.global_position.distance_to(_combat_drag_press_global) > 4.0:
				_combat_drag_moved = true
			if _combat_drag_moved:
				_combat_pan = _combat_drag_start_pan + (mm.global_position - _combat_drag_press_global)
				_combat_clamp_pan()
				if combat_field: combat_field.queue_redraw()
			return
		var wp := _combat_screen_to_world(mm.position)
		_combat_hover_pos = wp if (wp.x >= 0 and wp.x <= COMBAT_FIELD_YARDS and wp.y >= 0 and wp.y <= COMBAT_FIELD_YARDS) else Vector2(-1,-1)
		if combat_field: combat_field.queue_redraw()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_combat_zoom_at(1.1, mb.position); get_viewport().set_input_as_handled(); return
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_combat_zoom_at(1.0/1.1, mb.position); get_viewport().set_input_as_handled(); return
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			combat_state["target_mode"] = ""
			_log("[color=#adb5bd]已取消目標選擇。[/color]")
			_combat_ui_refresh(); get_viewport().set_input_as_handled(); return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_combat_dragging = true
				_combat_drag_moved = false
				_combat_drag_press_global = mb.global_position
				_combat_drag_start_pan = _combat_pan
				get_viewport().set_input_as_handled(); return
			else:
				var was_drag := _combat_drag_moved
				_combat_dragging = false
				_combat_drag_moved = false
				if was_drag:
					get_viewport().set_input_as_handled(); return
				var wp := _combat_screen_to_world(mb.position)
				if wp.x >= 0 and wp.x <= COMBAT_FIELD_YARDS and wp.y >= 0 and wp.y <= COMBAT_FIELD_YARDS:
					_combat_field_click(wp)
				get_viewport().set_input_as_handled(); return

func _combat_field_click(wp: Vector2) -> void:
	var actor := _combat_current_actor()
	if actor.is_empty():
		return
	var t := str(actor.get("type",""))
	if t != "player" and t != "companion":
		return
	var key := _combat_unit_key_for_actor(actor)
	if key == "":
		return
	var clicked_key := _combat_unit_at_pos(wp, COMBAT_TOKEN_RADIUS_YARDS + 0.4)
	if clicked_key.begins_with("enemy:"):
		var idx := int(clicked_key.trim_prefix("enemy:"))
		# auto-approach in 2D if out of range (same reach rule as attack)
		var actor_data := _combat_actor_data_for_key(key)
		var w := _combat_actor_weapon(key)
		var reach := _combat_weapon_reach(w, actor_data)
		var target_pos := _combat_unit_pos(clicked_key)
		var my_pos := _combat_unit_pos(key)
		var gap := my_pos.distance_to(target_pos)
		if gap > reach + 0.05 and my_pos.x >= 0 and target_pos.x >= 0:
			var move_left := _combat_actor_move_left(key)
			if move_left > 0.01:
				# move as close as needed to be in reach (toward target center), respecting collision
				var need := maxf(0.0, gap - reach)
				var step: float = minf(move_left, need)
				var dir := (target_pos - my_pos).normalized()
				var dest := _combat_clamp_to_field(my_pos + dir * step)
				var moved := false
				if not _combat_pos_blocked(dest, key):
					_combat_set_unit_pos(key, dest)
					_combat_set_actor_move_left(key, move_left - step)
					moved = true
					_log("[color=#8ecae6]%s 自動靠近目標 %.1f 碼。[/color]" % [str(_combat_unit_info(key).get("name","單位")), step])
				else:
					for ang in [0.4,-0.4,0.8,-0.8,1.2,-1.2,1.8,-1.8]:
						var cand := _combat_clamp_to_field(my_pos + dir.rotated(ang) * step)
						if not _combat_pos_blocked(cand, key):
							_combat_set_unit_pos(key, cand)
							_combat_set_actor_move_left(key, move_left - step)
							_log("[color=#8ecae6]%s 自動靠近目標 %.1f 碼。[/color]" % [str(_combat_unit_info(key).get("name","單位")), step])
							moved = true
							break
					if not moved:
						for frac in [0.75,0.5,0.25]:
							var cand2 := _combat_clamp_to_field(my_pos + dir * step * frac)
							if not _combat_pos_blocked(cand2, key):
								_combat_set_unit_pos(key, cand2)
								_combat_set_actor_move_left(key, move_left - step * frac)
								_log("[color=#8ecae6]%s 自動靠近目標 %.1f 碼。[/color]" % [str(_combat_unit_info(key).get("name","單位")), step*frac])
								moved = true
								break
		# re-check range after auto-approach (2D source of truth)
		var my_pos2 := _combat_unit_pos(key)
		var target_pos2 := _combat_unit_pos(clicked_key)
		var gap2 := my_pos2.distance_to(target_pos2) if my_pos2.x >= 0 and target_pos2.x >= 0 else gap
		if gap2 > reach + 0.05:
			_log("[color=#adb5bd]目標仍在射程外（距離 %.1f / 射程 %.1f）。已保留本回合，可繼續移動或結束回合。[/color]" % [gap2, reach])
			_combat_ui_refresh()
			return
		var aim := str(combat_state.get("target_mode", "")) == "aim"
		combat_state["target_mode"] = ""
		if t == "player":
			_combat_player_attack(aim, idx)
		else:
			_companion_combat_attack(aim, idx)
			_after_player_combat_action()
		return
	if clicked_key != "":
		return
	# move toward click
	var origin := _combat_unit_pos(key)
	var move_left := _combat_actor_move_left(key)
	if move_left <= 0.01 or origin.x < 0:
		return
	var to := _combat_clamp_to_field(wp)
	var delta := to - origin
	if delta.length() <= 0.05:
		return
	var step: float = minf(move_left, delta.length())
	var dest := _combat_clamp_to_field(origin + delta.normalized() * step)
	if _combat_pos_blocked(dest, key):
		var found := false
		for ang in [0.3,-0.3,0.6,-0.6,1.0,-1.0,1.5,-1.5]:
			var cand := _combat_clamp_to_field(origin + delta.normalized().rotated(ang) * step)
			if not _combat_pos_blocked(cand, key):
				dest = cand; found = true; break
		if not found:
			return
	if _combat_move_leaves_melee(key, dest):
		if not _combat_try_disengage_for_move(key):
			_combat_ui_refresh()
			return
	var moved := origin.distance_to(dest)
	_combat_set_unit_pos(key, dest)
	_combat_set_actor_move_left(key, move_left - moved)
	_log("[color=#8ecae6]%s 移動 %.1f 碼（剩餘 %.1f 碼）。[/color]" % [str(_combat_unit_info(key).get("name","單位")), moved, _combat_actor_move_left(key)])
	_combat_ui_refresh()

func _combat_field_draw() -> void:
	if combat_field == null:
		return
	var s := _combat_scale()
	var fw := COMBAT_FIELD_YARDS * s
	var fh := COMBAT_FIELD_YARDS * s
	var ox := _combat_pan.x
	var oy := _combat_pan.y
	var font := get_theme_default_font()
	combat_field.draw_rect(Rect2(0, 0, combat_field.size.x, combat_field.size.y), Color("#0b1118"))
	combat_field.draw_rect(Rect2(ox, oy, fw, fh), Color("#121c27"))
	combat_field.draw_rect(Rect2(ox, oy, fw * 0.35, fh), Color(0.25, 0.48, 0.72, 0.06))
	combat_field.draw_rect(Rect2(ox + fw * 0.65, oy, fw * 0.35, fh), Color(0.72, 0.28, 0.22, 0.06))
	for i in range(0, int(COMBAT_FIELD_YARDS) + 1):
		var x := ox + float(i) * s
		var y := oy + float(i) * s
		var col := Color(0.62,0.75,0.88,0.16) if i % 5 == 0 else Color(0.62,0.75,0.88,0.06)
		var w := 1.2 if i % 5 == 0 else 1.0
		combat_field.draw_line(Vector2(x, oy), Vector2(x, oy + fh), col, w)
		combat_field.draw_line(Vector2(ox, y), Vector2(ox + fw, y), col, w)
	combat_field.draw_rect(Rect2(ox, oy, fw, fh), Color(0.62,0.75,0.88,0.35), false, 1.5)
	combat_field.draw_string(font, Vector2(ox + 6, oy + 14), "我方區域", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.62,0.78,0.95,0.45))
	combat_field.draw_string(font, Vector2(ox + fw - 54, oy + 14), "敵方區域", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.95,0.62,0.55,0.45))
	var actor := _combat_current_actor()
	var actor_key := _combat_unit_key_for_actor(actor) if not actor.is_empty() else ""
	var actor_type := str(actor.get("type",""))
	var is_party_turn := (actor_type == "player" or actor_type == "companion") and actor_key != ""
	if is_party_turn:
		var origin := _combat_unit_pos(actor_key)
		if origin.x >= 0:
			var move_left := _combat_actor_move_left(actor_key)
			var max_move := float(_combat_actor_move_max(actor_key))
			if max_move > 0.01:
				var c := _combat_world_to_screen(origin)
				combat_field.draw_circle(c, max_move * s, Color(0.30,0.74,0.64,0.06))
				combat_field.draw_arc(c, max_move * s, 0, TAU, 72, Color(0.42,0.88,0.76,0.30), 1.5, true)
			if move_left > 0.01:
				var c2 := _combat_world_to_screen(origin)
				combat_field.draw_circle(c2, move_left * s, Color(0.30,0.74,0.64,0.10))
				combat_field.draw_arc(c2, move_left * s, 0, TAU, 72, Color(0.42,0.88,0.76,0.75), 2.0, true)
			var w := _combat_actor_weapon(actor_key)
			var rinfo := _combat_range_band_info(w, _combat_actor_data_for_key(actor_key), 0.0)
			var br := float(rinfo.get("base_yards", 2.0))
			var mr := float(rinfo.get("max_yards", br))
			var c0 := _combat_world_to_screen(origin)
			if mr > br:
				combat_field.draw_arc(c0, mr * s, 0, TAU, 80, Color(1.0,0.70,0.30,0.18), 1.0, true)
			combat_field.draw_arc(c0, br * s, 0, TAU, 80, Color(0.9,0.85,0.45,0.28), 1.5, true)
	if _combat_hover_pos.x >= 0:
		var hp := _combat_world_to_screen(_combat_hover_pos)
		combat_field.draw_circle(hp, 3.0, Color(1,1,1,0.6))
	for k0 in _combat_all_unit_keys():
		var k := str(k0)
		var info := _combat_unit_info(k)
		if info.is_empty():
			continue
		var pos := _combat_unit_pos(k)
		if pos.x < 0:
			continue
		var center := _combat_world_to_screen(pos)
		var hpv := int(info.get("hp",0))
		var mx := maxi(1, int(info.get("max_hp",1)))
		var is_enemy := str(info.get("team","")) == "enemy"
		if hpv <= 0:
			combat_field.draw_line(center-Vector2(8,8), center+Vector2(8,8), Color(0.7,0.35,0.3,0.35), 2.0)
			combat_field.draw_line(center+Vector2(8,-8), center-Vector2(8,8), Color(0.7,0.35,0.3,0.35), 2.0)
			continue
		var base_col := Color(0.0, 0.0, 0.0)
		var border_col := Color(0.48,0.74,0.95) if not is_enemy else Color(0.92,0.48,0.40)
		var radius := COMBAT_TOKEN_RADIUS_YARDS * s
		combat_field.draw_circle(center, radius, base_col)
		var tex := _combat_get_texture(str(info.get("portrait","")))
		if tex != null:
			# inscribe portrait inside circle so square corners don't cover the circle
			var half := radius * 0.72
			var tr := Rect2(center-Vector2(half, half), Vector2(half*2, half*2))
			combat_field.draw_texture_rect(tex, tr, false, Color(1, 1, 1, 1))
		else:
			combat_field.draw_string(font, Vector2(center.x-radius, center.y+8), str(info.get("initial","?")), HORIZONTAL_ALIGNMENT_CENTER, radius*2, 28, Color("#f2e6cc"))
		# draw border on top so it stays visible
		combat_field.draw_arc(center, radius, 0, TAU, 32, border_col, 2.0, true)
		if k == actor_key:
			combat_field.draw_arc(center, radius+4.0, 0, TAU, 36, Color("#f4d35e"), 2.5, true)
		var bw := maxf(28.0, radius*2.0)
		var bx := center.x-bw*0.5
		var by := center.y+radius+2.0
		combat_field.draw_rect(Rect2(bx,by,bw,8), Color(0.0, 0.0, 0.0, 0.95))
		var ratio := clampf(float(hpv)/float(mx),0.0,1.0)
		if ratio > 0:
			combat_field.draw_rect(Rect2(bx+1,by+1,(bw-2)*ratio,6), _hp_bar_color(hpv, mx))
		var nm := str(info.get("name",""))
		var name_lines: Array = []
		if nm.length() <= 4:
			name_lines.append(nm)
		else:
			name_lines.append(nm.substr(0, 4))
			var rest := nm.substr(4, nm.length() - 4)
			if rest.length() > 4:
				rest = rest.substr(0, 4)
			name_lines.append(rest)
		for li in range(name_lines.size()):
			combat_field.draw_string(font, Vector2(center.x-40, center.y+radius+20 + li * 18), str(name_lines[li]), HORIZONTAL_ALIGNMENT_CENTER, 80, 20, Color("#f2e6cc") if not is_enemy else Color("#f0c2b8"))


func _combat_setup_unit_positions() -> void:
	var pos: Dictionary = {}
	var mv: Dictionary = {}
	pos["player"] = Vector2(20.0, 25.0)
	mv["player"] = float(_combat_actor_mov_for_key("player"))
	var allies: Array = _combat_party_for_distance()
	var ally_slots := [Vector2(18.0,20.0), Vector2(16.0,25.0), Vector2(18.0,30.0)]
	for i in range(mini(allies.size(), ally_slots.size())):
		var c: Dictionary = allies[i]
		var k := "ally:" + str(c.get("id",""))
		pos[k] = ally_slots[i]
		mv[k] = float(_combat_actor_mov_for_key(k))
	var enemies: Array = combat_state.get("enemies", [])
	# 預設近戰遭遇：放在 6~10 碼距離，讓雙方可立即交戰；遠程敵人也可先行動
	var enemy_slots := [Vector2(28.0,25.0), Vector2(30.0,20.0), Vector2(30.0,30.0), Vector2(32.0,25.0)]
	for i in range(enemies.size()):
		var ek := "enemy:%d" % i
		pos[ek] = enemy_slots[i] if i < enemy_slots.size() else Vector2(32.0, 10.0 + float(i%8)*4.0)
		mv[ek] = float(_combat_actor_mov_for_key(ek))
	combat_state["unit_pos"] = pos
	combat_state["unit_move_left"] = mv

func _combat_unit_key_for_actor(actor: Dictionary) -> String:
	var t := str(actor.get("type",""))
	if t == "player":
		return "player"
	if t == "companion":
		return "ally:" + str(actor.get("id",""))
	if t == "enemy":
		return "enemy:%d" % int(actor.get("enemy_index", combat_state.get("enemy_index", 0)))
	# fallback for old shapes
	if actor.has("enemy_index"):
		return "enemy:%d" % int(actor.get("enemy_index", 0))
	return ""

func _combat_actor_data_for_key(key: String) -> Dictionary:
	if key == "player":
		return investigator
	if key.begins_with("ally:"):
		return _get_companion_by_id(key.trim_prefix("ally:"))
	if key.begins_with("enemy:"):
		var idx := int(key.trim_prefix("enemy:"))
		var enemies: Array = combat_state.get("enemies", [])
		if idx >= 0 and idx < enemies.size() and enemies[idx] is Dictionary:
			return enemies[idx]
	return {}

func _combat_actor_weapon(key: String) -> Dictionary:
	if key == "player":
		_ensure_weapon_state()
		return _equipped_weapon()
	if key.begins_with("ally:"):
		var c := _get_companion_by_id(key.trim_prefix("ally:"))
		if c.is_empty():
			return _get_weapon("unarmed")
		var wid := str(c.get("equipped_weapon","unarmed"))
		var w := _get_weapon(wid)
		return w if not w.is_empty() else _get_weapon("unarmed")
	return _get_weapon("unarmed")

func _hp_bar_color(hp: int, max_hp: int) -> Color:
	var mx := maxi(1, max_hp)
	var ratio := float(clampi(hp, 0, mx)) / float(mx)
	if ratio <= 0.25:
		return Color(0.92, 0.28, 0.24, 1.0)
	if ratio <= 0.5:
		return Color(0.95, 0.80, 0.22, 1.0)
	return Color(0.30, 0.82, 0.38, 1.0)

func _combat_get_texture(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	if _combat_tex_cache.has(path):
		var cached = _combat_tex_cache[path]
		if cached != null and cached is Texture2D:
			return cached as Texture2D
	var res = load(path)
	if res is Texture2D:
		_combat_tex_cache[path] = res
		return res as Texture2D
	return null

func _combat_clamp_pan_and_show() -> void:
	_combat_ui_show()

func _combat_actor_dex(actor: Dictionary) -> int:
	return int(actor.get("dex", actor.get("DEX", 50)))

func _combat_actor_skill(actor: Dictionary) -> int:
	return int(actor.get("combat_skill", 0))

func _combat_build_turn_order() -> Array:
	var order: Array = []
	# player
	var p_attrs: Dictionary = investigator.get("attrs", {})
	var p_dex := int(p_attrs.get("DEX", 50))
	var p_skill := _skill_value(str(_equipped_weapon().get("skill", "格鬥(鬥毆)")))
	order.append({"type":"player", "name": str(investigator.get("name","調查員")), "dex": p_dex, "skill": p_skill})
	# companions
	var comp_list: Array = []
	if not companions.is_empty():
		comp_list = companions
	elif not companion.is_empty():
		comp_list = [companion]
	for c0 in comp_list:
		if not (c0 is Dictionary):
			continue
		var c: Dictionary = c0
		if int(c.get("hp", 0)) <= 0:
			continue
		var cattrs: Dictionary = c.get("attrs", {})
		var cdex := int(cattrs.get("DEX", 50))
		var cw: Dictionary = _get_weapon(str(c.get("equipped_weapon", c.get("equipment", {}).get("weapon", "unarmed"))))
		if cw.is_empty(): cw = _get_weapon("unarmed")
		var cskill := _companion_skill_value_from_data(c, str(cw.get("skill", "格鬥(鬥毆)")))
		order.append({"type":"companion", "id": str(c.get("id","")), "name": str(c.get("name","同行者")), "dex": cdex, "skill": cskill})
	# enemies
	var enemies: Array = combat_state.get("enemies", [])
	for i in range(enemies.size()):
		var e: Dictionary = enemies[i]
		if int(e.get("hp", 0)) <= 0:
			continue
		var edex := int(e.get("dex", 50))
		# use best attack skill as tiebreaker
		var eskill := 0
		for a0 in e.get("attacks", []):
			if a0 is Dictionary:
				eskill = maxi(eskill, int((a0 as Dictionary).get("skill", 0)))
		order.append({"type":"enemy", "enemy_index": i, "name": str(e.get("name","敵人")), "dex": edex, "skill": eskill})

	# sort: DEX desc, skill desc, player > companion > enemy on ties
	order.sort_custom(func(a, b):
		var da := int((a as Dictionary).get("dex", 0))
		var db := int((b as Dictionary).get("dex", 0))
		if da != db:
			return da > db
		var sa := int((a as Dictionary).get("skill", 0))
		var sb := int((b as Dictionary).get("skill", 0))
		if sa != sb:
			return sa > sb
		var ta := str((a as Dictionary).get("type", ""))
		var tb := str((b as Dictionary).get("type", ""))
		var wa := 0 if ta == "player" else (1 if ta == "companion" else 2)
		var wb := 0 if tb == "player" else (1 if tb == "companion" else 2)
		return wa < wb
	)
	return order

func _combat_refresh_turn_order() -> void:
	combat_state["turn_order"] = _combat_build_turn_order()
	if not combat_state.has("turn_pos"):
		combat_state["turn_pos"] = 0

func _combat_log_turn_order() -> void:
	# UI 已不顯示先攻順序（依需求移除）
	pass

func _combat_current_actor() -> Dictionary:
	var order: Array = combat_state.get("turn_order", [])
	var pos := int(combat_state.get("turn_pos", 0))
	if pos < 0 or pos >= order.size():
		return {}
	return order[pos]

func _combat_advance_turn() -> void:
	if not bool(combat_state.get("active", false)):
		return
	if bool(combat_state.get("awaiting_reaction", false)):
		return
	var order: Array = combat_state.get("turn_order", [])
	if order.is_empty():
		_combat_refresh_turn_order()
		order = combat_state.get("turn_order", [])
		if order.is_empty():
			return
	var safety := 0
	while safety < 100:
		safety += 1
		var pos := int(combat_state.get("turn_pos", 0)) + 1
		if pos >= order.size():
			pos = 0
			combat_state["turn_pos"] = pos
			combat_state["round"] = int(combat_state.get("round", 1)) + 1
			combat_state["reactions_used_this_round"] = 0
			# reset 2D movement for all units
			for k0 in _combat_all_unit_keys():
				_combat_set_actor_move_left(str(k0), float(_combat_actor_move_max(str(k0))))
			# round start upkeep
			if bool(investigator.get("dying", false)) and not bool(investigator.get("temp_hp_stabilized", false)):
				var con_val := int(investigator.get("attrs", {}).get("CON", 50))
				var roll := _roll_d100()
				var ok := roll <= clampi(con_val, 1, 99)
				_log("[color=#ff4d4f]瀕死 CON 檢定[/color]：擲出 %d / 目標 %d → %s" % [roll, clampi(con_val,1,99), "成功" if ok else "失敗"])
				if not ok:
					_end_game(false, "[b]結局：瀕死死亡[/b]
你在瀕死狀態下的 CON 檢定失敗，生命流逝。
[b]結局：死亡[/b]", "dead")
					combat_state["active"] = false
					return
				else:
					_log("你勉強撐過了這一回合的生死關頭。")
			_advance_game_time(1, "戰鬥回合")
			_combat_refresh_turn_order()
			order = combat_state.get("turn_order", [])
			if order.is_empty():
				_combat_win()
				return
		else:
			combat_state["turn_pos"] = pos
		var actor: Dictionary = _combat_current_actor()
		if actor.is_empty():
			continue
		var t := str(actor.get("type", ""))
		if t == "player":
			# reset movement at turn start (2D source of truth)
			_combat_set_actor_move_left("player", float(_combat_actor_move_max("player")))
			if int(investigator.get("hp", 0)) <= 0 or bool(investigator.get("unconscious", false)):
				# let player turn still be shown (shows unconscious handling)
				_combat_round()
				return
			_combat_round()
			return
		elif t == "companion":
			var cid := str(actor.get("id", ""))
			if cid != "" and not _has_companion_id(cid):
				continue
			if cid != "":
				# temporarily set primary companion context for existing companion action helpers
				var idx = 0
				for i in range(companions.size()):
					if str((companions[i] as Dictionary).get("id","")) == cid:
						idx = i
						break
				companion_selected_index = idx
				_sync_primary_companion()
			if not _companion_can_act():
				continue
			if _combat_living_enemies().is_empty():
				_combat_win()
				return
			# reset movement at turn start (2D source of truth)
			if cid != "":
				_combat_set_actor_move_left("ally:" + cid, float(_combat_actor_move_max("ally:" + cid)))
			_combat_companion_round()
			return
		elif t == "enemy":
			var eidx := int(actor.get("enemy_index", -1))
			var enemies: Array = combat_state.get("enemies", [])
			if eidx < 0 or eidx >= enemies.size():
				continue
			var e: Dictionary = enemies[eidx]
			if int(e.get("hp", 0)) <= 0:
				continue
			combat_state["enemy_index"] = eidx
			_combat_sync_enemy_to_top_level()
			_combat_enemy_turn()
			if not bool(combat_state.get("active", false)):
				return
			if bool(combat_state.get("awaiting_reaction", false)):
				return
			continue
	# fallback
	_combat_round()

func _combat_build_enemy(monster_id: String) -> Dictionary:
	var m := _get_monster(monster_id).duplicate(true)
	if m.is_empty():
		return {}
	var stats: Dictionary = m.get("stats", {})
	return {
		"monster_id": monster_id,
		"name": str(m.get("name", "敵人")),
		"desc": str(m.get("desc", "")),
		"portrait": str(m.get("portrait", "")),
		"hp": int(stats.get("HP", 10)),
		"max_hp": int(stats.get("HP", 10)),
		"dex": int(stats.get("DEX", 50)),
		"armor": int(m.get("armor", 0)),
		"attacks": m.get("attacks", []),
		"san_loss": str(m.get("san_loss", "0/1")),
		"dist": 2,
		"enemy_stunned": 0,
		"enemy_revealed": false
	}

func _combat_sync_enemy_to_top_level() -> void:
	if not bool(combat_state.get("active", false)):
		return
	var enemies: Array = combat_state.get("enemies", [])
	var idx := int(combat_state.get("enemy_index", 0))
	if enemies.is_empty():
		return
	if idx < 0 or idx >= enemies.size():
		idx = 0
		combat_state["enemy_index"] = 0
	var e: Dictionary = enemies[idx]
	combat_state["monster_id"] = str(e.get("monster_id", ""))
	combat_state["name"] = str(e.get("name", "敵人"))
	combat_state["desc"] = str(e.get("desc", ""))
	combat_state["portrait"] = str(e.get("portrait", ""))
	combat_state["hp"] = int(e.get("hp", 0))
	combat_state["max_hp"] = int(e.get("max_hp", 1))
	combat_state["dex"] = int(e.get("dex", 50))
	combat_state["armor"] = int(e.get("armor", 0))
	combat_state["attacks"] = e.get("attacks", [])
	combat_state["san_loss"] = str(e.get("san_loss", "0/1"))
	# legacy mirror: dist kept for compatibility, but 2D positions are source of truth
	if _combat_has_positions():
		combat_state["enemy_dist"] = int(round(_combat_distance_yards("player", "enemy:%d" % idx)))
	else:
		combat_state["enemy_dist"] = int(e.get("dist", 2))
	combat_state["enemy_stunned"] = int(e.get("enemy_stunned", 0))
	combat_state["enemy_revealed"] = bool(e.get("enemy_revealed", false))

func _combat_sync_top_level_to_enemy() -> void:
	if not bool(combat_state.get("active", false)):
		return
	var enemies: Array = combat_state.get("enemies", [])
	var idx := int(combat_state.get("enemy_index", 0))
	if idx < 0 or idx >= enemies.size():
		return
	var e: Dictionary = enemies[idx]
	e["hp"] = int(combat_state.get("hp", e.get("hp", 0)))
	e["max_hp"] = int(combat_state.get("max_hp", e.get("max_hp", 1)))
	# legacy mirror: keep dist in sync with 2D source of truth when available
	if _combat_has_positions():
		e["dist"] = int(round(_combat_distance_yards("player", "enemy:%d" % idx)))
	else:
		e["dist"] = int(combat_state.get("enemy_dist", e.get("dist", 2)))
	e["enemy_stunned"] = int(combat_state.get("enemy_stunned", e.get("enemy_stunned", 0)))
	e["enemy_revealed"] = bool(combat_state.get("enemy_revealed", e.get("enemy_revealed", false)))
	enemies[idx] = e
	combat_state["enemies"] = enemies

func _combat_party_for_distance() -> Array:
	var out: Array = []
	if not companions.is_empty():
		out = companions
	elif not companion.is_empty():
		out = [companion]
	return out

func _combat_ally_key(c: Dictionary) -> String:
	var cid := str(c.get("id", "")).strip_edges()
	if cid != "":
		return cid
	return "name:" + str(c.get("name", "同伴"))

func _combat_has_positions() -> bool:
	var pos: Dictionary = combat_state.get("unit_pos", {})
	return not pos.is_empty() and pos.has("player")

func _combat_current_enemy_key() -> String:
	return "enemy:%d" % int(combat_state.get("enemy_index", 0))

func _combat_distance_yards(actor_key: String, target_key: String) -> float:
	var ap := _combat_unit_pos(actor_key)
	var ep := _combat_unit_pos(target_key)
	if ap.x >= 0 and ep.x >= 0:
		return ap.distance_to(ep)
	# legacy fallback (abstract dist tracks)
	if actor_key == "player":
		var tidx := -1
		if target_key.begins_with("enemy:"):
			tidx = int(target_key.trim_prefix("enemy:"))
		var ed := _combat_enemy_distance_at(tidx) if tidx >= 0 else int(combat_state.get("enemy_dist", 2))
		return float(maxi(0, int(combat_state.get("player_dist", 2)) + ed))
	return float(maxi(0, int(combat_state.get("player_dist", 2)) + int(combat_state.get("enemy_dist", 2))))

func _combat_ally_distance(c: Dictionary) -> int:
	# 2D source of truth: distance from ally to current enemy
	if _combat_has_positions():
		var cid := str(c.get("id", "")).strip_edges()
		var akey := "ally:" + cid
		var ek := _combat_current_enemy_key()
		if _combat_unit_pos(akey).x >= 0 and _combat_unit_pos(ek).x >= 0:
			return int(round(_combat_distance_yards(akey, ek)))
	var dists: Dictionary = combat_state.get("ally_distances", {})
	return clampi(int(dists.get(_combat_ally_key(c), 2)), 0, 30)

func _combat_set_ally_distance(c: Dictionary, d: int) -> void:
	# Legacy mirror only; 2D positions are the source of truth.
	var dists: Dictionary = combat_state.get("ally_distances", {})
	dists[_combat_ally_key(c)] = clampi(d, 0, 30)
	combat_state["ally_distances"] = dists

func _combat_player_distance() -> int:
	if _combat_has_positions():
		return int(round(_combat_distance_yards("player", _combat_current_enemy_key())))
	return clampi(int(combat_state.get("player_dist", 2)), 0, 30)

func _combat_enemy_distance() -> int:
	if _combat_has_positions():
		return int(round(_combat_distance_yards("player", _combat_current_enemy_key())))
	return clampi(int(combat_state.get("enemy_dist", 2)), 0, 30)

func _combat_enemy_distance_at(idx: int) -> int:
	if _combat_has_positions():
		return int(round(_combat_distance_yards("player", "enemy:%d" % idx)))
	var enemies: Array = combat_state.get("enemies", [])
	if idx < 0 or idx >= enemies.size():
		return 2
	return clampi(int((enemies[idx] as Dictionary).get("dist", 2)), 0, 30)

func _combat_gap(a: int, b: int) -> int:
	# 2D source of truth: real distance between player and current enemy.
	if _combat_has_positions():
		return int(round(_combat_distance_yards("player", _combat_current_enemy_key())))
	return maxi(0, a + b)

func _combat_gap_between(actor_key: String, enemy_key: String) -> float:
	return _combat_distance_yards(actor_key, enemy_key)

func _combat_weapon_reach(weapon: Dictionary, actor: Dictionary = {}) -> float:
	var wr := _combat_weapon_range_yards_simple(weapon, actor)
	return maxf(1.0, wr)

func _combat_is_thrown_weapon(weapon: Dictionary) -> bool:
	var wcat := str(weapon.get("category", "melee"))
	var skill := str(weapon.get("skill", ""))
	var r := str(weapon.get("base_range", ""))
	return wcat == "throwing" or wcat == "explosive" or skill == "投擲" or r.find("STR/5") != -1

func _combat_is_explosive_weapon(weapon: Dictionary) -> bool:
	var wcat := str(weapon.get("category", "melee"))
	return bool(weapon.get("explosive", false)) or wcat == "explosive"

func _combat_weapon_impales(weapon: Dictionary) -> bool:
	if weapon.has("impaling"):
		return bool(weapon.get("impaling", false))
	return bool(weapon.get("penetration", false))

func _combat_thrown_is_recoverable(weapon: Dictionary) -> bool:
	var wid := str(weapon.get("id", ""))
	return wid in ["throwing_knife", "throwing_spear", "thrown_rock", "javelin"]

func _combat_thrown_is_one_use(weapon: Dictionary) -> bool:
	# All thrown weapons/items are one-time consumables per use.
	return _combat_is_thrown_weapon(weapon)

func _combat_consume_thrown_weapon(weapon: Dictionary, actor: Dictionary = {}) -> void:
	var wid := str(weapon.get("id", ""))
	if wid == "unarmed" or wid == "":
		return
	if not _combat_is_thrown_weapon(weapon):
		return
	var owner: Dictionary = actor if not actor.is_empty() else investigator
	var removed := false
	# inventory dict stack
	if owner.get("inventory", null) is Dictionary:
		var inv: Dictionary = owner.get("inventory", {})
		if inv.has(wid):
			inv[wid] = maxi(0, int(inv.get(wid, 0)) - 1)
			if int(inv[wid]) <= 0:
				inv.erase(wid)
			owner["inventory"] = inv
			removed = true
	# items array
	if owner.get("items", null) is Array:
		var items: Array = owner.get("items", [])
		if items.has(wid):
			items.erase(wid)
			owner["items"] = items
			removed = true
	# weapons list (throwing weapons like knife/spear/molotov can be stored as weapons)
	if owner.get("weapons", null) is Array:
		var ws: Array = owner.get("weapons", [])
		if ws.has(wid):
			ws.erase(wid)
			owner["weapons"] = ws
			removed = true
	# unequip if currently equipped
	if str(owner.get("equipped_weapon", "unarmed")) == wid:
		owner["equipped_weapon"] = "unarmed"
		if owner.get("equipment", null) is Dictionary:
			var eq: Dictionary = owner.get("equipment", {})
			eq["weapon"] = "unarmed"
			owner["equipment"] = eq
		removed = true
	# also remove from legacy/simple arrays if present
	if owner.has(wid) and owner.get(wid) is int:
		owner[wid] = maxi(0, int(owner[wid]) - 1)
		removed = true
	# keep companion selection/index consistent when mutating companion dict
	if not actor.is_empty() and owner != investigator:
		_ensure_companion_inventory_state()
	if removed:
		_log("[color=#adb5bd]%s 已消耗（一次性投擲）。[/color]" % str(weapon.get("name","投擲物")))
	else:
		# even if not found in inventory structures, still unequip to prevent infinite reuse
		if str(owner.get("equipped_weapon", "unarmed")) == wid:
			owner["equipped_weapon"] = "unarmed"
		_log("[color=#adb5bd]%s 已作一次性投擲處理。[/color]" % str(weapon.get("name","投擲物")))

func _combat_apply_explosive_damage(center_key: String, weapon: Dictionary, base_damage: int) -> void:
	var radius := int(weapon.get("radius_yards", 0))
	if radius <= 0:
		# just damage center target
		if center_key.begins_with("enemy:"):
			var idx := int(center_key.trim_prefix("enemy:"))
			var enemies: Array = combat_state.get("enemies", [])
			if idx >= 0 and idx < enemies.size():
				(enemies[idx] as Dictionary)["hp"] = int((enemies[idx] as Dictionary).get("hp",0)) - base_damage
				_log("[color=#f4a261]爆炸造成 %d 傷害。[/color]" % base_damage)
		return
	var center_pos := _combat_unit_pos(center_key)
	var hits: Array = []
	for k0 in _combat_all_unit_keys():
		var k := str(k0)
		if not _combat_unit_key_alive(k):
			continue
		var p := _combat_unit_pos(k)
		if p.x < 0 or center_pos.x < 0:
			continue
		var d := p.distance_to(center_pos)
		var mult := 0.0
		if d <= float(radius):
			mult = 1.0
		elif d <= float(radius) * 2.0:
			mult = 0.5
		elif d <= float(radius) * 3.0:
			mult = 0.25
		if mult > 0.0:
			hits.append({"key": k, "mult": mult, "dist": d})
	for h0 in hits:
		var h: Dictionary = h0
		var k := str(h.get("key", ""))
		var mult := float(h.get("mult", 0.0))
		var dmg := maxi(1, int(round(float(base_damage) * mult)))
		if k == "player":
			var armor := 0
			dmg = maxi(1, dmg - armor)
			investigator["hp"] = int(investigator.get("hp", 0)) - dmg
			_log("[color=#f4a261]爆炸波及你（%.0f%%），造成 %d 傷害（HP %d/%d）。[/color]" % [mult*100.0, dmg, int(investigator.get("hp",0)), int(investigator.get("max_hp",1))])
			if int(investigator.get("hp", 0)) <= 0:
				investigator["unconscious"] = true
		elif k.begins_with("ally:"):
			var cd := _get_companion_by_id(k.trim_prefix("ally:"))
			if not cd.is_empty():
				var armor2 := int(cd.get("armor", 0))
				dmg = maxi(1, dmg - armor2)
				cd["hp"] = maxi(0, int(cd.get("hp",0)) - dmg)
				_log("[color=#f4a261]爆炸波及%s（%.0f%%），造成 %d 傷害（HP %d/%d）。[/color]" % [str(cd.get("name","同伴")), mult*100.0, dmg, int(cd.get("hp",0)), int(cd.get("max_hp",1))])
		elif k.begins_with("enemy:"):
			var idx := int(k.trim_prefix("enemy:"))
			var enemies: Array = combat_state.get("enemies", [])
			if idx >= 0 and idx < enemies.size() and enemies[idx] is Dictionary:
				var e: Dictionary = enemies[idx]
				var armor3 := int(e.get("armor", 0))
				dmg = maxi(1, dmg - armor3)
				e["hp"] = int(e.get("hp",0)) - dmg
				_log("[color=#90be6d]爆炸波及%s（%.0f%%），造成 %d 傷害。[/color]" % [str(e.get("name","敵人")), mult*100.0, dmg])
	# molotov burn
	if bool(weapon.get("burn", false)) and center_key.begins_with("enemy:"):
		var eidx := int(center_key.trim_prefix("enemy:"))
		var luck := int(investigator.get("attrs", {}).get("LUCK", 50))
		var luck_roll := rng.randi_range(1, 100)
		# target luck check: if fails, catches fire (simplified: use fixed 50 if enemy no luck)
		var target_luck := 50
		var enemies2: Array = combat_state.get("enemies", [])
		if eidx >= 0 and eidx < enemies2.size() and enemies2[eidx] is Dictionary:
			var te: Dictionary = enemies2[eidx]
			target_luck = int(te.get("attrs", {}).get("LUCK", 50))
		var t_roll := rng.randi_range(1,100)
		if t_roll > target_luck:
			var burning: Dictionary = combat_state.get("burning", {})
			burning[center_key] = {"dmg": 1, "rounds": 0}
			combat_state["burning"] = burning
			_log("[color=#f4a261]%s 未通過幸運檢定（%d/%d），被燃燒瓶點燃！[/color]" % [str(_combat_unit_info(center_key).get("name","目標")), t_roll, target_luck])
		else:
			_log("[color=#adb5bd]%s 通過幸運檢定（%d/%d），未被點燃。[/color]" % [str(_combat_unit_info(center_key).get("name","目標")), t_roll, target_luck])

func _combat_distance_text(actor_dist: int, enemy_dist: int, reach: int) -> String:
	# 2D: actor_dist is treated as the actual gap (yards) from acting unit to target.
	if _combat_has_positions():
		var gap := maxi(0, actor_dist)
		if gap <= reach:
			return "距離 %d 碼／射程 %d 碼，可攻擊" % [gap, reach]
		return "距離 %d 碼／射程 %d 碼，超出射程" % [gap, reach]
	var gap := _combat_gap(actor_dist, enemy_dist)
	if gap <= reach:
		return "距離 %d（%d＋%d）／射程 %d，可攻擊" % [gap, actor_dist, enemy_dist, reach]
	return "距離 %d（%d＋%d）／射程 %d，超出射程" % [gap, actor_dist, enemy_dist, reach]

func _combat_distance_line() -> String:
	var enemies: Array = combat_state.get("enemies", [])
	if _combat_has_positions():
		var mine: Array[String] = []
		mine.append("你")
		for c0 in _combat_party_for_distance():
			if not (c0 is Dictionary):
				continue
			var c: Dictionary = c0
			if int(c.get("hp", 0)) <= 0:
				continue
			var d := _combat_ally_distance(c)
			mine.append("%s(距當前敵%d碼)" % [str(c.get("name", "同伴")), d])
		var foes: Array[String] = []
		for i in range(enemies.size()):
			var e: Dictionary = enemies[i]
			var dead := int(e.get("hp", 0)) <= 0
			var d := _combat_enemy_distance_at(i)
			var mark := "（倒下）" if dead else ""
			var cur := "←目標" if i == int(combat_state.get("enemy_index", 0)) and not dead else ""
			foes.append("%s %d碼%s%s" % [str(e.get("name", "敵人")), d, mark, cur])
		return "2D距離(與你) 我方:%s  敵方:%s" % [" / ".join(mine), " , ".join(foes)]
	var mine: Array[String] = []
	mine.append("你 %d" % _combat_player_distance())
	for c0 in _combat_party_for_distance():
		if not (c0 is Dictionary):
			continue
		var c: Dictionary = c0
		if int(c.get("hp", 0)) <= 0:
			continue
		mine.append("%s %d" % [str(c.get("name", "同伴")), _combat_ally_distance(c)])
	var foes: Array[String] = []
	for i in range(enemies.size()):
		var e: Dictionary = enemies[i]
		var dead := int(e.get("hp", 0)) <= 0
		foes.append("%s %d%s" % [str(e.get("name", "敵人")), _combat_enemy_distance_at(i), "（倒下）" if dead else ""])
	return "距離位置　我方：%s　敵方：%s" % ["／".join(mine), "、".join(foes)]

func _combat_living_enemies() -> Array:
	var out: Array = []
	for e in combat_state.get("enemies", []):
		if int((e as Dictionary).get("hp", 0)) > 0:
			out.append(e)
	return out

func _combat_advance_to_next_living_enemy() -> bool:
	_combat_sync_top_level_to_enemy()
	var enemies: Array = combat_state.get("enemies", [])
	for i in range(enemies.size()):
		var e: Dictionary = enemies[i]
		if int(e.get("hp", 0)) > 0:
			combat_state["enemy_index"] = i
			_combat_sync_enemy_to_top_level()
			return true
	return false

func _combat_show_enemy_portraits() -> void:
	var enemies: Array = combat_state.get("enemies", [])
	var idx := 0
	for e0 in enemies:
		var e: Dictionary = e0
		var portrait := str(e.get("portrait", ""))
		if portrait != "":
			var label := str(e.get("name", "敵人"))
			_log("[b]%d. %s[/b]" % [idx + 1, label])
			_log(_portrait_bbcode(portrait, 216))
		idx += 1

func _combat_enemy_notice_target(enemy: Dictionary) -> int:
	# no explicit Spot Hidden/Listen on monster data; use simple proxy
	var stats_notice := int(enemy.get("notice", 0))
	if stats_notice > 0:
		return clampi(stats_notice, 5, 99)
	return clampi(int(enemy.get("dex", 50)), 20, 90)

func _start_combat_encounter(monster_id, intro_text: String, can_flee: bool = true, next_event_on_win: bool = true, allow_ambush: bool = true, exposed_reason: String = "") -> void:
	var exposed := (not allow_ambush) or exposed_reason != ""
	_log(intro_text)
	_clear_choices()
	house_map_state["suppress_house_map_once"] = true
	if exposed:
		if exposed_reason != "":
			_log("[color=#adb5bd]無法突襲：%s[/color]" % exposed_reason)
		_add_choice("正面交戰", func(): _start_combat(monster_id, "你選擇正面迎戰。", can_flee, next_event_on_win, true))
		return
	_add_choice("嘗試突襲（潛行對抗）", func(): _combat_try_player_ambush(monster_id, can_flee, next_event_on_win))
	_add_choice("正面交戰", func(): _start_combat(monster_id, "你選擇正面迎戰。", can_flee, next_event_on_win, true))

func _combat_try_player_ambush(monster_id, can_flee: bool = true, next_event_on_win: bool = true) -> void:
	# build temp enemy info for notice check
	var ids: Array = []
	if monster_id is Array:
		for m in (monster_id as Array):
			ids.append(str(m))
	else:
		ids.append(str(monster_id))
	var first := _get_monster(str(ids[0])) if not ids.is_empty() else {}
	var enemy_notice := _combat_enemy_notice_target(first)

	# 全隊取潛行最高者
	var best_name := str(investigator.get("name", "調查員"))
	var stealth_target := clampi(_skill_value("潛行"), 1, 99)
	var party: Array = []
	if not companions.is_empty():
		party = companions
	elif _companion_can_act():
		party = [companion]
	for c0 in party:
		if not (c0 is Dictionary): continue
		var cd: Dictionary = c0
		if int(cd.get("hp", 0)) <= 0: continue
		var cv := clampi(_companion_skill_value_from_data(cd, "潛行"), 1, 99)
		if cv > stealth_target:
			stealth_target = cv
			best_name = str(cd.get("name", "同行者"))

	var stealth_roll := _roll_d100()
	var stealth_level := _combat_success_level(stealth_roll, stealth_target)
	var notice_roll := _roll_d100()
	var notice_level := _combat_success_level(notice_roll, enemy_notice)
	_log("[color=#8ecae6]突襲檢定（潛行，由%s執行）[/color]：擲出 %d / 目標 %d → %s" % [best_name, stealth_roll, stealth_target, _combat_success_level_name(stealth_level)])
	_log("[color=#f4a261]敵方察覺（偵查/聆聽代用）[/color]：擲出 %d / 目標 %d → %s" % [notice_roll, enemy_notice, _combat_success_level_name(notice_level)])

	if stealth_level > notice_level and stealth_level > 0:
		_log("[color=#90be6d]突襲成立！你取得先手機會。[/color]")
		_start_combat(monster_id, "你從陰影中發動突襲。", can_flee, next_event_on_win, false)
		# free surprise attack (auto hit, no reaction)
		_combat_apply_player_surprise_attack()
		if not bool(combat_state.get("active", false)):
			return
		# then enter normal rounds by DEX order
		_combat_refresh_turn_order()
		_combat_log_turn_order()
		_combat_advance_turn()
		return

	_log("[color=#f4a261]突襲失敗，敵人察覺了你。[/color]")
	_start_combat(monster_id, "突襲失敗，敵人已察覺你的接近。", can_flee, next_event_on_win, true)

func _combat_apply_player_surprise_attack() -> void:
	if not bool(combat_state.get("active", false)):
		return
	_ensure_weapon_state()
	var w := _equipped_weapon()
	var wname := str(w.get("name", "徒手"))
	var dmg := _roll_damage_expr(str(w.get("damage", "1D3+DB")))
	# surprise: auto hit, no dodge/counter; target unaware
	_log("[color=#90be6d]突襲攻擊（自動命中，目標無法反應）[/color]：你使用%s造成 %d 點傷害。[/color]" % [wname, dmg])
	combat_state["hp"] = int(combat_state.get("hp", 0)) - dmg
	_combat_sync_top_level_to_enemy()
	if int(combat_state.get("hp", 0)) <= 0:
		if _combat_advance_to_next_living_enemy():
			_log("[b]下一個敵人上前：%s（HP %d/%d）[/b]" % [str(combat_state.get("name","敵人")), int(combat_state.get("hp",0)), int(combat_state.get("max_hp",0))])
		else:
			_combat_win()
			return

func _start_combat(monster_id, intro_text: String, can_flee: bool = true, next_event_on_win: bool = true, auto_round: bool = true) -> void:
	var ids: Array = []
	if monster_id is Array:
		for m in (monster_id as Array):
			ids.append(str(m))
	elif typeof(monster_id) == TYPE_STRING:
		ids.append(str(monster_id))
	else:
		ids.append(str(monster_id))
	if ids.is_empty():
		_log("（找不到怪物資料）")
		_next_event()
		return
	# cap at 4
	if ids.size() > 4:
		ids = ids.slice(0, 4)
	var enemies: Array = []
	for mid in ids:
		var e := _combat_build_enemy(str(mid))
		if not e.is_empty():
			enemies.append(e)
	if enemies.is_empty():
		_log("（找不到怪物資料）")
		_next_event()
		return
	combat_state = {
		"active": true,
		"can_flee": can_flee,
		"next_event_on_win": next_event_on_win,
		"round": 1,
		"player_dodging": false,
		"player_dist": 2, # legacy mirror; 2D unit_pos is source of truth
		"enemy_dist": 2, # legacy mirror; 2D unit_pos is source of truth
		"ally_distances": {}, # legacy mirror; 2D unit_pos is source of truth
		"enemies": enemies,
		"enemy_index": 0,
		"turn_pos": -1,
		"reactions_used_this_round": 0,
		"unit_pos": {},
		"unit_move_left": {},
		"target_mode": ""
	}
	for c0 in _combat_party_for_distance():
		if c0 is Dictionary:
			_combat_set_ally_distance(c0, 2)
	_combat_sync_enemy_to_top_level()
	_combat_setup_unit_positions()
	# sync legacy mirrors from 2D source of truth
	combat_state["enemy_dist"] = _combat_enemy_distance()
	for c0 in _combat_party_for_distance():
		if c0 is Dictionary:
			_combat_set_ally_distance(c0, _combat_ally_distance(c0))
	_combat_ui_show()
	if combat_combat_log != null:
		combat_combat_log.clear()
	_log(intro_text)
	_combat_show_enemy_portraits()
	var names: Array[String] = []
	for e0 in enemies:
		var e: Dictionary = e0
		names.append("%s(HP %d/%d)" % [str(e.get("name","敵人")), int(e.get("hp",0)), int(e.get("max_hp",0))])
	_log("[b]戰鬥開始！[/b] 敵人：%s" % "、".join(names))
	_combat_refresh_turn_order()
	_combat_log_turn_order()
	if auto_round:
		_combat_advance_turn()

func _combat_round() -> void:
	if not bool(combat_state.get("active", false)):
		return
	if _check_end():
		combat_state["active"] = false
		return
	_combat_sync_enemy_to_top_level()
	_combat_ui_refresh()
	if int(combat_state.get("hp", 0)) <= 0:
		if _combat_advance_to_next_living_enemy():
			_log("[b]下一個敵人上前：%s（HP %d/%d）[/b]" % [str(combat_state.get("name","敵人")), int(combat_state.get("hp",0)), int(combat_state.get("max_hp",0))])
		else:
			_combat_win()
			return
	combat_state["player_dodging"] = false
	_clear_choices()
	var cname := str(combat_state.get("name", "敵人"))
	var w := _equipped_weapon()
	var wr := _combat_weapon_reach(w)
	var p_hp := int(investigator.get("hp", 0))
	var p_max := int(investigator.get("max_hp", 0))
	var p_san := int(investigator.get("san", 0))
	var p_smax := int(investigator.get("max_san", 0))
	var living: Array = _combat_living_enemies()
	var living_txt := ""
	if int((combat_state.get("enemies", []) as Array).size()) > 1:
		living_txt = "（剩餘敵人 %d）" % living.size()
	_log("[b]第 %d 回合[/b] - %s HP %d/%d%s　你 HP %d/%d SAN %d/%d　武器：%s（射程 %d）" % [
		int(combat_state.get("round", 1)),
		cname, int(combat_state.get("hp",0)), int(combat_state.get("max_hp",0)),
		living_txt,
		p_hp, p_max, p_san, p_smax,
		str(w.get("name","徒手")), wr
	])
	if bool(investigator.get("unconscious", false)) or p_hp <= 0:
		if bool(investigator.get("dying", false)):
			if bool(investigator.get("temp_hp_stabilized", false)):
				_log("[color=#f4a261]你處於瀕死穩定狀態（暫時 HP 1），昏迷/虛弱，無法行動。需要醫學治療才能真正脫離危險。[/color]")
			else:
				_log("[color=#ff4d4f]你處於瀕死狀態，昏迷、生命垂危。回合結束將進行 CON 檢定。[/color]")
		else:
			_log("[color=#f4a261]你昏迷了，無法行動。請等待同伴協助。[/color]")
		_add_choice("昏迷中，跳過回合（由同伴行動）", _after_player_combat_action)
		return

	var _atk_skill := str(w.get("skill","格鬥(鬥毆)"))
	var _atk_val := clampi(_skill_value(_atk_skill), 1, 99)
	_add_choice("攻擊（%s / %s 檢定%d%%）→ 點擊敵人" % [str(w.get("name","徒手")), _atk_skill, _atk_val], func(): _combat_player_choose_attack_target(false))
	_add_choice("瞄準要害攻擊（%s / %s 檢定%d%%）→ 點擊敵人" % [str(w.get("name","徒手")), _atk_skill, clampi(_atk_val - 20, 1, 99)], func(): _combat_player_choose_attack_target(true))
	if not _known_spells().is_empty():
		_add_choice("施放法術", func(): _show_spell_cast_menu(true))
	_add_choice("閃避（本回合優先嘗試閃避敵人攻擊）", _combat_player_dodge)
	if _skill_value("急救") >= 30 and int(investigator.get("hp",0)) < int(investigator.get("max_hp",0)):
		_add_choice("急救（檢定回復少量HP）", _combat_player_first_aid, false, -1, "急救")
	_add_choice("結束回合（可先點戰場空地移動）", _after_player_combat_action, false, -1, "", [], Color("#6c757d"))
	if bool(combat_state.get("can_flee", true)):
		_add_choice("逃跑（DEX）", _combat_player_flee, false, -1, "DEX")

func _combat_roll_damage(dmg: String) -> int:
	# supports "1d6+1", "1d4+1", "1d6"
	var s := dmg.strip_edges()
	var bonus := 0
	if "+" in s:
		var parts := s.split("+")
		s = parts[0]
		bonus = int(parts[1])
	elif "-" in s and s.find("-") > 0:
		var parts2 := s.split("-")
		s = parts2[0]
		bonus = -int(parts2[1])
	var n := 1
	var die := 6
	if "d" in s:
		var dp := s.split("d")
		n = maxi(1, int(dp[0]))
		die = maxi(2, int(dp[1]))
	var total := bonus
	for i in range(n):
		total += rng.randi_range(1, die)
	return maxi(1, total)

func _combat_player_move_closer() -> void:
	if not bool(combat_state.get("active", false)): return
	var ek := "enemy:%d" % int(combat_state.get("enemy_index", 0))
	var pp := _combat_unit_pos("player")
	var ep := _combat_unit_pos(ek)
	if pp.x >= 0 and ep.x >= 0:
		var move_left := _combat_actor_move_left("player")
		if move_left <= 0.01:
			_log("[color=#adb5bd]本回合移動力已用完。[/color]"); _combat_ui_refresh(); return
		var delta := ep - pp
		var dist := delta.length()
		if dist <= 2.0:
			_log("[color=#adb5bd]你已經在近戰距離內。[/color]"); _combat_ui_refresh(); return
		var step: float = minf(move_left, minf(maxf(0.0, dist - 2.0), 4.0))
		var dest := _combat_clamp_to_field(pp + delta.normalized() * step)
		if _combat_pos_blocked(dest, "player"):
			_log("[color=#adb5bd]前方被佔據，無法靠近。[/color]"); _combat_ui_refresh(); return
		_combat_set_unit_pos("player", dest)
		_combat_set_actor_move_left("player", move_left - step)
		_log("[color=#8ecae6]你向%s靠近 %.1f 碼（距離 %.1f 碼，剩餘移動 %.1f）。[/color]" % [str(combat_state.get("name","敵人")), step, _combat_unit_pos("player").distance_to(ep), _combat_actor_move_left("player")])
		_combat_ui_refresh(); return
	# fallback (legacy mapless mode): keep legacy dist mirror only
	var before := _combat_player_distance()
	var dist := maxi(0, before - 2)
	combat_state["player_dist"] = dist
	_log("你向敵人靠近（剩餘移動由2D戰場為準）。")
	_combat_ui_refresh()

func _combat_player_move_away() -> void:
	if not bool(combat_state.get("active", false)): return
	var ek := "enemy:%d" % int(combat_state.get("enemy_index", 0))
	var pp := _combat_unit_pos("player")
	var ep := _combat_unit_pos(ek)
	if pp.x >= 0 and ep.x >= 0:
		var move_left := _combat_actor_move_left("player")
		if move_left <= 0.01:
			_log("[color=#adb5bd]本回合移動力已用完。[/color]"); _combat_ui_refresh(); return
		var delta := pp - ep
		if delta.length() <= 0.01:
			delta = Vector2(-1,0)
		var step: float = minf(move_left, 4.0)
		var dest := _combat_clamp_to_field(pp + delta.normalized() * step)
		if _combat_pos_blocked(dest, "player"):
			_log("[color=#adb5bd]後方受阻，無法拉開。[/color]"); _combat_ui_refresh(); return
		if _combat_move_leaves_melee("player", dest):
			if not _combat_try_disengage_for_move("player"):
				_combat_ui_refresh(); return
		_combat_set_unit_pos("player", dest)
		_combat_set_actor_move_left("player", move_left - step)
		_log("[color=#8ecae6]你拉開距離 %.1f 碼（距離 %.1f 碼，剩餘移動 %.1f）。[/color]" % [step, _combat_unit_pos("player").distance_to(ep), _combat_actor_move_left("player")])
		_combat_ui_refresh(); return
	# fallback (legacy mapless mode): keep legacy dist mirror only
	var before := _combat_player_distance()
	var dist := mini(30, before + 2)
	combat_state["player_dist"] = dist
	_log("你拉開距離（剩餘移動由2D戰場為準）。")
	_combat_ui_refresh()

func _combat_player_choose_attack_target(aim_head: bool) -> void:
	if not bool(combat_state.get("active", false)): return
	_ensure_weapon_state()
	var w := _equipped_weapon()
	combat_state["target_mode"] = "aim" if aim_head else "attack"
	_clear_choices()
	_log("[color=#f4d35e]已選擇%s。請在地圖上點擊敵人目標（會自動靠近並進行攻擊）。[/color]" % ("瞄準要害攻擊" if aim_head else "攻擊"))
	_log("[color=#adb5bd]右鍵可取消目標選擇。[/color]")
	_add_choice("取消，回到戰鬥指令", func():
		combat_state["target_mode"] = ""
		_combat_round()
	, false, -1, "", [], Color("#adb5bd"))

func _combat_player_attack(aim_head: bool = false, target_index: int = -1) -> void:
	if not bool(combat_state.get("active", false)): return
	if target_index >= 0:
		var enemies_check: Array = combat_state.get("enemies", [])
		if target_index < enemies_check.size() and int((enemies_check[target_index] as Dictionary).get("hp", 0)) > 0:
			_combat_sync_top_level_to_enemy()
			combat_state["enemy_index"] = target_index
			_combat_sync_enemy_to_top_level()
	_ensure_weapon_state()
	var w := _equipped_weapon()
	var wname := str(w.get("name", "徒手"))
	var wsk := str(w.get("skill", "格鬥(鬥毆)"))
	var reach := _combat_weapon_reach(w)
	var target_key := "enemy:%d" % int(combat_state.get("enemy_index", 0))
	var gapf := _combat_distance_yards("player", target_key)
	var gap := int(round(gapf))
	if gapf > float(reach) + 0.05:
		_log("目標距離 %d 碼（%s 射程 %d 碼），超出射程無法攻擊。請先移動。" % [gap, wname, reach])
		_after_player_combat_action()
		return
	var aim_penalty := -20 if aim_head else 0
	var surprise_head := bool(combat_state.get("player_surprise_head", false)) and aim_head
	var r := _check_with_companion(wsk, aim_penalty)
	var auto_success := surprise_head and str(r.get("result","")) != "大失敗"
	if auto_success:
		r["success"] = true
		if str(r.get("result","")) == "失敗" or str(r.get("result","")) == "大失敗":
			r["result"] = "成功"
	if r.success:
		var _dexpr := str(w.get("damage", "1D3+DB"))
		var _is_thrown := _combat_is_thrown_weapon(w)
		var _is_explosive := _combat_is_explosive_weapon(w)
		var _db_info: Dictionary = _damage_bonus(investigator)
		var _db_val := int(_db_info.get("value", 0))
		var _base_expr := _dexpr
		var _used_half_db := false
		if _is_thrown and _dexpr.find("DB") != -1:
			_base_expr = _dexpr.replace("+DB", "").replace("+ DB", "").strip_edges()
			_used_half_db = true
		var dmg := 0
		if _used_half_db:
			dmg = _roll_damage_expr(_base_expr) + int(floor(float(_db_val) / 2.0))
		else:
			dmg = _roll_damage_expr(_dexpr)
		if str(w.get("id","")) == "thrown_rock":
			dmg = _roll_damage_expr("1D4") + int(floor(float(_db_val) / 2.0))
		var extreme := str(r.get("result","")) == "極限成功" or str(r.get("result","")) == "大成功"
		if extreme:
			if _combat_weapon_impales(w) and not _is_explosive:
				var extra := _roll_damage_expr(_base_expr) if _used_half_db else _roll_damage_expr(_dexpr)
				dmg += extra
				_log("[color=#90be6d]極限成功/貫穿！傷害加劇。[/color]")
			else:
				dmg = maxi(dmg, dmg + 2)
				_log("[color=#90be6d]極限成功！非貫穿/爆裂物以最大傷害計算（簡化）。[/color]")
		var imbue_turns := int(investigator.get("weapon_imbue_turns", 0))
		if imbue_turns > 0:
			dmg += rng.randi_range(1, 4)
			investigator["weapon_imbue_turns"] = maxi(0, imbue_turns - 1)
			_log("[color=#90be6d]武器附靈發動，額外造成傷害（剩餘 %d 次）。[/color]" % int(investigator.get("weapon_imbue_turns",0)))
		if bool(combat_state.get("enemy_revealed", false)):
			dmg += 1
		if _is_explosive:
			# 爆裂/燃燒投擲物：以目標位置為中心套用半徑傷害
			_log("[color=#90be6d]你使用%s命中%s附近區域！[/color]" % [wname, combat_state["name"]])
			_combat_apply_explosive_damage(target_key, w, dmg)
			_combat_consume_thrown_weapon(w)
			_combat_sync_top_level_to_enemy()
		else:
			var enemy_armor := int(combat_state.get("armor", 0))
			if aim_head:
				enemy_armor = 0
				dmg += rng.randi_range(1, 4)
				_log("[color=#90be6d]瞄準要害命中要害，無視目標護甲。[/color]")
			dmg = maxi(1, dmg - enemy_armor)
			combat_state["hp"] = int(combat_state.get("hp",0)) - dmg
			if aim_head:
				_log("[color=#90be6d]你瞄準要害使用%s命中%s，造成 %d 傷害。[/color]" % [wname, combat_state["name"], dmg])
			else:
				_log("[color=#90be6d]你使用%s命中%s，造成 %d 傷害。[/color]" % [wname, combat_state["name"], dmg])
			if _is_thrown:
				_combat_consume_thrown_weapon(w)
	else:
		var _is_thrown2 := _combat_is_thrown_weapon(w)
		var _is_explosive2 := _combat_is_explosive_weapon(w)
		if aim_head:
			_log("你瞄準%s頭部使用%s攻擊，但沒有命中。" % [combat_state["name"], wname])
		else:
			_log("你使用%s攻擊%s，但沒有命中。" % [wname, combat_state["name"]])
		# 投擲物：失手也會消耗；爆裂物失手可偏離（簡化：落在目標附近半徑外不造成傷害）
		if _is_thrown2:
			_combat_consume_thrown_weapon(w)
			if _is_explosive2:
				_log("[color=#adb5bd]%s 落空偏離，未造成有效爆炸傷害（簡化處理）。[/color]" % str(w.get("name","爆裂物")))
	_after_player_combat_action()

func _combat_player_dodge() -> void:
	if not bool(combat_state.get("active", false)): return
	combat_state["player_dodging"] = true
	_log("你專注觀察%s的動作，準備閃避下一次攻擊。" % combat_state["name"])
	_after_player_combat_action()

func _first_aid_within_time_limit() -> bool:
	if not investigator.has("last_injury_game_minutes"):
		# 舊存檔/未記錄受傷時間：若目前有傷勢則寬鬆允許
		return int(investigator.get("hp",0)) < int(investigator.get("max_hp",0)) or bool(investigator.get("unconscious", false)) or bool(investigator.get("dying", false))
	return (maxi(0, game_minutes) - int(investigator.get("last_injury_game_minutes", -999999))) <= 60

func _first_aid_missing_hp(target: Dictionary) -> int:
	return maxi(0, int(target.get("max_hp", 0)) - int(target.get("hp", 0)))

func _first_aid_target_name(kind: String, target: Dictionary) -> String:
	if kind == "investigator":
		return str(investigator.get("name", "調查員"))
	return str(target.get("name", "同伴"))

func _pick_first_aid_target() -> Dictionary:
	var candidates: Array[Dictionary] = []
	# investigator
	if _first_aid_missing_hp(investigator) > 0 or bool(investigator.get("unconscious", false)) or bool(investigator.get("dying", false)):
		if not bool(investigator.get("first_aid_treated_this_injury", false)):
			candidates.append({"kind":"investigator", "ref": investigator, "name": str(investigator.get("name", "調查員")), "missing": _first_aid_missing_hp(investigator)})
	# companions
	for c in companions:
		if not (c is Dictionary):
			continue
		var cd: Dictionary = c
		if bool(cd.get("dead", false)):
			continue
		var missing := _first_aid_missing_hp(cd)
		if missing <= 0 and not bool(cd.get("unconscious", false)) and not bool(cd.get("dying", false)):
			continue
		if bool(cd.get("first_aid_treated_this_injury", false)):
			continue
		candidates.append({"kind":"companion", "ref": cd, "name": str(cd.get("name", "同伴")), "missing": missing})
	if candidates.is_empty():
		return {}
	candidates.sort_custom(func(a, b): return int(a.get("missing", 0)) > int(b.get("missing", 0)))
	return candidates[0]

func _apply_first_aid_to_target(kind: String, target: Dictionary, healer_name: String, success: bool) -> void:
	if not success:
		_log("%s 的急救沒有明顯改善。" % healer_name)
		return
	if kind == "investigator":
		var dying := bool(investigator.get("dying", false))
		var stabilized := bool(investigator.get("temp_hp_stabilized", false))
		if dying and not stabilized:
			investigator["hp"] = 1
			investigator["temp_hp_stabilized"] = true
			investigator["unconscious"] = true
			investigator["dying"] = true
			_log("[color=#90be6d]%s 急救成功：%s 已穩定，獲得 1 點暫時 HP（免除死亡檢定，但仍昏迷/重傷，需後續醫學治療）。[/color]" % [healer_name, str(investigator.get("name","調查員"))])
		else:
			investigator["hp"] = mini(int(investigator.get("max_hp",1)), maxi(0, int(investigator.get("hp",0))) + 1)
			if bool(investigator.get("unconscious", false)):
				if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
					investigator["unconscious"] = true
					investigator["shock_unconscious"] = false
					_log("[color=#90be6d]%s 急救成功：%s 恢復 1 HP，但因 MP 耗盡仍昏迷（HP %d/%d）。[/color]" % [healer_name, str(investigator.get("name","調查員")), int(investigator.get("hp",0)), int(investigator.get("max_hp",0))])
				else:
					_clear_dying_state()
					_log("[color=#90be6d]%s 急救成功：%s 恢復 1 HP 並甦醒（HP %d/%d）。[/color]" % [healer_name, str(investigator.get("name","調查員")), int(investigator.get("hp",0)), int(investigator.get("max_hp",0))])
			else:
				_log("[color=#90be6d]%s 急救成功：%s 恢復 1 HP（HP %d/%d）。[/color]" % [healer_name, str(investigator.get("name","調查員")), int(investigator.get("hp",0)), int(investigator.get("max_hp",0))])
		investigator["first_aid_treated_this_injury"] = true
		_update_status()
		return
	# companion
	var hp_before := int(target.get("hp", 0))
	var hp_max := int(target.get("max_hp", 0))
	target["hp"] = mini(hp_max, hp_before + 1)
	target["first_aid_treated_this_injury"] = true
	_log("[color=#90be6d]%s 急救成功：%s 恢復 1 HP（HP %d/%d）。[/color]" % [healer_name, str(target.get("name","同伴")), int(target.get("hp",0)), hp_max])
	_sync_primary_companion()
	_update_status()

func _combat_player_first_aid() -> void:
	if not bool(combat_state.get("active", false)): return
	var target := _pick_first_aid_target()
	if target.is_empty():
		_log("[color=#f4a261]目前沒有可急救的傷者（可能已急救過或無人受傷）。[/color]")
		_after_player_combat_action()
		return
	var kind := str(target.get("kind", ""))
	var tref: Dictionary = target.get("ref", {})
	var tname := str(target.get("name", "目標"))
	var injury_min := int(tref.get("last_injury_game_minutes", -999999))
	if tref.has("last_injury_game_minutes") and (maxi(0, game_minutes) - injury_min) > 60:
		_log("[color=#f4a261]%s 距離受傷已超過 1 小時，急救時效已過（需接受醫學治療）。[/color]" % tname)
		_after_player_combat_action()
		return
	var bonus := 0
	var _has_kit := _has_item("first_aid_kit")
	if not _has_kit:
		for _c in companions:
			if _c is Dictionary and (_c as Dictionary).get("items", []).has("first_aid_kit"):
				_has_kit = true
				break
	if _has_kit:
		bonus += 20
	_log("[color=#adb5bd]急救目標：%s（優先處理 HP 損失較多者）[/color]" % tname)
	var r := _check_with_companion("急救", bonus)
	_apply_first_aid_to_target(kind, tref, str(investigator.get("name", "調查員")), bool(r.success))
	_after_player_combat_action()

func _combat_player_flee() -> void:
	if not bool(combat_state.get("active", false)): return
	if not bool(combat_state.get("can_flee", true)):
		_log("你無法逃離。")
		_combat_round()
		return
	# 2D: if engaged in melee, must disengage first (consistent with movement)
	if _combat_has_positions() and _combat_in_melee_range("player"):
		if not _combat_try_disengage_for_move("player"):
			_log("你被敵人纏住，這回合未能脫身。")
			_after_player_combat_action()
			return
	var r := _check_with_companion("DEX")
	if r.success:
		_advance_game_time(1, "戰鬥脫離")
		_log("你成功脫離戰鬥，暫時甩開%s。" % combat_state["name"])
		var injured := bool(combat_state.get("someone_injured", false))
		combat_state["active"] = false
		_combat_ui_hide()
		combat_state.clear()
		var next_callable := Callable(self, "_show_house_map") if not house_map_state.is_empty() else Callable(self, "_next_event")
		if next_callable.is_valid():
			next_callable.call()
		return
	else:
		_log("你嘗試逃跑，但被%s追上了，這一回合被打斷。" % combat_state["name"])
		_after_player_combat_action()

func _companion_try_rescue_protagonist() -> bool:
	if not _companion_can_act(): return false
	if not bool(investigator.get("unconscious", false)) and int(investigator.get("hp", 0)) > 0:
		return false
	var cname := str(companion.get("name", "同行者"))
	var dying := bool(investigator.get("dying", false))
	var temp_stab := bool(investigator.get("temp_hp_stabilized", false))
	var first_aid := _companion_skill_value("急救")
	var medicine := _companion_skill_value("醫學")

	# If dying and already stabilized with temp HP, prefer Medicine to truly save
	if dying and temp_stab and medicine > 0:
		var roll_m := _roll_d100()
		var ok_m := roll_m <= clampi(medicine, 1, 99)
		_log("[color=#90be6d]%s 嘗試醫學治療[/color]：擲出 %d / 目標 %d → %s" % [cname, roll_m, clampi(medicine,1,99), "成功" if ok_m else "失敗"])
		if ok_m:
			var heal := rng.randi_range(1, 3)
			investigator["hp"] = mini(int(investigator.get("max_hp",1)), maxi(1, heal))
			_clear_dying_state()
			_log("[color=#90be6d]%s 醫學治療成功，你恢復 %d HP 並真正脫離危險（HP %d/%d）。[/color]" % [cname, heal, int(investigator.get("hp",0)), int(investigator.get("max_hp",0))])
			_check_major_wound_recovery()
			_update_status()
			return true
		else:
			_log("%s 醫學治療失敗，你仍處於暫時穩定狀態。" % cname)
			return true

	# Smelling salts for unconscious (not dying)
	if (not dying) and bool(investigator.get("unconscious", false)) and _has_item("smelling_salts"):
		if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
			_log("[color=#f4a261]%s 使用嗅鹽，但你因 MP 耗盡而極度虛弱，仍無法清醒（需自然恢復至少 1 點 MP）。[/color]" % cname)
			return true
		_log("[color=#90be6d]%s 使用嗅鹽刺激你的嗅覺。[/color]" % cname)
		investigator["hp"] = mini(int(investigator.get("max_hp",1)), maxi(1, int(investigator.get("hp",0)) + 1))
		_clear_dying_state()
		_log("[color=#90be6d]%s 用嗅鹽喚醒了你（HP %d/%d）。[/color]" % [cname, int(investigator.get("hp",0)), int(investigator.get("max_hp",0))])
		_update_status()
		return true

	# Try First Aid
	if first_aid > 0:
		if bool(investigator.get("first_aid_treated_this_injury", false)):
			_log("[color=#f4a261]%s 判斷這一波傷勢已急救過一次，需等再次受傷後才能再急救。[/color]" % cname)
			return false
		if not _first_aid_within_time_limit():
			_log("[color=#f4a261]%s 判斷距離受傷已超過 1 小時，急救時效已過（需醫學治療）。[/color]" % cname)
			return false
		var roll_f := _roll_d100()
		var ok_f := roll_f <= clampi(first_aid, 1, 99)
		_log("[color=#90be6d]%s 嘗試急救[/color]：擲出 %d / 目標 %d → %s" % [cname, roll_f, clampi(first_aid,1,99), "成功" if ok_f else "失敗"])
		if ok_f:
			if dying:
				# Rule 1 step 1: stabilize, 1 temp HP, stop death checks, still unconscious/weak
				investigator["hp"] = 1
				investigator["temp_hp_stabilized"] = true
				investigator["unconscious"] = true
				investigator["dying"] = true
				_log("[color=#90be6d]%s 急救成功：你獲得 1 點臨時 HP，停止死亡檢定，但仍昏迷/虛弱。需要醫學治療才能真正救活。[/color]" % cname)
			else:
				# Rule 2: no major wound unconscious - +1 HP and wake up
				investigator["hp"] = mini(int(investigator.get("max_hp",1)), maxi(1, int(investigator.get("hp",0)) + 1))
				if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
					investigator["unconscious"] = true
					investigator["shock_unconscious"] = false
					_log("[color=#90be6d]%s 急救成功：你恢復 1 HP，但因 MP 耗盡仍昏迷（HP %d/%d）。[/color]" % [cname, int(investigator.get("hp",0)), int(investigator.get("max_hp",0))])
				else:
					_clear_dying_state()
					_log("[color=#90be6d]%s 急救成功：你恢復 1 HP 並甦醒（HP %d/%d）。[/color]" % [cname, int(investigator.get("hp",0)), int(investigator.get("max_hp",0))])
			investigator["first_aid_treated_this_injury"] = true
			_update_status()
			return true
		else:
			_log("%s 急救失敗。" % cname)
			# If dying and not stabilized, still in danger; if unconscious no major wound, remains unconscious
			return true

	# Fallback to medicine if no first aid skill? try medicine
	if medicine > 0:
		var roll_m2 := _roll_d100()
		var ok_m2 := roll_m2 <= clampi(medicine, 1, 99)
		_log("[color=#90be6d]%s 嘗試醫學救助[/color]：擲出 %d / 目標 %d → %s" % [cname, roll_m2, clampi(medicine,1,99), "成功" if ok_m2 else "失敗"])
		if ok_m2:
			var heal2 := rng.randi_range(1, 3)
			investigator["hp"] = mini(int(investigator.get("max_hp",1)), maxi(1, heal2))
			_clear_dying_state()
			_log("[color=#90be6d]%s 醫學成功，你恢復 %d HP（HP %d/%d）。[/color]" % [cname, heal2, int(investigator.get("hp",0)), int(investigator.get("max_hp",0))])
			_check_major_wound_recovery()
			_update_status()
		else:
			_log("%s 醫學救助失敗。" % cname)
		return true
	return false

func _companion_combat_attack(aim_head: bool = false, target_index: int = -1) -> void:
	if not bool(combat_state.get("active", false)): return
	if not _companion_can_act(): return
	if int(combat_state.get("hp", 0)) <= 0 and not bool(investigator.get("unconscious", false)):
		return
	# If protagonist is downed, prioritize rescue
	if bool(investigator.get("unconscious", false)) or int(investigator.get("hp", 0)) <= 0:
		if _companion_try_rescue_protagonist():
			return
	if int(combat_state.get("hp", 0)) <= 0: return
	if target_index >= 0:
		var enemies_check: Array = combat_state.get("enemies", [])
		if target_index < enemies_check.size() and int((enemies_check[target_index] as Dictionary).get("hp", 0)) > 0:
			_combat_sync_top_level_to_enemy()
			combat_state["enemy_index"] = target_index
			_combat_sync_enemy_to_top_level()
	_ensure_companion_inventory_state()
	var cname := str(companion.get("name", "同行者"))
	var ceq: Dictionary = companion.get("equipment", {})
	var cw_id := str(ceq.get("weapon", companion.get("equipped_weapon", "unarmed")))
	var w := _get_weapon(cw_id)
	if w.is_empty():
		w = _get_weapon("unarmed")
		cw_id = "unarmed"
	var reach := _combat_weapon_reach(w, companion)
	var akey := "ally:" + str(companion.get("id", ""))
	var ekey := "enemy:%d" % int(combat_state.get("enemy_index", 0))
	var gapf := _combat_gap_between(akey, ekey) if _combat_unit_pos(akey).x >= 0 else float(_combat_gap(_combat_ally_distance(companion), _combat_enemy_distance()))
	var gap := int(round(gapf))
	var skill_name := str(w.get("skill", "格鬥(鬥毆)"))
	var skill_val := _companion_skill_value(skill_name)
	# if companion has better combat skill matching weapon type, allow fallback? keep simple: use weapon skill
	if gapf > float(reach) + 0.05:
		_log("[color=#90be6d]%s 距離 %d，超出%s的近戰（%d），需要先接近。[/color]" % [cname, gap, str(w.get("name","徒手")), int(round(reach))])
		return
	var aim_penalty := -20 if aim_head else 0
	var roll := _roll_d100()
	var success := roll <= clampi(skill_val + aim_penalty, 1, 99)
	_log("[color=#90be6d]%s%s（%s/%s）[/color]：擲出 %d / 目標 %d → %s" % [cname, " 瞄準要害攻擊" if aim_head else " 攻擊", str(w.get("name","徒手")), skill_name, roll, clampi(skill_val + aim_penalty,1,99), "命中" if success else "失敗"])
	var _is_thrown := _combat_is_thrown_weapon(w)
	var _is_explosive := _combat_is_explosive_weapon(w)
	if success:
		var dmg := _roll_damage_expr(str(w.get("damage", "1D3+DB")), companion)
		if roll <= maxi(1, int(clampi(skill_val,1,99) / 5)):
			dmg += _roll_damage_expr(str(w.get("damage", "1D3+DB")), companion)
		if _is_explosive:
			_combat_apply_explosive_damage(ekey, w, dmg)
		else:
			dmg = maxi(1, dmg - int(combat_state.get("armor", 0)))
			combat_state["hp"] = int(combat_state.get("hp", 0)) - dmg
			_log("[color=#90be6d]%s 對%s造成 %d 傷害。[/color]" % [cname, str(combat_state.get("name","敵人")), dmg])
	else:
		if _is_explosive:
			_log("[color=#adb5bd]%s 投擲的%s偏離目標，未造成有效爆炸傷害（簡化處理）。[/color]" % [cname, str(w.get("name","爆裂物"))])
	if _is_thrown:
		_combat_consume_thrown_weapon(w, companion)

func _mark_companion_injured(comp: Dictionary) -> void:
	if comp.is_empty():
		return
	comp["last_injury_game_minutes"] = game_minutes
	comp["first_aid_treated_this_injury"] = false
	comp["medicine_treated_this_injury"] = false

func _companion_do_first_aid() -> void:
	if not _companion_can_act():
		return
	var cname := str(companion.get("name", "同伴"))
	var target := _pick_first_aid_target()
	if target.is_empty():
		_log("[color=#f4a261]目前沒有可急救的傷者（可能已急救過或無人受傷）。[/color]")
		return
	var kind := str(target.get("kind", ""))
	var tref: Dictionary = target.get("ref", {})
	var tname := str(target.get("name", "目標"))
	var injury_min := int(tref.get("last_injury_game_minutes", -999999))
	if tref.has("last_injury_game_minutes") and (maxi(0, game_minutes) - injury_min) > 60:
		_log("[color=#f4a261]%s 距離受傷已超過 1 小時，急救時效已過（需接受醫學治療）。[/color]" % tname)
		return
	var bonus := 0
	var _has_kit := _has_item("first_aid_kit")
	if not _has_kit:
		for _c in companions:
			if _c is Dictionary and (_c as Dictionary).get("items", []).has("first_aid_kit"):
				_has_kit = true
				break
	if _has_kit:
		bonus += 20
	var skill := _companion_skill_value("急救") + bonus
	var roll := _roll_d100()
	var ok := roll <= clampi(skill, 1, 99)
	_log("[color=#90be6d]%s 嘗試急救 %s（優先 HP 損失較多者）[/color]：擲出 %d / 目標 %d → %s" % [cname, tname, roll, clampi(skill,1,99), "成功" if ok else "失敗"])
	_apply_first_aid_to_target(kind, tref, cname, ok)

func _after_player_combat_action() -> void:
	if not bool(combat_state.get("active", false)): return
	_combat_sync_top_level_to_enemy()
	if int(combat_state.get("hp", 0)) <= 0:
		if _combat_advance_to_next_living_enemy():
			_log("[b]下一個敵人上前：%s（HP %d/%d）[/b]" % [str(combat_state.get("name","敵人")), int(combat_state.get("hp",0)), int(combat_state.get("max_hp",0))])
		elif not _combat_living_enemies().is_empty():
			pass
		else:
			_combat_win()
			return
	# 行動結束，交給先攻排程推進到下一位
	_combat_advance_turn()

func _combat_companion_choose_attack_target(aim_head: bool) -> void:
	if not bool(combat_state.get("active", false)): return
	var cname := str(companion.get("name", "同行者"))
	combat_state["target_mode"] = "aim" if aim_head else "attack"
	_clear_choices()
	_log("[color=#f4d35e]%s：已選擇%s。請在地圖上點擊敵人目標（會自動靠近並進行攻擊）。[/color]" % [cname, ("瞄準要害攻擊" if aim_head else "攻擊")])
	_add_choice("取消，回到戰鬥指令", func():
		combat_state["target_mode"] = ""
		_combat_companion_round()
	, false, -1, "", [], Color("#adb5bd"))

func _combat_companion_round() -> void:
	if not bool(combat_state.get("active", false)):
		return
	if _check_end():
		combat_state["active"] = false
		return
	_combat_sync_enemy_to_top_level()
	_combat_ui_refresh()
	if int(combat_state.get("hp", 0)) <= 0:
		if _combat_advance_to_next_living_enemy():
			_log("[b]下一個敵人上前：%s（HP %d/%d）[/b]" % [str(combat_state.get("name","敵人")), int(combat_state.get("hp",0)), int(combat_state.get("max_hp",0))])
		else:
			_combat_win()
			return
	combat_state["player_dodging"] = false
	_clear_choices()
	var cname := str(companion.get("name", "同伴"))
	var w := _get_weapon(str(companion.get("equipped_weapon", companion.get("equipment", {}).get("weapon", "unarmed"))))
	if w.is_empty():
		w = _get_weapon("unarmed")
	var wr := _combat_weapon_reach(w, companion)
	var adist := _combat_ally_distance(companion)
	var p_hp := int(investigator.get("hp", 0))
	var c_hp := int(companion.get("hp", 0))
	var c_max := int(companion.get("max_hp", 0))
	var living: Array = _combat_living_enemies()
	var living_txt := ""
	if int((combat_state.get("enemies", []) as Array).size()) > 1:
		living_txt = "（剩餘敵人 %d）" % living.size()
	_log("[b]第 %d 回合（%s 行動）[/b] - %s HP %d/%d%s　%s HP %d/%d　武器：%s（射程 %d）" % [
		int(combat_state.get("round", 1)),
		cname,
		str(combat_state.get("name","敵人")), int(combat_state.get("hp",0)), int(combat_state.get("max_hp",0)),
		living_txt,
		cname, c_hp, c_max,
		str(w.get("name","徒手")), wr
	])


	if not _companion_can_act():
		_add_choice("%s 無法行動，跳過" % cname, _after_player_combat_action)
		return

	# If protagonist is downed, offer rescue first
	if bool(investigator.get("unconscious", false)) or p_hp <= 0:
		_add_choice("救助調查員（急救/醫學）", func():
			if _companion_try_rescue_protagonist():
				pass
			else:
				_log("%s 嘗試救助，但沒有成功。" % cname)
			_after_player_combat_action()
		, false, -1, "", [], Color("#90be6d"))

	var _atk_skill_c := str(w.get("skill","格鬥(鬥毆)"))
	var _atk_val_c := clampi(_companion_skill_value_from_data(companion, _atk_skill_c), 1, 99)
	_add_choice("攻擊（%s / %s 檢定%d%%）→ 點擊敵人" % [str(w.get("name","徒手")), _atk_skill_c, _atk_val_c], func():
		_combat_companion_choose_attack_target(false)
	)
	_add_choice("瞄準要害攻擊（%s / %s 檢定%d%%）→ 點擊敵人" % [str(w.get("name","徒手")), _atk_skill_c, clampi(_atk_val_c - 20, 1, 99)], func():
		_combat_companion_choose_attack_target(true)
	)
	_add_choice("閃避（預備）", func():
		combat_state["companion_dodging"] = true
		combat_state["companion_dodging_id"] = str(companion.get("id", ""))
		_log("%s 專注觀察敵人動作，準備閃避。" % cname)
		_after_player_combat_action()
	, false, -1, "", [], Color("#6c8ebf"))
	# 讓有需要時可嘗試急救（低技能也可嘗試，成功率較低）
	_add_choice("急救（優先治療 HP 損失最多者）", func():
		_companion_do_first_aid()
		_after_player_combat_action()
	, false, -1, "", [], Color("#90be6d"))
	_add_choice("跳過行動", func():
		_log("%s 選擇觀察局勢，暫不行動。" % cname)
		_after_player_combat_action()
	, false, -1, "", [], Color("#adb5bd"))

func _combat_success_level(roll: int, target: int) -> int:
	# 4=critical, 3=extreme, 2=hard, 1=regular, 0=fail, -1=fumble
	if roll == 1:
		return 4
	if roll == 100:
		return -1
	if roll <= maxi(1, int(target / 5)):
		return 3
	if roll <= maxi(1, int(target / 2)):
		return 2
	if roll <= target:
		return 1
	return 0

func _combat_success_level_name(level: int) -> String:
	match level:
		4: return "大成功"
		3: return "極限成功"
		2: return "困難成功"
		1: return "普通成功"
		-1: return "大失敗"
		_: return "失敗"

func _roll_d100_with_penalty(penalty_dice: int = 0) -> int:
	if penalty_dice <= 0:
		return _roll_d100()
	var units := rng.randi_range(0, 9)
	var tens_rolls: Array[int] = []
	for i in range(1 + penalty_dice):
		tens_rolls.append(rng.randi_range(0, 9))
	# penalty: take worse (higher) tens
	var chosen_tens := tens_rolls[0]
	for t in tens_rolls:
		if t > chosen_tens:
			chosen_tens = t
	var roll := chosen_tens * 10 + units
	if roll == 0:
		roll = 100
	return roll

func _roll_d100_with_bonus_dice(bonus_dice: int = 1) -> int:
	if bonus_dice <= 0:
		return _roll_d100()
	var units := rng.randi_range(0, 9)
	var tens_rolls: Array[int] = []
	for i in range(1 + bonus_dice):
		tens_rolls.append(rng.randi_range(0, 9))
	# bonus: take better (lower) tens
	var chosen_tens := tens_rolls[0]
	for t in tens_rolls:
		if t < chosen_tens:
			chosen_tens = t
	var roll := chosen_tens * 10 + units
	if roll == 0:
		roll = 100
	return roll

func _combat_reaction_penalty_dice() -> int:
	var used := int(combat_state.get("reactions_used_this_round", 0))
	return 1 if used >= 1 else 0

func _combat_mark_reaction_used() -> void:
	combat_state["reactions_used_this_round"] = int(combat_state.get("reactions_used_this_round", 0)) + 1

func _combat_roll_skill_level(skill_or_attr: String, penalty_dice: int = 0) -> Dictionary:
	var target := clampi(_skill_value(skill_or_attr), 1, 99)
	var roll := _roll_d100_with_penalty(penalty_dice)
	var level := _combat_success_level(roll, target)
	return {"roll": roll, "target": target, "level": level, "name": _combat_success_level_name(level)}

func _combat_enemy_attack_is_ranged(atk: Dictionary) -> bool:
	if bool(atk.get("ranged", false)):
		return true
	if atk.has("base_range") or atk.has("range"):
		return true
	var cat := str(atk.get("category", "")).to_lower()
	if cat in ["firearm", "ranged", "gun"]:
		return true
	var skill := str(atk.get("skill_name", atk.get("skill_type", "")))
	if skill.begins_with("槍械"):
		return true
	var dtype := str(atk.get("damage_type", "")).to_lower()
	if dtype in ["bullet", "ranged", "gun"]:
		return true
	var aname := str(atk.get("name", "")).to_lower()
	for k in ["槍", "射擊", "步槍", "手槍", "衝鋒", "弓", "bullet", "gun", "rifle", "pistol", "shotgun"]:
		if aname.find(k.to_lower()) != -1:
			return true
	return false

func _combat_enemy_turn() -> void:
	if not bool(combat_state.get("active", false)): return
	if bool(combat_state.get("awaiting_reaction", false)): return
	if _check_end():
		combat_state["active"] = false
		return
	_combat_sync_enemy_to_top_level()
	var cname := str(combat_state.get("name", "敵人"))
	var stunned := int(combat_state.get("enemy_stunned", 0))
	if stunned > 0:
		combat_state["enemy_stunned"] = stunned - 1
		_combat_sync_top_level_to_enemy()
		_log("[color=#90be6d]%s 眩暈/受創，無法行動，本回合跳過。[/color]" % cname)
		_combat_ui_refresh()
		return
	var eidx := int(combat_state.get("enemy_index", 0))
	var ekey := "enemy:%d" % eidx
	# reset move for this enemy turn (2D)
	var move_max := float(_combat_actor_move_max(ekey))
	if _combat_actor_move_left(ekey) <= 0.01:
		_combat_set_actor_move_left(ekey, move_max)
	var attacks: Array = combat_state.get("attacks", [])
	if attacks.is_empty():
		attacks = [{"name":"攻擊","skill":40,"damage":"1d4","desc":"攻擊"}]
	var atk: Dictionary = attacks[rng.randi_range(0, attacks.size()-1)]
	var atk_name := str(atk.get("name", "攻擊"))
	var atk_skill_name := str(atk.get("skill_name", atk.get("skill_type", "")))
	var atk_cat := str(atk.get("category", ""))
	var is_ranged_atk := false
	var atk_range := 2.0
	if atk.has("base_range") or atk.has("range") or atk_cat in ["firearm", "ranged", "gun"] or str(atk.get("skill", "")).begins_with("射擊") or atk_skill_name.begins_with("射擊"):
		is_ranged_atk = true
		var rr := str(atk.get("base_range", atk.get("range", "10 碼"))).strip_edges()
		atk_range = maxf(1.0, _combat_weapon_range_yards_simple({"base_range": rr, "category":"firearm", "name": atk_name}, combat_state))
	else:
		var rr2 := str(atk.get("base_range", atk.get("range", "接觸"))).strip_edges()
		var r2 := rr2
		if r2 == "接觸" or r2 == "":
			atk_range = 2.0
		else:
			atk_range = maxf(2.0, _combat_weapon_range_yards_simple({"base_range": rr2, "category":"melee", "name": atk_name}, combat_state))
	# pick nearest living target (player or companion)
	var target_keys: Array = ["player"]
	for c0 in _combat_party_for_distance():
		if c0 is Dictionary:
			var cid := str((c0 as Dictionary).get("id", ""))
			if cid != "":
				target_keys.append("ally:" + cid)
	var best_key := ""
	var best_dist := 99999.0
	var epos := _combat_unit_pos(ekey)
	for tk in target_keys:
		if not _combat_unit_key_alive(str(tk)):
			continue
		var tp := _combat_unit_pos(str(tk))
		if tp.x < 0 or epos.x < 0:
			continue
		var d := epos.distance_to(tp)
		if d < best_dist:
			best_dist = d
			best_key = str(tk)
	if best_key == "":
		_combat_ui_refresh()
		return
	var tpos := _combat_unit_pos(best_key)
	var tinfo := _combat_unit_info(best_key)
	var tname := str(tinfo.get("name", "目標"))
	var gap := epos.distance_to(tpos)
	if gap > atk_range + 0.05:
		var move_left := _combat_actor_move_left(ekey)
		if move_left > 0.01 and epos.x >= 0 and tpos.x >= 0:
			var need := maxf(0.0, gap - atk_range)
			var step: float = minf(move_left, need)
			if step > 0.01:
				var dir := (tpos - epos).normalized()
				var dest := _combat_clamp_to_field(epos + dir * step)
				var moved := false
				if _combat_pos_blocked(dest, ekey):
					for ang in [0.4,-0.4,0.8,-0.8,1.2,-1.2,1.8,-1.8]:
						var cand := _combat_clamp_to_field(epos + dir.rotated(ang) * step)
						if not _combat_pos_blocked(cand, ekey):
							dest = cand; moved = true; break
					if not moved:
						for frac in [0.75,0.5,0.25]:
							var cand2 := _combat_clamp_to_field(epos + dir * step * frac)
							if not _combat_pos_blocked(cand2, ekey):
								dest = cand2; step = step * frac; moved = true; break
					if not moved:
						_log("[color=#adb5bd]%s 想接近 %s，但路線被阻擋。[/color]" % [cname, tname])
				else:
					moved = true
				if moved:
					_combat_set_unit_pos(ekey, dest)
					_combat_set_actor_move_left(ekey, move_left - step)
					epos = dest
					gap = epos.distance_to(tpos)
					_log("[color=#f4a261]%s 向 %s 逼近[/color]（%s，射程 %.0f 碼）移動 %.1f 碼，距離 %.1f 碼。" % [cname, tname, atk_name, atk_range, step, gap])
		if gap > atk_range + 0.05:
			_log("[color=#adb5bd]%s 試圖接近%s但仍在射程外（距離 %.1f / 射程 %.0f）。[/color]" % [cname, tname, gap, atk_range])
			_combat_sync_top_level_to_enemy()
			_combat_ui_refresh()
			return
	# Attack target (only player gets reaction flow for now; companions take direct damage)
	var atk_skill := int(atk.get("skill", 40))
	var roll := _roll_d100()
	var surprise_head := bool(atk.get("surprise_head", false)) or bool(combat_state.get("enemy_surprise_head", false))
	var aimed_head := bool(atk.get("aim_head", false))
	var atk_level := _combat_success_level(roll, atk_skill)
	if surprise_head and atk_level <= 0:
		atk_level = 1
	var extreme_hit := atk_level >= 3
	var hit_loc := "head" if (aimed_head or extreme_hit) else "body"
	var hit_text := _combat_success_level_name(atk_level)
	_log("[color=#f4a261]%s 對 %s 使用%s[/color]：擲骰 %d / 目標 %d → %s" % [cname, tname, atk_name, roll, atk_skill, hit_text])
	if atk_level <= 0:
		_combat_sync_top_level_to_enemy()
		_combat_ui_refresh()
		return
	var dmg_expr := str(atk.get("damage", "1d4"))
	var dmg := _combat_roll_damage(dmg_expr)
	if extreme_hit:
		dmg += _combat_roll_damage(dmg_expr)
		_log("[color=#f4a261]極限命中：造成額外傷害。[/color]")
	if surprise_head:
		_log("[color=#f4a261]目標猝不及防（突襲）。[/color]")
	var dtype := str(atk.get("damage_type", "physical"))
	if dtype == "physical":
		var aname := atk_name.to_lower()
		if aname.find("槍") != -1 or aname.find("射擊") != -1 or aname.find("子彈") != -1 or aname.find("bullet") != -1:
			dtype = "bullet"
	var pending := {
		"attacker_name": cname,
		"attack_name": atk_name,
		"damage": dmg,
		"damage_type": dtype,
		"hit_loc": hit_loc,
		"is_ranged": _combat_enemy_attack_is_ranged(atk),
		"enemy_index": eidx,
		"attacker_level": atk_level,
		"attacker_roll": roll,
		"attacker_target": atk_skill,
		"target_key": best_key
	}
	if best_key == "player":
		var can_react := (not bool(investigator.get("unconscious", false))) and int(investigator.get("hp", 0)) > 0
		if not can_react:
			_combat_resolve_enemy_attack(pending, "none", false)
			return
		combat_state["pending_enemy_attack"] = pending
		combat_state["awaiting_reaction"] = true
		_combat_prompt_enemy_attack_reaction(pending)
		return
	# Companion target: apply damage directly (simple)
	var cd := _get_companion_by_id(best_key.trim_prefix("ally:"))
	if cd.is_empty():
		_combat_ui_refresh()
		return
	var armor := int(cd.get("armor", 0))
	var final_dmg := maxi(1, dmg - armor)
	cd["hp"] = maxi(0, int(cd.get("hp", 0)) - final_dmg)
	_log("[color=#f4a261]%s 對 %s 造成 %d 傷害（護甲減免 %d，HP %d/%d）。[/color]" % [cname, tname, final_dmg, armor, int(cd.get("hp",0)), int(cd.get("max_hp",1))])
	if int(cd.get("hp", 0)) <= 0:
		_log("[color=#ff6b6b]%s 倒下了。[/color]" % tname)
	_combat_sync_top_level_to_enemy()
	_combat_ui_refresh()
	return

func _combat_prompt_enemy_attack_reaction(pending: Dictionary) -> void:
	_clear_choices()
	var cname := str(pending.get("attacker_name","敵人"))
	var atk_name := str(pending.get("attack_name","攻擊"))
	var is_ranged := bool(pending.get("is_ranged", false))
	var atk_level := int(pending.get("attacker_level", 1))
	var atk_level_name := _combat_success_level_name(atk_level)
	var penalty := _combat_reaction_penalty_dice()
	_log("[b]受到攻擊：%s 的 %s[/b]（攻擊方：%s；傷害 %d，部位 %s）" % [cname, atk_name, atk_level_name, int(pending.get("damage",0)), str(pending.get("hit_loc","body"))])
	if penalty > 0:
		_log("[color=#f4a261]你本回合已做過一次反應：本次閃避/反擊獲得 1 顆懲罰骰。[/color]")
	_add_choice("閃避（對抗；平手你成功）", func(): _combat_reaction_dodge(), false, -1, "閃避")
	if not is_ranged:
		_add_choice("反擊（對抗；平手攻擊方成功）", func(): _combat_reaction_counter(), false, -1, "", [], Color("#d4a017"))
	else:
		_log("[color=#adb5bd]遠程攻擊：無法反擊（可嘗試閃避/承受）。[/color]")
	_add_choice("不反應（承受傷害）", func(): _combat_reaction_none(), false, -1, "", [], Color("#777777"))

func _combat_reaction_none() -> void:
	var pending: Dictionary = combat_state.get("pending_enemy_attack", {})
	combat_state["awaiting_reaction"] = false
	combat_state.erase("pending_enemy_attack")
	_combat_resolve_enemy_attack(pending, "none")

func _combat_reaction_dodge() -> void:
	var pending: Dictionary = combat_state.get("pending_enemy_attack", {})
	var penalty := _combat_reaction_penalty_dice()
	_combat_mark_reaction_used()
	var dr := _combat_roll_skill_level("閃避", penalty)
	var dlevel := int(dr.get("level", 0))
	var alevel := int(pending.get("attacker_level", 1))
	_log("[color=#8ecae6]閃避檢定[/color]：擲出 %d / 目標 %d → %s（對抗攻擊方 %s）" % [int(dr.get("roll",0)), int(dr.get("target",0)), str(dr.get("name","失敗")), _combat_success_level_name(alevel)])
	# Dodge: tie => defender wins
	if dlevel > 0 and dlevel >= alevel:
		_log("你成功閃開了%s的%s！" % [str(pending.get("attacker_name","敵人")), str(pending.get("attack_name","攻擊"))])
		combat_state["awaiting_reaction"] = false
		combat_state.erase("pending_enemy_attack")
		_combat_finish_enemy_attack_after_reaction()
		return
	if dlevel <= 0 and alevel <= 0:
		_log("雙方皆失敗，攻擊揮空。")
		combat_state["awaiting_reaction"] = false
		combat_state.erase("pending_enemy_attack")
		_combat_finish_enemy_attack_after_reaction()
		return
	_log("你閃避失敗，攻擊命中！")
	combat_state["awaiting_reaction"] = false
	combat_state.erase("pending_enemy_attack")
	_combat_resolve_enemy_attack(pending, "none")

func _combat_reaction_counter() -> void:
	var pending: Dictionary = combat_state.get("pending_enemy_attack", {})
	if bool(pending.get("is_ranged", false)):
		_log("[color=#f4a261]遠程攻擊無法反擊。[/color]")
		_combat_reaction_none()
		return
	var w := _equipped_weapon()
	var wsk := str(w.get("skill", "格鬥(鬥毆)"))
	if wsk.begins_with("射擊"):
		wsk = "格鬥(鬥毆)"
	var penalty := _combat_reaction_penalty_dice()
	_combat_mark_reaction_used()
	var cr := _combat_roll_skill_level(wsk, penalty)
	var clevel := int(cr.get("level", 0))
	var alevel := int(pending.get("attacker_level", 1))
	_log("[color=#8ecae6]反擊檢定（%s）[/color]：擲出 %d / 目標 %d → %s（對抗攻擊方 %s）" % [wsk, int(cr.get("roll",0)), int(cr.get("target",0)), str(cr.get("name","失敗")), _combat_success_level_name(alevel)])

	# Fight back: tie => attacker wins. Defender must exceed attacker.
	if clevel > 0 and alevel <= 0:
		# both fail? shouldn't happen since attacker already hit, but keep safe
		_log("雙方皆失敗，無事發生。")
		combat_state["awaiting_reaction"] = false
		combat_state.erase("pending_enemy_attack")
		_combat_finish_enemy_attack_after_reaction()
		return
	if clevel > alevel:
		var dmg := _roll_damage_expr(str(w.get("damage", "1D3+DB")))
		var eidx := int(pending.get("enemy_index", combat_state.get("enemy_index", 0)))
		var enemies: Array = combat_state.get("enemies", [])
		if eidx >= 0 and eidx < enemies.size():
			var e: Dictionary = enemies[eidx]
			var armor := int(e.get("armor", 0))
			var dealt := maxi(1, dmg - armor)
			e["hp"] = int(e.get("hp", 0)) - dealt
			enemies[eidx] = e
			combat_state["enemies"] = enemies
			if eidx == int(combat_state.get("enemy_index", 0)):
				combat_state["hp"] = int(e.get("hp", 0))
			_log("[color=#90be6d]你反擊成功！免去本次傷害，並對%s造成 %d 點傷害。[/color]" % [str(pending.get("attacker_name","敵人")), dealt])
		else:
			_log("[color=#90be6d]你反擊成功！免去本次傷害。[/color]")
		combat_state["awaiting_reaction"] = false
		combat_state.erase("pending_enemy_attack")
		_combat_sync_top_level_to_enemy()
		if int(combat_state.get("hp", 0)) <= 0:
			if _combat_advance_to_next_living_enemy():
				_log("[b]下一個敵人上前：%s（HP %d/%d）[/b]" % [str(combat_state.get("name","敵人")), int(combat_state.get("hp",0)), int(combat_state.get("max_hp",0))])
			elif _combat_living_enemies().is_empty():
				_combat_win()
				return
		_combat_finish_enemy_attack_after_reaction()
		return

	# tie or lower => attacker wins (fight back rule)
	_log("反擊未能勝過攻擊（平手算攻擊方勝），攻擊命中！")
	combat_state["awaiting_reaction"] = false
	combat_state.erase("pending_enemy_attack")
	_combat_resolve_enemy_attack(pending, "none")

func _combat_resolve_enemy_attack(pending: Dictionary, _reaction: String, advance_turn: bool = true) -> void:
	var cname := str(pending.get("attacker_name","敵人"))
	var atk_name := str(pending.get("attack_name","攻擊"))
	var dmg := int(pending.get("damage", 1))
	var dtype := str(pending.get("damage_type", "physical"))
	var hit_loc := str(pending.get("hit_loc", "body"))
	_lose_hp(dmg, "%s的%s" % [cname, atk_name], dtype, hit_loc)
	if _companion_can_act() and rng.randf() < 0.35:
		_companion_lose_hp(rng.randi_range(1, 3), "掩護你時被%s波及" % cname)
	_combat_finish_enemy_attack_after_reaction(advance_turn)

func _combat_finish_enemy_attack_after_reaction(advance_turn: bool = true) -> void:
	if _check_end():
		combat_state["active"] = false
		return
	_combat_sync_top_level_to_enemy()
	# if attacker died from counterattack, sync/advance handled later by scheduler checks
	if advance_turn:
		_combat_advance_turn()

func _combat_advance_round() -> void:
	# 相容舊呼叫：改由先攻排程推進
	_combat_advance_turn()

func _combat_win() -> void:
	_combat_ui_hide()
	var cname := str(combat_state.get("name", "敵人"))
	var mid := str(combat_state.get("monster_id", ""))
	_log("[b]你擊敗了%s！[/b]" % cname)
	if selected_scenario_id == "whispers_fogport_drug" and mid in ["cultist_zealot", "cultist_pursuer", "prophet_marcus"]:
		if not _wf_has_sample():
			_wf_mark_sample()
			_log("[color=#90be6d]你從敵人身上搜出一份蒼白之露藥液樣本。[/color]")
		else:
			_log("[color=#adb5bd]你搜查教團敵人，但沒有發現更多有用的東西。[/color]")
	var next_on_win := bool(combat_state.get("next_event_on_win", true))
	var on_win = combat_state.get("on_win", null)
	var injured := bool(combat_state.get("someone_injured", false))
	var next_callable := Callable()
	if on_win is Callable and (on_win as Callable).is_valid():
		next_callable = on_win
	elif not house_map_state.is_empty():
		next_callable = Callable(self, "_show_house_map")
	elif next_on_win:
		next_callable = Callable(self, "_next_event")
	combat_state["active"] = false
	combat_state.clear()
	if next_callable != null and next_callable.is_valid():
		next_callable.call()
		return
	if not house_map_state.is_empty():
		_show_house_map()
	elif next_on_win:
		_next_event()

func _check_end() -> bool:
	# SAN 歸零 -> 瘋狂
	if int(investigator.get("san", 0)) <= 0:
		_unlock_achievement("first_san_zero_insanity", "SAN 歸零陷入瘋狂")
		if selected_scenario_id == "whispers_fogport_drug" and (int(house_map_state.get("wf_drug_use_count", 0)) >= 3 or bool(investigator.get("wf_dream_marked", false))):
			_wf_trigger_hidden_bad_ending()
			return true
		_end_game(false, "[b]狀況：陷入瘋狂[/b]
你的理智值（SAN）已降至 0。不可名狀的真相撕裂了你的心智，你再也分不清現實與幻覺。這位調查員已無法繼續調查。
[b]結局：永久瘋狂[/b]", "insane")
		return true
	# HP 歸零狀態由瀕死/昏迷規則處理，不在此直接死亡（規則3的直接死亡在 _lose_hp 處理）
	return false

# --- Fog Harbor House Map ---
func _init_fog_house_map() -> void:
	house_map_state = {
		"floor": "1F",
		"current": "entrance_hall",
		"triggered": {}, # landmark_id -> Array of event ids
		"landmarks": _fog_house_landmarks(),
		"escaped": false,
		"needs_center": true,
		"seal_active": true,
		"seal_circle_broken": false,
		"seal_spell_broken": false
	}
	_log("[b][color=#f4a261]你一踏入舊屋便發現不對勁——大門與窗戶都被無形的結界法術封鎖，無法直接離開。你必須找到破除結界的方法。[/color][/b]")

func _fog_house_landmarks() -> Dictionary:
	return {
		# 1F
		"entrance_hall": {
			"name":"玄關大廳", "floor":"1F",
			"desc":"舊屋入口，雨水從門縫滲入，牆上掛著褪色的家族肖像。大門與窗戶被無形結界封鎖，無法直接離開。",
			"neighbors":["living_room","dining_room","stair_1f"],
			"events":[
				{"id":"eh_1","title":"滴水聲","text":"你聽見天花板傳來規律滴水聲，像有人在樓上緩慢走動。","options":[
					{"text":"抬頭細聽來源","result_text":"你專注聆聽，滴水聲讓你心神不寧。","effect":func(): _lose_san(1,"不安的滴水聲")},
					{"text":"穩住呼吸繼續觀察","result_text":"你壓下不安，將注意力拉回眼前。","effect":func():
						var r=_check("POW")
						if r.success:
							_log("你成功穩住心神。")
						else:
							_lose_san(1,"不安的滴水聲")},
					{"text":"不理會聲音","result_text":"你決定不浪費時間，轉身離開聲源。","effect":func(): _log("你刻意忽略了滴水聲。")}
				]},
				{"id":"eh_2","title":"肖像注視","text":"牆上的肖像眼睛似乎隨你移動。你強迫自己移開視線。","options":[
					{"text":"直視肖像","result_text":"你與肖像對視，試圖看穿幻覺。","effect":func():
						var r=_check("POW")
						if not r.success:
							_lose_san(1,"肖像凝視")
						else:
							_log("你穩住心神，沒有被幻覺影響。")},
					{"text":"檢查肖像背後","result_text":"你掀開肖像查看牆面。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							investigator["house_saw_footprints"]=true
							_log("你在畫框後發現灰塵中的指痕，像有人最近碰過。")
						else:
							_log("畫框後只有發霉的牆面。")},
					{"text":"避開視線離開","result_text":"你不去看肖像，快步走開。","effect":func(): _log("你避免了直視肖像。")}
				]},
				{"id":"eh_3","title":"泥濘腳印","text":"地板上有新鮮泥濘腳印，延伸向樓梯方向。","options":[
					{"text":"蹲下仔細檢查","result_text":"你檢查腳印的形狀與泥土。","effect":func(): investigator["house_saw_footprints"]=true; _log("你記下腳印方向，或許能追蹤入侵者。")},
					{"text":"沿腳印方向追蹤","result_text":"你沿著腳印慢慢前進。","effect":func():
						var r=_check("追蹤") if false else _check("偵查")
						if r.success:
							investigator["house_saw_footprints"]=true
							_log("你發現腳印通往樓梯，並注意到一個模糊的泥手印。")
						else:
							_log("腳印在陰影處變得模糊，你失去了線索。")},
					{"text":"不理會腳印","result_text":"你決定不跟著腳印走。","effect":func(): _log("你記住了腳印，但沒有追蹤。")}
				]}
			]
		},
		"living_room": {
			"name":"客廳", "floor":"1F",
			"desc":"破舊沙發與熄滅的壁爐，空氣中有霉味與淡淡煙灰。",
			"neighbors":["entrance_hall","storage_room"],
			"events":[
				{"id":"lr_1","title":"壁爐餘溫","text":"壁爐裡似乎還有微弱餘溫，有人不久前在此停留。","options":[
					{"text":"翻查灰燼","result_text":"你小心翻動灰燼。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("你在灰燼中找到半張燒焦的符咒紙片。")
							investigator["house_found_charm"]=true
						else:
							_log("灰燼中沒有找到有用的東西。")},
					{"text":"感受餘溫判斷時間","result_text":"你用手靠近壁爐感受溫度。","effect":func():
						var r=_check("科學(生物學)") if _skill_value("科學(生物學)")>1 else _check("INT")
						if r.success:
							_log("你判斷火熄滅不超過一小時，有人最近來過。")
						else:
							_log("你無法確定餘溫代表什麼。")},
					{"text":"遠離壁爐","result_text":"你決定不碰壁爐。","effect":func(): _log("你保持距離，繼續觀察客廳。")}
				]},
				{"id":"lr_2","title":"沙發異響","text":"沙發底下傳出窸窣聲，你掀開布套只看到老鼠竄過。","options":[
					{"text":"掀開查看","result_text":"你掀開沙發布套。","effect":func(): _log("虛驚一場，但你的神經更加緊繃。")},
					{"text":"用武器/物品探查","result_text":"你先用手邊物品戳了戳沙發底下。","effect":func():
						var r=_check("DEX")
						if r.success:
							_log("你謹慎探查，確認只是老鼠。")
						else:
							_lose_san(1,"突發驚嚇")},
					{"text":"後退觀察","result_text":"你後退幾步，盯著沙發。","effect":func(): _log("聲音漸漸消失，你沒有冒險靠近。")}
				]},
				{"id":"lr_3","title":"舊相簿","text":"茶几上有一本相簿，最後一頁被撕去。","options":[
					{"text":"仔細翻閱相簿","result_text":"你翻閱相簿尋找線索。","effect":func():
						var r=_check("圖書館使用")
						if r.success:
							investigator["clue_symbol"]=true
							_log("你從殘頁邊角辨認出奇怪符號，獲得線索。")
						else:
							_log("你沒能從相簿中找到有用資訊。")},
					{"text":"檢查撕頁痕跡","result_text":"你檢查撕頁的斷口。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("撕頁很新，像是有人匆忙帶走了最後一頁。")
						else:
							_log("你看不出撕頁有什麼特別。")},
					{"text":"放下相簿","result_text":"你合上相簿，不再深究。","effect":func(): _log("你決定把注意力放在其他地方。")}
				]},
				{"id":"lr_4","title":"壁爐旁的邀請函","text":"你在壁爐旁的地毯縫隙發現一封被壓皺的邀請函，紙角印著陌生的徽記。","options":[
					{"text":"仔細閱讀邀請函","result_text":"你展開邀請函閱讀。","effect":func():
						investigator["house_cult_invitation"] = true
						_log("[color=#90be6d]你獲得線索：教團邀請函。[/color]信中提到『夜梟聚會』與『黑潮之夜』，署名只留下一個扭曲的徽記。")},
					{"text":"檢查徽記與紙張","result_text":"你檢查邀請函的細節。","effect":func():
						var r = _check("偵查")
						if r.success:
							investigator["house_cult_invitation"] = true
							_log("[color=#90be6d]你獲得線索：教團邀請函。[/color]你辨認出徽記與舊屋中其他符文相似，這似乎是神祕教團的聚會邀請。")
						else:
							_log("你看出徽記有些古怪，但沒能看出更多細節。")},
					{"text":"收起邀請函","result_text":"你把邀請函收進口袋。","effect":func():
						investigator["house_cult_invitation"] = true
						_log("[color=#90be6d]你獲得線索：教團邀請函。[/color]你決定稍後再仔細研究。")}
				]}
			]
		},
		"dining_room": {
			"name":"餐廳", "floor":"1F",
			"desc":"長餐桌上擺著蒙塵餐具，彷彿主人突然離席。",
			"neighbors":["entrance_hall","kitchen"],
			"events":[
				{"id":"dr_1","title":"腐敗氣味","text":"餐盤下傳來腐敗氣味，你掀開蓋子看到早已變質的食物。","options":[
					{"text":"忍住噁心檢查","result_text":"你強忍不適檢查餐盤。","effect":func():
						var r=_check("CON")
						if not r.success:
							_lose_san(1,"噁心反胃")
						else:
							_log("你忍住噁心，迅速蓋回盤子。")},
					{"text":"用布遮住口鼻檢查","result_text":"你遮住口鼻後快速查看。","effect":func(): _log("你快速看了一眼，沒有發現有用線索，但也沒受太大影響。")},
					{"text":"立刻離開","result_text":"你立刻蓋回盤子退開。","effect":func(): _log("你避免了進一步接觸。")}
				]},
				{"id":"dr_2","title":"刻痕留言","text":"餐桌邊緣刻著慌亂的字：「不要上二樓」。","options":[
					{"text":"記下留言並警惕","result_text":"你把留言記在心裡。","effect":func(): investigator["house_warned_2f"]=true; _log("警告讓你更加警惕。")},
					{"text":"檢查刻痕新舊","result_text":"你觀察刻痕的深淺與灰塵。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							investigator["house_warned_2f"]=true
							_log("刻痕很新，像是最近有人留下的警告。")
						else:
							_log("你無法判斷刻痕是多久前留下的。")},
					{"text":"不予理會","result_text":"你認為這只是惡作劇。","effect":func(): _log("你沒有把留言當回事。")}
				]},
				{"id":"dr_3","title":"銀匙反光","text":"一支銀匙反射出窗外人影，但你轉頭時窗外空無一人。","options":[
					{"text":"衝到窗邊查看","result_text":"你衝到窗邊往外看。","effect":func(): _lose_san(1,"窗外人影")},
					{"text":"冷靜觀察反光角度","result_text":"你嘗試從反光角度推測影像來源。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("你認為可能是室內物品的反射，但仍感到不安。")
						else:
							_lose_san(1,"窗外人影")},
					{"text":"退到房間中央","result_text":"你退離窗戶，保持警戒。","effect":func(): _log("你沒有看到任何人，但心跳加速。")}
				]}
			]
		},
		"kitchen": {
			"name":"廚房", "floor":"1F",
			"desc":"鍋具散落，水槽裡積著黑水，牆角有通往儲藏間的門。",
			"neighbors":["dining_room","stair_1f"],
			"events":[
				{"id":"kt_1","title":"生鏽刀具","text":"你在抽屜找到一把生鏽小刀，勉強還能用。","options":[
					{"text":"帶走小刀","result_text":"你把小刀收進包裡。","effect":func():
						if not _grant_weapon("small_knife"):
							_log("你已經有同類型的小刀了，這把就留作備用。")},
					{"text":"檢查刀上痕跡","result_text":"你檢查刀刃上的污漬。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("刀刃上有乾涸的深色污漬，你小心將它收好。")
							if not _grant_weapon("small_knife"):
								_log("你已經有同類型的小刀了。")
						else:
							_log("你看不出什麼，只是把刀放回去。")},
					{"text":"不碰刀具","result_text":"你不想碰生鏽的刀具。","effect":func(): _log("你離開抽屜。")}
				]},
				{"id":"kt_2","title":"黑水波動","text":"水槽黑水無風自動，浮起一圈圈漣漪。","options":[
					{"text":"伸手探入黑水","result_text":"你鼓起勇氣伸手探入。","effect":func(): _lose_san(rng.randi_range(1,2),"黑水異象"); _log("冰冷的觸感讓你猛地縮手。")},
					{"text":"用物品攪動觀察","result_text":"你用長柄物攪動黑水。","effect":func():
						var r=_check("POW")
						if r.success:
							_log("水面恢復平靜，你沒有被嚇住。")
						else:
							_lose_san(1,"黑水異象")},
					{"text":"遠離水槽","result_text":"你退離水槽。","effect":func(): _log("你決定不招惹那池黑水。")}
				]},
				{"id":"kt_3","title":"急救箱","text":"櫥櫃裡有一個舊急救箱。","options":[
					{"text":"打開急救箱","result_text":"你打開急救箱翻找。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_heal_hp(2,"找到急救箱")
						else:
							_log("急救箱裡的東西大多已過期無法使用。")},
					{"text":"只拿可用繃帶","result_text":"你快速挑出看起來可用的物品。","effect":func(): _heal_hp(1,"找到繃帶")},
					{"text":"不碰急救箱","result_text":"你關上櫥櫃。","effect":func(): _log("你沒有動急救箱。")}
				]}
			]
		},
		"storage_room": {
			"name":"儲藏間", "floor":"1F",
			"desc":"狹窄陰暗，堆滿木箱與舊布，角落有老鼠咬過的紙箱。地板縫隙透出地下的陰冷氣息。",
			"neighbors":["living_room","stair_1f"],
			"stairs_to":"basement",
			"events":[
				{"id":"sr_1","title":"腐朽木箱","repeat_until":func(): return bool(investigator.get("house_found_seal_circle", false)) or _fog_house_seal_broken(),"text":"你發現一個上鎖木箱，鎖頭已經鬆動。","options":[
					{"text":"用力撬開","result_text":"你試著用力撬開鎖頭。","effect":func():
						var bonus := 20 if _has_item("crowbar") else 0
						if bonus > 0:
							_log("你使用撬棍輔助施力。")
						var r=_check("STR", bonus)
						if r.success:
							investigator["house_found_seal_circle"] = true
							_log("你撬開鎖頭，裡面有一張畫著結界符文的破紙。你意識到地下室可能藏著封鎖舊屋的魔法陣或破除方法。")
							_maybe_grant_random_weapon(0.4)
							_maybe_grant_random_armor(0.25)
							_maybe_grant_random_gear(0.3)
						else:
							_log("你沒能打開木箱。")},
					{"text":"尋找工具撬開","result_text":"你在周圍尋找合適工具。","effect":func():
						var bonus := 20 if _has_item("lockpick_set") else (10 if _has_item("crowbar") else 0)
						if bonus > 0:
							_log("你使用隨身工具輔助開鎖。")
						var r=_check("DEX", bonus)
						if r.success:
							investigator["house_found_seal_circle"] = true
							_log("你撬開鎖頭，裡面有一張畫著結界符文的破紙。你意識到地下室可能藏著封鎖舊屋的魔法陣或破除方法。")
						else:
							_log("你沒找到合適工具。")},
					{"text":"放棄木箱","result_text":"你決定不浪費時間。","effect":func(): _log("你留下了木箱。")}
				]},
				{"id":"sr_2","title":"倒塌雜物","text":"你搬動雜物時一疊箱子倒下。","options":[
					{"text":"迅速閃避","result_text":"你試著躲開倒下的箱子。","effect":func():
						var r=_check("DEX")
						if not r.success:
							_lose_hp(1,"被雜物砸傷")
						else:
							_log("你靈巧閃開，沒有受傷。")},
					{"text":"用手擋住","result_text":"你抬手擋住落下的箱子。","effect":func():
						var r=_check("STR")
						if r.success:
							_log("你頂住了箱子，避免受傷。")
						else:
							_lose_hp(1,"被雜物砸傷")},
					{"text":"往後跳開","result_text":"你直接往後跳。","effect":func():
						if rng.randf() < 0.5:
							_log("你跳開了，但摔得有點狼狽。")
						else:
							_lose_hp(1,"被雜物擦傷")}
				]},
				{"id":"sr_3","title":"舊燈籠","text":"你找到一盞還能用的舊燈籠。","options":[
					{"text":"點亮燈籠","result_text":"你點亮了燈籠。","effect":func():
						investigator["house_has_lantern"] = true
						if not _grant_gear("lantern"):
							_log("你點亮燈籠，視野清楚了些。")},
					{"text":"檢查燈籠後再帶走","result_text":"你先確認燈籠是否安全。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							investigator["house_has_lantern"] = true
							if not _grant_gear("lantern"):
								_log("燈籠狀況良好，你帶著它上路。")
						else:
							_log("燈籠有點漏油，你決定不帶。")},
					{"text":"不拿燈籠","result_text":"你把燈籠留在原地。","effect":func(): _log("你沒有帶走燈籠。")}
				]},
				{"id":"sr_4","title":"陰影中的屍鬼","text":"你在雜物堆後聽到濕黏的咀嚼聲。一隻蒼白的屍鬼正伏在陰影中啃咬腐物，尚未察覺你。","options":[
					{"text":"潛行繞過（潛行）","result_text":"你壓低身形，試著不發出聲音繞過屍鬼。","effect":func():
						var r=_check("潛行")
						if r.success:
							_log("你屏住呼吸，悄無聲息地繞過屍鬼。牠仍埋頭啃咬，沒有發現你。")
						else:
							_lose_san(1, "被屍鬼發現")
							_start_combat("grave_ghoul", "你踩到碎木發出聲響！屍鬼猛然抬頭，發出嘶啞低吼撲向你！", true, false, true)},
					{"text":"躲在雜物後觀察（偵查）","result_text":"你躲到雜物後，觀察屍鬼的動向。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你藉助放大鏡觀察陰影中的細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("你觀察到屍鬼行動遲緩，趁牠轉身時安靜離開，沒有驚動牠。")
						else:
							_log("你觀察太久，被屍鬼察覺氣味！")
							_lose_san(1, "被屍鬼發現")
							_start_combat("grave_ghoul", "屍鬼嗅到活人氣息，猛然撲來！", true, false, true)},
					{"text":"先發制人攻擊","result_text":"你決定不冒險躲藏，直接出手。","effect":func():
						_lose_san(1, "直面屍鬼")
						_start_combat("grave_ghoul", "你從陰影中衝出，屍鬼發出刺耳嘶叫迎向你！", true, false, true)}
				]}
			]
		},
		"basement": {
			"name":"地下室", "needs_light": true, "floor":"B1",
			"desc":"潮濕陰冷的地下室，石牆滲水，空氣中瀰漫著霉味與微弱的硫磺氣息。牆角畫著可疑的符文痕跡。",
			"neighbors":[],
			"stairs_to":"storage_room",
			"events":[
				{"id":"bs_1","title":"破除結界的魔法書","repeat_until":"house_break_seal_book","text":"你在一個覆滿灰塵的木架上找到一本古老魔法書，書頁記載著破除封鎖結界的儀式與咒文。","options":[
					{"text":"仔細研讀魔法書","result_text":"你翻閱魔法書，努力理解其中內容。","effect":func():
						investigator["house_break_seal_book"] = true
						var r = _check("神祕學見聞")
						if r.success:
							_log("你理解了破除結界的施法方法。現在你可以嘗試自行施法破除結界。")
						else:
							_log("你記下了咒文與儀式步驟，雖然不完全理解，但已足以嘗試施法破除結界。")},
					{"text":"快速抄下關鍵咒文","result_text":"你匆匆抄下關鍵段落。","effect":func():
						investigator["house_break_seal_book"] = true
						_log("你抄下破除結界的關鍵咒文。現在你可以嘗試自行施法破除結界。")},
					{"text":"先檢查魔法書是否安全","result_text":"你小心檢查魔法書。","effect":func():
						var r = _check("偵查")
						if r.success:
							investigator["house_break_seal_book"] = true
							_log("魔法書沒有明顯陷阱。你確認其中記載了破除結界的方法。")
						else:
							_lose_san(1, "魔法書中的異象")
							investigator["house_break_seal_book"] = true
							_log("你在翻閱時看到令人不安的幻象，但仍掌握了破除結界的咒文。")}
				]},
				{"id":"bs_2","title":"封鎖舊屋的魔法陣","repeat_until":func(): return _fog_house_seal_broken(),"text":"地下室中央地面畫著一個殘破但仍在運作的魔法陣，散發微弱光芒。你感覺它與整棟舊屋的結界相連。","options":[
					{"text":"唸誦簡易咒語破壞魔法陣","result_text":"你準備唸出破陣咒語。","effect":func():
						investigator["house_found_seal_circle"] = true
						if _fog_house_seal_broken():
							_log("結界已經被破除了。")
						elif not bool(investigator.get("house_has_circle_incantation", false)):
							_log("[color=#f4a261]你還沒有破壞魔法陣的簡易咒語。也許可以在二樓書房找到。[/color]")
						else:
							_log("你照著書房找到的簡易咒語唸出破陣之詞。")
							_lose_san(1, "唸誦破陣咒語的精神衝擊")
							if not _check_end():
								house_map_state["seal_circle_broken"] = true
								house_map_state["seal_active"] = false
								_log("[b][color=#90be6d]簡易咒語生效，魔法陣符文逐一熄滅！封鎖大門與窗戶的結界隨之崩解。你現在可以離開舊屋。[/color][/b]")},
					{"text":"先調查魔法陣結構","result_text":"你仔細觀察魔法陣。","effect":func():
						investigator["house_found_seal_circle"] = true
						var r = _check("偵查")
						if r.success:
							_log("你看出魔法陣的關鍵節點，已標記魔法陣位置。若有簡易咒語，可直接唸誦破陣。")
						else:
							_log("你確認這個魔法陣與封鎖舊屋的結界有關，但結構複雜。")},
					{"text":"暫時不碰魔法陣","result_text":"你決定先不碰它。","effect":func():
						investigator["house_found_seal_circle"] = true
						_log("你記下魔法陣的位置，暫時不冒險觸碰。")}
				]},
				{"id":"bs_3","title":"地下室低語","repeat_until":func(): return bool(investigator.get("house_seal_clue", false)) or _fog_house_seal_broken(),"text":"地下室深處傳來低語聲，像是有人在牆後念誦咒文。","options":[
					{"text":"屏住呼吸聆聽","result_text":"你專注聆聽低語。","effect":func():
						var r = _check("聆聽")
						if r.success:
							investigator["house_seal_clue"] = true
							_log("你聽出低語中反覆出現破除與封鎖的詞句，對結界有了更多理解。")
						else:
							_lose_san(1, "地下室低語")},
					{"text":"以意志抵抗低語","result_text":"你穩住心神。","effect":func():
						var r = _check("POW")
						if r.success:
							_log("你抵抗了低語的影響。")
						else:
							_lose_san(1, "地下室低語")},
					{"text":"立刻離開此處","result_text":"你後退遠離聲源。","effect":func(): _log("你暫時遠離低語，心跳仍然很快。")}
				]},
				{"id":"bs_4","title":"刻有徽記的聖物","text":"你在魔法陣旁的碎石堆中發現一枚刻有扭曲徽記的金屬聖物，徽記與舊屋其他符文風格相近。","options":[
					{"text":"拿起聖物仔細查看","result_text":"你拿起聖物觀察徽記。","effect":func():
						investigator["house_cult_relic"] = true
						_log("[color=#90be6d]你獲得線索：教團聖物印記。[/color]聖物背面刻著細小符號，像是教團成員的身份印記。")},
					{"text":"比對魔法陣符文","result_text":"你將聖物徽記與魔法陣符文比對。","effect":func():
						var r = _check("神祕學見聞")
						if r.success:
							investigator["house_cult_relic"] = true
							investigator["house_found_seal_circle"] = true
							_log("[color=#90be6d]你獲得線索：教團聖物印記。[/color]你確認徽記與結界符文出自同一套儀式系統，這是神祕教團留下的聖物。")
						else:
							investigator["house_cult_relic"] = true
							_log("[color=#90be6d]你獲得線索：教團聖物印記。[/color]你暫時無法完全解讀，但能確定它與教團儀式有關。")},
					{"text":"先收好聖物","result_text":"你把聖物收進包裡。","effect":func():
						investigator["house_cult_relic"] = true
						_log("[color=#90be6d]你獲得線索：教團聖物印記。[/color]你決定帶走這枚聖物作為證據。")}
				]}
			]
		},
		"stair_1f": {
			"name":"一樓樓梯間", "floor":"1F",
			"desc":"吱嘎作響的木樓梯通往二樓，欄杆上有抓痕。",
			"neighbors":["entrance_hall","storage_room","kitchen"],
			"stairs_to":"stair_2f",
			"events":[
				{"id":"s1_1","title":"樓上腳步","text":"樓梯上方傳來緩慢腳步聲，但你抬頭看不到人。","options":[
					{"text":"屏息聆聽","result_text":"你屏住呼吸聆聽。","effect":func(): _lose_san(1,"看不見的腳步聲")},
					{"text":"大聲喝問","result_text":"你對樓上喊話。","effect":func():
						_log("沒有回應，腳步聲卻停了。")
						_lose_san(1,"詭異沉默")},
					{"text":"壓低身形觀察","result_text":"你躲在陰影處觀察樓梯。","effect":func():
						var r=_check("潛行")
						if r.success:
							_log("你沒有驚動任何東西，腳步聲漸漸遠去。")
						else:
							_lose_san(1,"看不見的腳步聲")}
				]},
				{"id":"s1_2","title":"抓痕","text":"欄杆抓痕很新，像是有人慌亂逃下樓。","options":[
					{"text":"仔細檢查抓痕","result_text":"你靠近檢查抓痕。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("抓痕中夾著灰色皮屑，令人不安。")
							investigator["tr_knows_ghoul"]=true
						else:
							_log("你沒有從抓痕中發現更多線索。")},
					{"text":"觸摸抓痕判斷材質","result_text":"你小心觸摸抓痕邊緣。","effect":func():
						_lose_san(1,"不祥觸感")
						_log("木屑與某種黏膩感讓你不寒而慄。")},
					{"text":"不碰抓痕","result_text":"你只記錄下位置。","effect":func(): _log("你決定不碰這些抓痕。")}
				]},
				{"id":"s1_3","title":"鬆動踏板","text":"你踩到鬆動踏板差點摔倒。","options":[
					{"text":"穩住身體（DEX）","result_text":"你試著穩住身體。","effect":func():
						var r=_check("DEX")
						if not r.success:
							_lose_hp(1,"樓梯摔傷")
						else:
							_log("你穩住身體，繼續前進。")},
					{"text":"抓住欄杆（STR）","result_text":"你伸手抓住欄杆。","effect":func():
						var r=_check("STR")
						if r.success:
							_log("你抓住欄杆，避免摔倒。")
						else:
							_lose_hp(1,"樓梯摔傷")},
					{"text":"慢慢後退","result_text":"你小心後退。","effect":func(): _log("你退回安全的位置。")}
				]}
			]
		},
		# 2F
		"stair_2f": {
			"name":"二樓樓梯間", "floor":"2F",
			"desc":"二樓走廊昏暗，風從破窗灌入，牆紙剝落。",
			"neighbors":["bedroom","upper_corridor","master_bedroom"],
			"stairs_to":"stair_1f",
			"events":[
				{"id":"s2_1","title":"冷風","text":"一陣冷風貼著脖頸吹過，你起了一身雞皮疙瘩。","options":[
					{"text":"查看風的來源","result_text":"你尋找冷風吹來的方向。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("你發現破窗外的風勢異常，但沒有其他異狀。")
						else:
							_log("你找不到明確來源，只覺得更冷了。")},
					{"text":"拉緊衣物穩住心神","result_text":"你穩住自己。","effect":func():
						var r=_check("POW")
						if r.success:
							_log("你穩住心神。")
						else:
							_lose_san(1,"不安寒意")},
					{"text":"快步離開","result_text":"你不想在這裡久留。","effect":func(): _log("你快步離開樓梯間。")}
				]},
				{"id":"s2_2","title":"牆後低語","text":"牆紙後面傳來細小低語聲。","options":[
					{"text":"貼牆聆聽","result_text":"你把耳朵貼近牆面。","effect":func():
						var r=_check("聆聽")
						if r.success:
							_log("你聽出幾個音節像是在呼喚某個名字。")
							investigator["house_heard_name"]=true
						else:
							_lose_san(1,"牆後低語")},
					{"text":"敲擊牆面試探","result_text":"你輕輕敲了敲牆面。","effect":func():
						_lose_san(1,"牆後回應")
						_log("牆內傳來回應般的敲擊聲。")},
					{"text":"遠離牆壁","result_text":"你立刻遠離牆面。","effect":func(): _log("你決定不去理會低語。")}
				]},
				{"id":"s2_3","title":"破窗外影","text":"破窗外閃過一道灰白身影。","options":[
					{"text":"探頭查看","result_text":"你小心探頭往外看。","effect":func(): _lose_san(1,"窗外灰影")},
					{"text":"躲到牆邊觀察","result_text":"你躲在牆邊偷偷觀察。","effect":func():
						var r=_check("潛行")
						if r.success:
							_log("你沒有看到更多東西，但至少沒有暴露自己。")
						else:
							_lose_san(1,"窗外灰影")},
					{"text":"拉開距離","result_text":"你遠離窗戶。","effect":func(): _log("你不想知道那是什麼。")}
				]}
			]
		},
		"upper_corridor": {
			"name":"二樓走廊", "needs_light": true, "floor":"2F",
			"desc":"長廊兩側是房門，地毯有拖行痕跡通往書房。",
			"neighbors":["stair_2f","bathroom"],
			"events":[
				{"id":"uc_1","title":"長廊刮痕","text":"地板拖痕顯示曾有人被拖過，痕跡延伸到主臥室門前。","options":[
					{"text":"檢查拖痕","result_text":"你蹲下檢查拖痕。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							investigator["house_knows_drag"]=true
							_log("你確認拖痕是新的。")
						else:
							_log("你無法判斷拖痕的新舊。")},
					{"text":"沿拖痕尋找","result_text":"你沿著拖痕前進。","effect":func(): investigator["house_knows_drag"]=true; _log("你跟著拖痕走到主臥室門前，心中不安。")},
					{"text":"用粉筆/膠帶做記號","result_text":"你在走廊做下標記。","effect":func():
						if _has_item("chalk_tape"):
							investigator["house_marked_corridor"]=true
							_log("你用粉筆/膠帶在轉角與門框做了記號，方便辨認路線與異常變化。")
						else:
							_log("你沒有粉筆或膠帶可用，只能記在腦中。")},
					{"text":"避開拖痕","result_text":"你繞開拖痕。","effect":func(): _log("你不想碰這些痕跡。")}
				]},
				{"id":"uc_2","title":"搖晃吊燈","text":"走廊吊燈突然搖晃，發出刺耳金屬聲。","options":[
					{"text":"抬頭檢查吊燈","result_text":"你抬頭查看吊燈。","effect":func(): _lose_san(1,"吊燈異響")},
					{"text":"快速通過走廊","result_text":"你加快腳步通過。","effect":func():
						var r=_check("DEX")
						if r.success:
							_log("你迅速通過，沒有發生意外。")
						else:
							_lose_hp(1,"被掉落碎屑劃傷")},
					{"text":"貼牆等待","result_text":"你貼著牆等待吊燈停下。","effect":func(): _log("吊燈終於停下，你鬆了一口氣。")}
				]},
				{"id":"uc_3","title":"門縫窺視","text":"你感覺某扇門後有人在看你。","options":[
					{"text":"猛然轉身查看","result_text":"你猛地轉過身。","effect":func():
						_lose_san(1,"突如其來的恐懼")
						_log("走廊空無一人，但寒意久久不散。")},
					{"text":"用小型手鏡/潛望鏡偷看","result_text":"你利用反射觀察門縫後方。","effect":func():
						if _has_item("mirror_periscope"):
							_log("你用小型手鏡/潛望鏡觀察到門後只有晃動的陰影，避免了直接暴露。")
						else:
							_log("你沒有小型手鏡/潛望鏡，只能作罷。")
							_lose_san(1,"未知的注視")},
					{"text":"冷靜判斷","result_text":"你試著冷靜分析這種感覺。","effect":func():
						var r=_check("心理學")
						if r.success:
							_log("你判斷只是壓力造成的錯覺，冷靜下來。")
						else:
							_lose_san(1,"被注視感")},
					{"text":"無視感覺","result_text":"你假裝沒有感覺到。","effect":func(): _log("你繼續前進，但心裡發毛。")}
				]}
			]
		},
		"bedroom": {
			"name":"客房", "floor":"2F",
			"desc":"簡陋客房，床鋪凌亂，床下似乎有東西。",
			"neighbors":["stair_2f","study_room_2f"],
			"events":[
				{"id":"br_1","title":"床下盒子","text":"床下有個小盒子，裡面是舊日記與一瓶嗅鹽。","options":[
					{"text":"拿走嗅鹽","result_text":"你取出嗅鹽。","effect":func():
						if not _grant_gear("smelling_salts"):
							_log("你已經帶著嗅鹽了。")},
					{"text":"閱讀舊日記","result_text":"你翻閱日記內容。","effect":func():
						var bonus := 20 if _has_item("notebook_pencil") else 0
						if bonus > 0:
							_log("你用筆記本記下關鍵名字與暗號。")
						var r=_check("圖書館使用", bonus)
						if r.success:
							investigator["clue_ritual"]=true
							_log("日記描述地下室的儀式，你獲得關鍵線索。")
						else:
							_lose_san(1,"日記內容令人不安")},
					{"text":"不動盒子","result_text":"你把盒子推回床下。","effect":func(): _log("你沒有碰裡面的東西。")}
				]},
				{"id":"br_2","title":"畫中鬼影","text":"窗外陰影閃過一個怪異的影子。","options":[
					{"text":"盯著窗子看","result_text":"你強迫自己看向窗子。","effect":func(): _lose_san(rng.randi_range(1,2),"畫中鬼影")},
					{"text":"喝一口烈酒壓驚","result_text":"你嘗試用烈酒穩住情緒。","effect":func():
						if _has_item("whiskey_flask"):
							_log("你喝下一口威士忌，火辣感讓你稍微回神。")
							var san_before := int(investigator.get("san", 0))
							investigator["san"] = mini(int(investigator.get("max_san", san_before)), san_before + 1)
							_update_status()
							_log("[color=#90be6d]SAN +1（%d/%d）[/color]" % [int(investigator.get("san",0)), int(investigator.get("max_san",0))])
						else:
							_log("你沒有烈酒，只能硬撐。")
							_lose_san(1,"驚嚇")},
					{"text":"用布遮住窗子","result_text":"你拉上布簾遮住窗戶。","effect":func(): _log("你遮住窗子，心裡稍微安穩。")},
					{"text":"冷靜注視窗外","result_text":"你盯著窗外，緩緩呼吸。","effect":func():
						var r=_check("POW")
						if r.success: _log("你穩住心神。")
						else: _lose_san(1,"畫中鬼影")}
				]},
				{"id":"br_3","title":"床單抓痕","text":"床單上有尖銳抓痕，布料被撕裂。","options":[
					{"text":"檢查抓痕","result_text":"你仔細檢查抓痕。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("抓痕形狀不像人類指甲。")
							investigator["tr_knows_ghoul"]=true
						else:
							_log("你沒有從抓痕中發現更多線索。")},
					{"text":"聞一聞氣味","result_text":"你靠近聞了聞。","effect":func():
						_lose_san(1,"腐臭氣味")
						_log("一股腐臭讓你作嘔。")},
					{"text":"不再查看","result_text":"你退開。","effect":func(): _log("你決定不碰床單。")}
				]}
			]
		},
		"study_room_2f": {
			"name":"二樓書房", "floor":"2F",
			"desc":"堆滿書籍與手稿的房間，書桌上攤開著儀式筆記。",
			"neighbors":["bedroom","master_bedroom"],
			"events":[
				{"id":"st2_1","title":"儀式筆記","text":"你讀到關於召喚與封印儀式的筆記殘頁。","options":[
					{"text":"仔細研讀","result_text":"你試著理解筆記內容。","effect":func():
						var bonus := 20 if _has_item("notebook_pencil") else 0
						if bonus > 0:
							_log("你用筆記本抄錄符號與暗號，整理出關鍵段落。")
						var r=_check("圖書館使用", bonus)
						if r.success:
							investigator["clue_ritual"]=true
							_log("你理解了儀式的結構，獲得關鍵線索。")
							if _grant_gear("mysterious_tome"):
								_log("[color=#90be6d]你在筆記夾層中找到一本殘破神祕學筆記。[/color]")
						else:
							_lose_san(1,"筆記內容令人混亂")},
					{"text":"拍下/記下重點後放回","result_text":"你記錄重點後把筆記放回。","effect":func():
						if _has_item("camera") or _has_item("notebook_pencil"):
							investigator["clue_ritual"]=true
							_log("你用隨身工具記錄了筆記重點，獲得關鍵線索。")
						else:
							_log("你沒有合適的記錄工具，只能記住零碎印象。")},
					{"text":"略過筆記","result_text":"你決定不冒險細讀。","effect":func(): _log("你合上筆記。")}
				]},
				{"id":"st2_2","title":"書架暗格","text":"你在書架後發現暗格。","options":[
					{"text":"打開暗格","result_text":"你打開暗格查看。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_maybe_grant_random_weapon(0.5)
							_maybe_grant_random_armor(0.25)
							_maybe_grant_random_gear(0.30)
							_add_cash(rng.randi_range(10, 30), "暗格中的舊錢")
							_log("[color=#90be6d]你在暗格深處還找到一些舊錢。[/color]")
							_log("暗格中藏著舊物，你仔細翻找。")
						else:
							_log("你覺得書架有異，但沒找到機關。")},
					{"text":"先檢查陷阱","result_text":"你先檢查暗格周圍。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("沒有陷阱。你安全打開暗格。")
							_maybe_grant_random_weapon(0.35)
							_maybe_grant_random_armor(0.25)
							_maybe_grant_random_gear(0.30)
							_add_cash(rng.randi_range(10, 30), "暗格中的舊錢")
							_log("[color=#90be6d]暗格內還藏著一些舊錢。[/color]")
						else:
							_log("你沒找到機關，也不敢亂碰。")},
					{"text":"不碰暗格","result_text":"你離開書架。","effect":func(): _log("你決定不冒險。")}
				]},
				{"id":"st2_3","title":"低語書頁","text":"翻動書頁時，你聽到書中傳出低語。","options":[
					{"text":"硬著頭皮繼續翻讀","result_text":"你強忍不安繼續翻讀。","effect":func():
						_lose_san(1,"低語書頁")
						if _skill_value("神祕學見聞") >= 30:
							investigator["clue_ritual"]=true
							_log("你從低語中辨認出儀式關鍵詞。")},
					{"text":"用打火機/火柴燒掉書頁","result_text":"你試圖燒毀這頁邪異文字。","effect":func():
						if _has_item("lighter_matches"):
							_log("你用打火機/火柴燒掉書頁，低語隨煙霧消散。")
							investigator["clue_ritual"]=true
						else:
							_log("你沒有打火機或火柴，無法安全燒毀書頁。")
							_lose_san(1,"低語縈繞")},
					{"text":"仔細聽低語","result_text":"你試著聽清低語內容。","effect":func():
						var r=_check("聆聽")
						if r.success:
							_log("你聽到零碎人名，但沒能理解其意。")
						else:
							_lose_san(1,"低語侵擾")},
					{"text":"立刻合上書本","result_text":"你猛地合上書。","effect":func(): _log("低語停止了。")}
				]},
				{"id":"st2_4","title":"破陣簡易咒語","repeat_until":func(): return bool(investigator.get("house_has_circle_incantation", false)) or _fog_house_seal_broken(),"text":"你在書桌抽屜裡找到一張皺巴巴的紙條，上面寫著一段破壞魔法陣的簡易咒語。字跡潦草，但似乎不需要高深知識就能照著唸出。","options":[
					{"text":"抄下咒語","result_text":"你把咒語抄下並牢記。","effect":func():
						investigator["house_has_circle_incantation"] = true
						_log("[color=#90be6d]你獲得破壞魔法陣的簡易咒語。找到魔法陣後，似乎可以直接唸誦破陣。[/color]")},
					{"text":"低聲試念咒語","result_text":"你低聲試著念出咒語。","effect":func():
						investigator["house_has_circle_incantation"] = true
						_lose_san(1, "試念破陣咒語")
						if not _check_end():
							_log("[color=#90be6d]你記住了破壞魔法陣的簡易咒語。找到魔法陣後，似乎可以直接唸誦破陣。[/color]")},
					{"text":"先收好紙條","result_text":"你把紙條收進口袋。","effect":func():
						investigator["house_has_circle_incantation"] = true
						_log("[color=#90be6d]你收好了破壞魔法陣的簡易咒語。找到魔法陣後，似乎可以直接唸誦破陣。[/color]")}
				]}
			]
		},
		"master_bedroom": {
			"name":"主臥室", "floor":"2F",
			"desc":"寬大的主臥室，床幔破損，空氣中瀰漫陳舊香水味與腐臭。",
			"neighbors":["stair_2f","study_room_2f","bathroom"],
			"events":[
				{"id":"mb_1","title":"衣櫃異響","text":"衣櫃門緩緩自己打開。","options":[
					{"text":"查看衣櫃","result_text":"你走向衣櫃查看。","effect":func():
						_lose_san(1,"衣櫃異響")
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							_log("衣櫃後方有通風口，風吹動了門。")},
					{"text":"保持距離觀察","result_text":"你站在原地觀察。","effect":func(): _log("衣櫃內沒有東西跳出來，但你仍感到不安。")},
					{"text":"關上衣櫃門","result_text":"你快步上前關門。","effect":func():
						var r=_check("DEX")
						if r.success:
							_log("你迅速關上門，沒出事。")
						else:
							_lose_san(1,"衣櫃異響")}
				]},
				{"id":"mb_2","title":"床下藏物","repeat_until":func(): return bool(investigator.get("house_found_seal_circle", false)) or bool(investigator.get("house_break_seal_book", false)) or _fog_house_seal_broken(),"text":"你在床下找到一個裝有舊照片與破舊紙頁的信封。","options":[
					{"text":"拿走信封","result_text":"你收下信封。","effect":func(): investigator["house_seal_clue"]=true; _log("你獲得一頁寫著奇異符文的紙頁，似乎與封鎖舊屋的結界有關。")},
					{"text":"仔細查看照片與紙頁","result_text":"你仔細查看內容。","effect":func():
						investigator["house_seal_clue"]=true
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							investigator["house_found_seal_circle"]=true
							_log("照片背面寫著日期與名字，紙頁則記下了魔法陣的位置線索。你推測地下室可能有破除結界的關鍵。")
						else:
							_log("你看出紙頁與結界有關，但細節仍不清楚。")},
					{"text":"只拿紙頁","result_text":"你只拿走紙頁。","effect":func(): investigator["house_seal_clue"]=true; _log("你拿走寫有符文的紙頁，留下其他東西。")}
				]},
				{"id":"mb_3","title":"暗格暗角","text":"床鏡後的暗格一角，你覺得可以探查。","options":[
					{"text":"直接伸手探查","result_text":"你伸手探入暗格。","effect":func():
						var r=_check("DEX")
						if r.success:
							_log("你摸到暗格邊緣的刻痕，沒有受傷。")
						else:
							_lose_hp(1,"被暗格邊緣割傷")},
					{"text":"用繩索與攀岩鉤輔助固定/探查","result_text":"你利用繩索固定身體並小心探查。","effect":func():
						if _has_item("rope_grappling_hook"):
							_log("你用繩索固定姿勢，安全地探查暗格，發現一枚刻有符文的舊印章與一瓶密封的消毒酒精。")
							investigator["clue_ritual"]=true
							if not _grant_gear("antiseptic"):
								_log("你已經有消毒酒精了，便把這瓶留在原處。")
						else:
							_log("你沒有繩索與攀岩鉤，只能放棄這個冒險做法。")},
					{"text":"不探查","result_text":"你決定不冒險。","effect":func(): _log("你離開暗格，沒有觸碰。")}
				]},
				{"id":"mb_4","title":"藏匿的名冊殘頁","text":"你在床頭櫃夾層裡找到一頁名冊殘頁，上面列著代號、日期與模糊的聚會地點。","options":[
					{"text":"仔細閱讀名冊","result_text":"你閱讀名冊殘頁。","effect":func():
						investigator["house_cult_roster"] = true
						_log("[color=#90be6d]你獲得線索：教團名冊殘頁。[/color]名冊中出現多個代號與『舊屋』的聚會記錄，顯示這裡曾是神祕教團據點。")},
					{"text":"抄下名冊內容","result_text":"你把名冊內容抄下來。","effect":func():
						var bonus := 20 if _has_item("notebook_pencil") else 0
						var r = _check("圖書館使用", bonus)
						if r.success:
							investigator["house_cult_roster"] = true
							_log("[color=#90be6d]你獲得線索：教團名冊殘頁。[/color]你整理出代號與日期的規律，進一步確認這是教團成員名冊。")
						else:
							investigator["house_cult_roster"] = true
							_log("[color=#90be6d]你獲得線索：教團名冊殘頁。[/color]你抄下內容，但還需要更多線索才能完全理解。")},
					{"text":"收起名冊殘頁","result_text":"你將殘頁收好。","effect":func():
						investigator["house_cult_roster"] = true
						_log("[color=#90be6d]你獲得線索：教團名冊殘頁。[/color]這頁名冊可能是揭露教團的重要證據。")}
				]}
			]
		},
		"bathroom": {
			"name":"浴室", "needs_light": true, "floor":"2F",
			"desc":"破裂鏡面與鏽蝕水管，浴缸裡積著污水。",
			"neighbors":["upper_corridor","master_bedroom"],
			"events":[
				{"id":"ba_1","title":"鏡中鬼影","text":"浴室鏡面中，你的倒影出現異動。","options":[
					{"text":"直視鏡中確認","result_text":"你直視鏡中的倒影。","effect":func(): _lose_san(rng.randi_range(1,2),"鏡中異像")},
					{"text":"用玻璃刀與吸盤處理鏡面","result_text":"你小心處理鏡面，避免破裂。","effect":func():
						if _has_item("glass_cutter_suction"):
							_log("你用玻璃刀與吸盤小心切下鏡面一角並固定，避免了碎裂與驚嚇。")
						else:
							_log("你沒有玻璃刀與吸盤，無法安全處理鏡面。")
							_lose_san(1,"鏡中異像")},
					{"text":"砸碎鏡面","result_text":"你用力砸向鏡面。","effect":func():
						var r=_check("STR")
						if r.success:
							_log("鏡面碎裂，但碎片沒有傷到你。")
						else:
							_lose_san(1,"鏡中異像")
							_lose_hp(1,"碎裂鏡片")},
					{"text":"迅速離開","result_text":"你轉身離開鏡子。","effect":func(): _log("你不再直視鏡面，但心中發毛。")}
				]},
				{"id":"ba_2","title":"水管敲擊","text":"水管裡傳來有節奏的敲擊聲，像某種訊號。","options":[
					{"text":"仔細聆聽","result_text":"你專注聆聽敲擊聲。","effect":func():
						var r=_check("聆聽")
						if r.success:
							_log("你辨認出敲擊節奏像是在重複「離開」。")
						else:
							_log("敲擊聲雜亂無章，你無法理解。")},
					{"text":"敲擊回應","result_text":"你試著敲擊水管回應。","effect":func():
						_lose_san(1,"詭異回應")
						_log("敲擊聲突然變得急促，然後停止。")},
					{"text":"不理會","result_text":"你無視敲擊聲。","effect":func(): _log("你把注意力移開。")}
				]},
				{"id":"ba_3","title":"浴缸污水","text":"浴缸污水中浮起一個密封的小藥瓶，看起來還能使用。","options":[
					{"text":"伸手撈起","result_text":"你伸手撈藥瓶。","effect":func():
						var r=_check("DEX")
						if r.success:
							if not _grant_gear("adrenaline"):
								_log("你撈起藥瓶，但發現自己已經帶著同樣的藥品。")
						else:
							_log("你伸手去撈，但藥瓶沉入污水深處。")},
					{"text":"用工具撈取","result_text":"你找工具撈藥瓶。","effect":func():
						var _mg := 20 if _has_item("magnifying_glass") else 0
						if _mg > 0: _log("你使用放大鏡仔細檢查細節。")
						var r=_check("偵查", _mg)
						if r.success:
							if not _grant_gear("adrenaline"):
								_log("你成功撈起藥瓶，但發現自己已經帶著同樣的藥品。")
						else:
							_log("藥瓶沉入污水中，你沒撈到。")},
					{"text":"不碰污水","result_text":"你不想碰污水。","effect":func(): _log("你放棄了那個藥瓶。")}
				]}
			]
		}
	}

func _house_map_all_events_done() -> bool:
	var lm: Dictionary = house_map_state.get("landmarks", {})
	var triggered: Dictionary = house_map_state.get("triggered", {})
	for id in lm.keys():
		var evs: Array = lm[id].get("events", [])
		var tr: Array = triggered.get(id, [])
		if tr.size() < evs.size():
			return false
	return true

func _house_map_discovered_count() -> int:
	var triggered: Dictionary = house_map_state.get("triggered", {})
	var c := 0
	for id in triggered.keys():
		c += (triggered[id] as Array).size()
	return c

func _fog_house_all_events_done() -> bool:
	return _house_map_all_events_done()

func _fog_house_discovered_count() -> int:
	return _house_map_discovered_count()

func _apply_pending_map_center() -> void:
	if _map_pending_center == null:
		return
	if map_clip == null or map_display == null:
		_map_pending_center = null
		return
	var _block_center: Vector2 = _map_pending_center
	_map_pending_center = null
	var _clip_size: Vector2 = map_clip.size
	if _clip_size.x <= 1.0 or _clip_size.y <= 1.0:
		_clip_size = map_clip.get_rect().size
	if _clip_size.x <= 1.0 or _clip_size.y <= 1.0:
		_clip_size = map_clip.custom_minimum_size
	var _sc := map_display.scale.x
	if _sc <= 0.0:
		_sc = 1.0
	map_display.position = (_clip_size / 2.0) - (_block_center * _sc)

func _show_house_map(event_pending: bool = false) -> void:
	if main_v: main_v.visible = true
	if title_screen: title_screen.visible = false
	if creation_screen: creation_screen.visible = false
	if not _is_map_scenario() or house_map_state.is_empty():
		_next_event()
		return
	if _check_end():
		return
	house_map_state["event_pending"] = event_pending
	var cur_id := str(house_map_state.get("current", "entrance_hall"))
	if not event_pending and selected_scenario_id == "whispers_fogport_drug" and _wf_should_trigger_location_entry(cur_id):
		_show_house_map(true)
		_wf_trigger_location_entry(cur_id)
		return
	var floor := str(house_map_state.get("floor", "1F"))
	var lm: Dictionary = house_map_state.get("landmarks", {})
	var cur: Dictionary = lm.get(cur_id, {})
	var cur_name := str(cur.get("name", cur_id))
	var triggered: Dictionary = house_map_state.get("triggered", {})
	var cur_tr: Array = triggered.get(cur_id, [])
	var cur_total := (cur.get("events", []) as Array).size()

		# Map panel - real image/control blocks (1:1 square)
	if map_display != null:
		for c in map_display.get_children():
			c.queue_free()

		var cur_bg := Color("#4a3b14")
		var other_bg := Color("#1d2a38")
		var other_bg_hover := Color("#26384b")
		var cur_fg := Color("#ffe08a")
		var other_fg := Color("#d7e4f0")
		var cur_border := Color("#f0c85a")
		var other_border := Color("#6f93ad")
		var path_border := Color("#88b0cc")
		var BLOCK := 116

		var header := Label.new()
		var _map_title := _house_map_title()
		header.text = ("%s 地圖" % _map_title) if _map_title == floor else ("%s · %s" % [_map_title, floor])
		header.add_theme_font_size_override("font_size", 18)
		header.add_theme_color_override("font_color", UI_ACCENT_GOLD)
		header.mouse_filter = Control.MOUSE_FILTER_IGNORE
		map_display.add_child(header)

		var legend := HBoxContainer.new()
		legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
		legend.add_theme_constant_override("separation", 14)
		var legend_cur := Label.new()
		legend_cur.text = "◆ 目前位置"
		legend_cur.add_theme_font_size_override("font_size", 13)
		legend_cur.add_theme_color_override("font_color", cur_fg)
		legend_cur.mouse_filter = Control.MOUSE_FILTER_IGNORE
		legend.add_child(legend_cur)
		var legend_other := Label.new()
		legend_other.text = "■ 可探索地標"
		legend_other.add_theme_font_size_override("font_size", 13)
		legend_other.add_theme_color_override("font_color", Color("#b9cddd"))
		legend_other.mouse_filter = Control.MOUSE_FILTER_IGNORE
		legend.add_child(legend_other)
		var legend_move := Label.new()
		legend_move.text = "點擊相鄰地標移動"
		legend_move.add_theme_font_size_override("font_size", 12)
		legend_move.add_theme_color_override("font_color", UI_TEXT_MUTED)
		legend_move.mouse_filter = Control.MOUSE_FILTER_IGNORE
		legend.add_child(legend_move)
		map_display.add_child(legend)

		var _click_targets: Dictionary = {}
		if not event_pending:
			for nid in cur.get("neighbors", []):
				var nid_s := str(nid)
				var n: Dictionary = lm.get(nid_s, {})
				if str(n.get("floor", "")) == floor:
					_click_targets[nid_s] = func(target=nid_s): _house_move_to(target)
			if cur.has("stairs_to"):
				var to_id := str(cur.get("stairs_to", ""))
				_click_targets[to_id] = func(t=to_id): _house_use_stairs(t)

		var _make_block := func(lid: String, disp: String) -> Control:
			var curm := (lid == cur_id)
			var clickable := _click_targets.has(lid) and not curm
			var panel := PanelContainer.new()
			panel.custom_minimum_size = Vector2(BLOCK, BLOCK)
			panel.size = Vector2(BLOCK, BLOCK)
			panel.mouse_filter = Control.MOUSE_FILTER_STOP if clickable else Control.MOUSE_FILTER_IGNORE
			if clickable:
				panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			var sb := StyleBoxFlat.new()
			var bg_col := cur_bg if curm else (other_bg_hover if clickable else other_bg)
			var bd_col := cur_border if curm else (path_border if clickable else other_border)
			sb.bg_color = bg_col
			sb.border_color = bd_col
			sb.set_border_width_all(3 if curm else 2)
			sb.set_corner_radius_all(6)
			if curm:
				sb.shadow_color = Color(0.95, 0.78, 0.35, 0.18)
				sb.shadow_size = 8
			elif clickable:
				sb.shadow_color = Color(0.35, 0.60, 0.85, 0.12)
				sb.shadow_size = 4
			panel.add_theme_stylebox_override("panel", sb)

			var margin := MarginContainer.new()
			margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
			margin.add_theme_constant_override("margin_left", 8)
			margin.add_theme_constant_override("margin_right", 8)
			margin.add_theme_constant_override("margin_top", 8)
			margin.add_theme_constant_override("margin_bottom", 8)
			panel.add_child(margin)

			var name_label := Label.new()
			name_label.text = ("◆ " + disp) if curm else disp
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			name_label.clip_text = true
			name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
			name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			name_label.add_theme_font_size_override("font_size", 15)
			name_label.add_theme_color_override("font_color", cur_fg if curm else other_fg)
			if curm:
				name_label.add_theme_constant_override("outline_size", 2)
				name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.35))
			margin.add_child(name_label)
			if clickable:
				var cb: Callable = _click_targets.get(lid, Callable())
				if cb.is_valid():
					var drag_state := {"pressed": false, "dragged": false}
					panel.gui_input.connect(func(event: InputEvent):
						if event is InputEventMouseButton:
							var mb := event as InputEventMouseButton
							if mb.button_index == MOUSE_BUTTON_LEFT:
								if mb.pressed:
									drag_state["pressed"] = true
									drag_state["dragged"] = false
									_map_dragging = true
									_map_drag_origin = mb.global_position
									_map_display_origin = map_display.position
								else:
									var was_dragged := bool(drag_state.get("dragged", false))
									drag_state["pressed"] = false
									drag_state["dragged"] = false
									_map_dragging = false
									if not was_dragged:
										cb.call()
							elif mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
								var old_scale: float = map_display.scale.x
								var factor: float = 1.1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.1
								var new_scale: float = clampf(old_scale * factor, 0.4, 2.5)
								if not is_equal_approx(new_scale, old_scale):
									var clip_node := map_display.get_parent() as Control
									var local_mouse: Vector2 = clip_node.get_local_mouse_position() if clip_node != null else map_display.get_local_mouse_position()
									map_display.scale = Vector2(new_scale, new_scale)
									map_display.position = local_mouse - (local_mouse - map_display.position) * (new_scale / old_scale)
						elif event is InputEventMouseMotion and bool(drag_state.get("pressed", false)):
							var mm := event as InputEventMouseMotion
							if not bool(drag_state.get("dragged", false)):
								if mm.global_position.distance_to(_map_drag_origin) > 6.0:
									drag_state["dragged"] = true
							if bool(drag_state.get("dragged", false)):
								map_display.position = _map_display_origin + (mm.global_position - _map_drag_origin)
					)
			return panel

		var _map_pos_holder := {"pos": {}, "grid_w": 0.0, "grid_h": 0.0, "offset": 10.0}
		var _render_grid := func(layout: Array) -> void:
			var SEP := 8
			var rows := layout.size()
			var cols := 0
			for r in layout:
				cols = maxi(cols, (r as Array).size())
			var grid_w := cols * BLOCK + maxi(0, cols - 1) * SEP
			var grid_h := rows * BLOCK + maxi(0, rows - 1) * SEP
			_map_pos_holder["grid_w"] = float(grid_w)
			_map_pos_holder["grid_h"] = float(grid_h)

			var grid := Control.new()
			grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
			grid.custom_minimum_size = Vector2(grid_w, grid_h)
			grid.size = Vector2(grid_w, grid_h)

			# connection lines (behind blocks)
			var pos_by_id: Dictionary = {}
			for ri in range(layout.size()):
				var rowd: Array = layout[ri]
				for ci in range(rowd.size()):
					var cell = rowd[ci]
					if cell == null or not (cell is Array) or (cell as Array).size() < 2:
						continue
					var lid_s := str((cell as Array)[0])
					pos_by_id[lid_s] = Vector2(ci * (BLOCK + SEP), ri * (BLOCK + SEP))
			_map_pos_holder["pos"] = pos_by_id

			var connections: Array = []
			var seen_conn := {}
			for lid_s in pos_by_id.keys():
				var ld_conn: Dictionary = lm.get(lid_s, {})
				for nb in ld_conn.get("neighbors", []):
					var nb_s := str(nb)
					if not pos_by_id.has(nb_s):
						continue
					var a: String = str(lid_s)
					var b: String = nb_s
					if a > b:
						var tmp: String = a
						a = b
						b = tmp
					var key: String = a + "|" + b
					if seen_conn.has(key):
						continue
					seen_conn[key] = true
					connections.append([a, b])

			var canvas := Control.new()
			canvas.name = "ConnCanvas"
			canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
			canvas.position = Vector2.ZERO
			canvas.size = Vector2(grid_w, grid_h)
			canvas.custom_minimum_size = Vector2(grid_w, grid_h)
			grid.add_child(canvas)
			var line_color := Color("#86aecd")
			line_color.a = 0.72
			var line_shadow := Color(0.02, 0.04, 0.08, 0.35)
			canvas.draw.connect(func():
				for conn in connections:
					var p1: Vector2 = pos_by_id.get(str(conn[0]), Vector2.ZERO) + Vector2(BLOCK / 2.0, BLOCK / 2.0)
					var p2: Vector2 = pos_by_id.get(str(conn[1]), Vector2.ZERO) + Vector2(BLOCK / 2.0, BLOCK / 2.0)
					canvas.draw_line(p1 + Vector2(0, 1), p2 + Vector2(0, 1), line_shadow, 5.0, true)
					canvas.draw_line(p1, p2, line_color, 3.5, true)
			)
			canvas.queue_redraw()

			# blocks on top
			for ri in range(layout.size()):
				var rowd: Array = layout[ri]
				for ci in range(rowd.size()):
					var cell = rowd[ci]
					if cell == null or not (cell is Array) or (cell as Array).size() < 2:
						continue
					var block = _make_block.call(str((cell as Array)[0]), str((cell as Array)[1]))
					if block is Control:
						(block as Control).position = Vector2(ci * (BLOCK + SEP), ri * (BLOCK + SEP))
					grid.add_child(block)

			var border_panel := PanelContainer.new()
			border_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var bsb := StyleBoxFlat.new()
			bsb.bg_color = Color(0.05, 0.08, 0.12, 0.25)
			bsb.border_color = Color(0.45, 0.60, 0.74, 0.35)
			bsb.set_border_width_all(1)
			bsb.set_corner_radius_all(8)
			bsb.shadow_color = Color(0, 0, 0, 0.15)
			bsb.shadow_size = 4
			border_panel.add_theme_stylebox_override("panel", bsb)
			var bmargin := MarginContainer.new()
			bmargin.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bmargin.add_theme_constant_override("margin_left", 8)
			bmargin.add_theme_constant_override("margin_right", 8)
			bmargin.add_theme_constant_override("margin_top", 8)
			bmargin.add_theme_constant_override("margin_bottom", 8)
			border_panel.add_child(bmargin)
			bmargin.add_child(grid)
			map_display.add_child(border_panel)

		if selected_scenario_id == "tomb_robber_case":
			_render_grid.call([
				[["town_gate","鎮口"],["police_station","警察局"],["town_square","市政廣場"],["library","圖書館"],["newspaper_office","報社"],["train_station","火車站"]],
				[["hospital","醫院"],["pharmacy","藥局"],["restaurant","餐館"],["bar","酒吧"],["theater","劇院"],["clock_tower","鐘樓"]],
				[["general_store","雜貨店"],["old_bookstore","舊書店"],["church","教堂"],["school","學校"],["park","公園"],["bridge","橋邊"]],
				[["residential_area","住宅區"],["tailor_shop","裁縫店"],["hardware_store","五金行"],["bank","銀行"],["post_office","郵局"],["dock_warehouse","碼頭倉庫"]],
				[["farmhouse","農舍"],["mill","磨坊"],["sewer_entrance","下水道入口"],["cemetery","墓園"],["keeper_hut","守墓小屋"],["abandoned_mine","廢棄礦坑"]]
			])
		elif selected_scenario_id == "fog_harbor_mystery":
			_render_grid.call([
				[null,["lighthouse","燈塔"],["foggy_cliff","霧崖"],null,null],
				[["harbor_pier","碼頭棧橋"],["fish_market","魚市場"],["customs_office","海關辦公室"],["police_station_fh","警察局"],null],
				[["dock_office","碼頭辦公室"],["harbor_warehouse","港口倉庫"],["tavern","港邊酒館"],["clinic","診所"],null],
				[["shipyard","造船廠"],["old_alley","舊巷"],["town_square_fh","鎮民廣場"],["hotel","夜梟旅館"],["seaside_chapel","海邊禮拜堂"]],
				[null,["smugglers_cave","走私洞穴"],["newspaper_fh","港報社"],["church_fh","海神教堂"],null]
			])
		elif selected_scenario_id == "whispers_fogport_drug":
			if str(house_map_state.get("floor", "夜梟鎮")) == "B1F":
				_render_grid.call([
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null],
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null],
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null],
					[null,null,null,null,["city_morgue","停屍間"],null,null,null,null,null,null,null,null,null],
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null],
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null]
				])
			else:
				_render_grid.call([
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null],
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null],
					[null,null,null,["combat_test_arena","戰鬥測試場"],null,["community_college","社區大學"],["student_dorm","學生宿舍"],["community_library","社區圖書館"],null,null,null,null,null,null],
					[null,null,["hospital_entrance","醫院入口大廳"],["fogport_hospital","夜梟鎮立綜合醫院"],["evelyn_apartment","艾琳公寓"],["old_oak_pharmacy","老橡樹藥局"],["victim_family_home","受害者家宅"],["town_archive","鎮立檔案館"],["back_alley_clinic","後巷診所"],["health_annex","衛生分署"],null,null,null,null],
					[null,null,null,["silver_moon_bar","銀月酒吧"],["bluecrow_pawnshop","藍烏鴉當鋪"],["convenience_store_24","24時便利店"],["nightowl_black_market","黑市暗巷"],["nightowl_herald","夜梟先驅報"],["fogport_bookstore","舊書店"],["fogport_hotel","夜梟旅館"],null,null,null],
					[null,null,null,["dock7_warehouse","七號鐵門倉庫"],["nightowl_police_station","夜梟鎮警局"],null,["lighthouse_watch","廢棄鐘樓"],["quiet_house_center","靜謐之家"],null,null,null,null,null,null],
					[null,null,null,["abandoned_cannery","廢棄罐頭廠"],["fish_dock","暗巷卸貨場"],["shipyard_fp","廢棄鐵工廠"],["customs_warehouse","封條倉庫"],["harbor_office","鎮務辦事處"],null,null,null,null,null,null],
					[null,null,null,["swamp_fungi","沼澤地"],["suburb_forest","郊區森林"],["abandoned_mine_fp","廢棄礦道"],["sea_cliff_path","廢棄礦道"],null,null,null,null,null,null,null],
					[null,null,null,["weather_observatory","廢棄氣象觀測站"],null,null,null,null,null,null,null,null,null,null],
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null],
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null],
					[null,null,null,null,null,null,null,null,null,null,null,null,null,null]
				])
		elif selected_scenario_id == "combat_test_range":
			_render_grid.call([
				[["test_weapon_shop","武器商"], ["test_arena","戰鬥場"], ["test_item_shop","道具商"]],
				[null, ["test_entry","入口/休息區"], null]
			])
		elif selected_scenario_id == "ancient_shrine_dream":
			_render_grid.call([
				[null, null, null, null, null, null, null, null, null, null],
				[null, null, null, ["dark_forest_n","幽林北徑"], null, null, null, null, null, null],
				[null, null, null, ["old_cherry_tree","枯萎老樹"], null, null, null, null, null, null],
				[null, null, ["sacred_pool","古池"], ["living_quarters","起居室"], ["storehouse","倉庫"], null, null, null, null, null],
				[null, ["dark_forest_w","幽林西徑"], ["haiden","拜殿"], ["honden","本殿"], ["doma","土間"], ["dark_forest_e","幽林東徑"], null, null, null, null],
				[null, null, ["purification_basin","手水舍"], ["saisen_box","賽錢箱前"], ["engawa","緣側"], null, null, null, null, null],
				[null, null, null, ["shrine_approach","參道"], ["fallen_shrine","崩塌小祠"], null, null, null, null, null],
				[null, null, null, ["torii_gate","鳥居"], null, null, null, null, null, null],
				[null, null, null, ["mossy_steps","苔蘚石階"], null, null, null, null, null, null],
				[null, null, null, null, null, null, null, null, null, null],
				[null, null, null, null, null, null, null, null, null, null]
			])
		elif floor == "1F":
			_render_grid.call([
				[["living_room","客廳"],["entrance_hall","玄關大廳"],["dining_room","餐廳"]],
				[["storage_room","儲藏間"],["stair_1f","樓梯間↑"],["kitchen","廚房"]]
			])
		elif floor == "B1":
			_render_grid.call([
				[["basement","地下室"]]
			])
		else:
			_render_grid.call([
				[["bedroom","客房"],["stair_2f","樓梯間↓"],["upper_corridor","二樓走廊"]],
				[["study_room_2f","二樓書房"],["master_bedroom","主臥室"],["bathroom","浴室"]]
			])

		# Center on current location when entering scenario/map
		if bool(house_map_state.get("needs_center", false)):
			var _pos_map: Dictionary = _map_pos_holder.get("pos", {})
			if _pos_map.has(cur_id) and map_clip != null:
				var _block_pos: Vector2 = _pos_map.get(cur_id, Vector2.ZERO)
				var _off := float(_map_pos_holder.get("offset", 10.0))
				var _block_center := _block_pos + Vector2(_off + BLOCK / 2.0, _off + BLOCK / 2.0)
				_map_pending_center = _block_center
				call_deferred("_apply_pending_map_center")
			house_map_state["needs_center"] = false

	# Location panel
	var loc_lines: Array[String] = []
	loc_lines.append("[b][color=#e8dcc0]%s[/color][/b]  [color=#9fb3c8]%s[/color]" % [cur_name, floor])
	loc_lines.append("[color=#7f93a6]%s[/color]" % str(cur.get("desc", "")))
	loc_lines.append("")
	loc_lines.append("[color=#b8cad8]此地標事件[/color]  %d/%d   [color=#b8cad8]已探索[/color]  %d/%d" % [cur_tr.size(), cur_total, _house_map_discovered_count(), _house_map_total_events()])
	if bool(cur.get("needs_light", false)):
		var has_light := _has_light_source()
		loc_lines.append("[b]照明[/b]：%s" % ("[color=#90be6d]已有照明[/color]" if has_light else "[color=#f4a261]缺乏照明，需照明物件才能調查[/color]"))
	if selected_scenario_id == "fog_harbor_house":
		var seal_broken := _fog_house_seal_broken()
		loc_lines.append("[b]結界[/b]：%s" % ("[color=#90be6d]已破除，可離開舊屋[/color]" if seal_broken else "[color=#f4a261]封鎖中，大門與窗戶無法離開[/color]"))
		if not seal_broken:
			if bool(investigator.get("house_found_seal_circle", false)):
				loc_lines.append("[color=#adb5bd]- 已發現魔法陣，可嘗試破壞[/color]")
			if bool(investigator.get("house_break_seal_book", false)):
				loc_lines.append("[color=#adb5bd]- 已取得破除結界魔法書，可嘗試施法[/color]")
	if selected_scenario_id == "ancient_shrine_dream":
		var dream_broken := _dream_seal_broken()
		loc_lines.append("[b]夢境結界[/b]：%s" % ("[color=#90be6d]已破除，可從鳥居離開幽夢[/color]" if dream_broken else "[color=#f4a261]封鎖中，森林邊界無法通過[/color]"))
		if not dream_broken:
			loc_lines.append("[color=#adb5bd]- %s[/color]" % _ancient_shrine_relic_progress_text())
	if location_display != null:
		location_display.text = "\n".join(loc_lines)

	_log("[b]目前位置：%s（%s）[/b]  事件 %d/%d｜已探索 %d/%d" % [cur_name, floor, cur_tr.size(), cur_total, _house_map_discovered_count(), _house_map_total_events()])
	_update_status()
	_clear_choices()

	# Investigate current landmark
	var remaining := 0
	for _ev in (cur.get("events", []) as Array):
		var _e: Dictionary = _ev
		var _eid := str(_e.get("id",""))
		var _is_tr := cur_tr.has(_eid)
		var _repeat_ok := false
		if _is_tr and _e.has("repeat_until"):
			var _ru = _e.get("repeat_until")
			var _cond_met := false
			if _ru is Callable:
				_cond_met = bool((_ru as Callable).call())
			elif _ru is String:
				_cond_met = bool(investigator.get(str(_ru), false))
			elif _ru is Dictionary:
				var _all_met := true
				for _k in (_ru as Dictionary).keys():
					var _ks := str(_k)
					var _expected = (_ru as Dictionary).get(_k)
					if _ks.begins_with("house_state:"):
						var _hk := _ks.substr("house_state:".length())
						if bool(house_map_state.get(_hk, false)) != bool(_expected):
							_all_met = false
							break
					else:
						if bool(investigator.get(_ks, false)) != bool(_expected):
							_all_met = false
							break
				_cond_met = _all_met
			_repeat_ok = not _cond_met
		if (not _is_tr) or _repeat_ok:
			remaining += 1
	var inv_available := _house_available_events(cur_id, "investigate")
	var chat_available := _house_available_events(cur_id, "chat")
	var quest_available := _house_available_events(cur_id, "quest")
	var inv_req: Array = []
	if bool(cur.get("needs_light", false)):
		inv_req.append("__light__")
	if not inv_available.is_empty():
		_add_choice("調查這個地點", func(): _house_investigate(cur_id, false, "investigate"), false, -1, "", inv_req)
	if not chat_available.is_empty():
		_add_choice("NPC聊天 / 互動", func(): _house_investigate(cur_id, false, "chat"), false, -1, "", [], Color("#7fb3d5"))
	if not quest_available.is_empty():
		_add_choice("任務", func(): _house_investigate(cur_id, false, "quest"), false, -1, "", [], Color("#f2c078"))
	if inv_available.is_empty() and chat_available.is_empty() and quest_available.is_empty():
		_add_choice("這個地點目前沒有可互動內容", func(): _show_house_map(), true, 0)

	# Doremy options (本殿, in normal choices)
	if not event_pending and selected_scenario_id == "ancient_shrine_dream" and cur_id == "honden" and bool(house_map_state.get("dream_doremy_met", false)):
		var _doremy_carried := _ancient_shrine_relic_carried_count()
		var _doremy_turned := _ancient_shrine_relic_turned_in_count()
		var _doremy_total := _ancient_shrine_relic_defs().size()
		if _doremy_carried > 0:
			_add_choice("交付隨身攜帶的信物給哆來咪（%d 件）" % _doremy_carried, func():
				var newly := _ancient_shrine_turn_in_carried_relics()
				if newly.is_empty():
					_log("你身上目前沒有可交付的信物。")
				else:
					_log_with_portrait("res://assets/portraits/doremy_sweet.jpg", "[color=#cdb4db]「很好，我收下了。這些記憶的碎片，會成為喚醒神社的鑰匙。」[/color]")
					_log("[color=#90be6d]已交付信物：%s[/color]" % "、".join(newly))
				_show_house_map()
			, false, -1, "", [], Color("#cdb4db"))
		_add_choice("詢問哆來咪已交付的信物數量", func():
			var _t := _ancient_shrine_relic_turned_in_count()
			var _c := _ancient_shrine_relic_carried_count()
			var _tot := _ancient_shrine_relic_defs().size()
			_log_with_portrait("res://assets/portraits/doremy_sweet.jpg", "[color=#cdb4db]「目前你已經交付了 %d / %d 件信物。」[/color]" % [_t, _tot])
			if _c > 0:
				_log("[color=#adb5bd]你身上還有 %d 件尚未交付的信物。[/color]" % _c)
			if _t >= _tot:
				_log("[color=#f4d35e]全部信物都已交付，神社記憶已完整。[/color]")
			elif _t >= 5:
				_log("[color=#90be6d]信物數量已足夠恢復結界，但若能集齊全部信物，神社會更完整。[/color]")
			else:
				_log("[color=#adb5bd]還需要至少 %d 件信物才能恢復結界。[/color]" % maxi(0, 5 - _t))
			_show_house_map()
		, false, -1, "", [], Color("#cdb4db"))
		_add_choice("與哆來咪閒聊", func():
			_advance_game_time(1, "與NPC對話")
			var _lines: Array[String] = [
				"「夢境的邊界比紙還薄，若不小心踏錯，就會落入別人的惡夢裡。」",
				"「這座神社的記憶很安靜……安靜到讓人心疼。」",
				"「你醒著的時候，世界有規則；但在夢裡，規則會偷偷換掉面具。」",
				"「如果你感到疲憊，也可以在這裡喘口氣。至少在本殿裡，夢不會咬人。」",
				"「我喜歡收集夢，但比起破碎的夢，我更希望看到它們被好好修補。」",
				"「信物不只是物件，它們是這座神社曾經被人珍視的證明。」"
			]
			var _msg := _lines[rng.randi_range(0, _lines.size() - 1)]
			_log_with_portrait("res://assets/portraits/doremy_sweet.jpg", "[color=#cdb4db]%s[/color]" % _msg)
			var _recoveries := int(house_map_state.get("doremy_chat_san_recoveries", 0))
			if _recoveries < 5:
				var san_roll := _roll_d100()
				var san_target := clampi(int(investigator.get("san", 0)), 0, 99)
				var san_ok := san_roll <= san_target
				_log("[b]SAN 檢定[/b]：擲出 %d / 目標 %d → [b]%s[/b]" % [san_roll, san_target, "成功" if san_ok else "失敗"])
				if san_ok:
					_heal_san(1, "與哆來咪閒聊")
					house_map_state["doremy_chat_san_recoveries"] = _recoveries + 1
					var _left := 5 - int(house_map_state.get("doremy_chat_san_recoveries", 0))
					if _left > 0:
						_log("[color=#adb5bd]（哆來咪閒聊恢復 SAN 剩餘機會：%d 次）[/color]" % _left)
					else:
						_log("[color=#adb5bd]（哆來咪閒聊恢復 SAN 的機會已用盡）[/color]")
				else:
					_log("[color=#adb5bd]你聽著哆來咪的話語，心情平靜了一些，但理智沒有明顯恢復。[/color]")
			else:
				_log("[color=#adb5bd]你與哆來咪閒聊了一會兒，但這樣的安定感已難以再恢復更多理智。（恢復機會已用盡）[/color]")
			_show_house_map()
		, false, -1, "", [], Color("#cdb4db"))
		if _doremy_turned >= 5:
			var _doremy_label := "請哆來咪恢復神社結界並離開夢境"
			if _doremy_turned >= _doremy_total:
				_doremy_label = "交付全部信物已完成，請哆來咪喚醒神社並離開夢境（達成成就/POW獎勵）"
			_add_choice(_doremy_label, func(): _doremy_restore_shrine_and_complete(), false, -1, "", [], Color("#cdb4db"))

	# Movement is click-only on map blocks; keep stairs/floor movement option only
	if not event_pending:
		if cur.has("stairs_to"):
			var to_id := str(cur.get("stairs_to",""))
			var to_lm: Dictionary = lm.get(to_id, {})
			_add_choice("使用樓梯前往%s（%s）" % [str(to_lm.get("name",to_id)), str(to_lm.get("floor",""))], func(t=to_id): _house_use_stairs(t), false, -1, "", [], Color("#5f8f5b"))

	# Magic system
	if _can_attempt_spell_learning():
		_add_choice("研讀/學習法術（神祕學知識）", _show_spell_learning_menu)
	if not _known_spells().is_empty():
		_add_choice("施放法術", func(): _show_spell_cast_menu(false))

	# Medicine treatment (1 hour, needs medical equipment)
	var hp_cur := int(investigator.get("hp", 0))
	var hp_max := int(investigator.get("max_hp", 0))
	var dying := bool(investigator.get("dying", false))
	var stabilized := bool(investigator.get("temp_hp_stabilized", false))
	if _has_medical_equipment() and (hp_cur < hp_max or (dying and stabilized)):
		_add_choice("醫學治療（1小時，需醫療器材）", func():
			_player_medicine_treatment()
			if not _check_end() and not bool(combat_state.get("active", false)):
				_show_house_map()
		, false, -1, "醫學", ["__medical__"])

	# MP exhaustion: wait to recover
	if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
		_add_choice("虛弱昏睡，等待 1 小時恢復魔法值", func():
			_advance_game_time(60, "MP 耗盡昏迷休息")
			if not _check_end() and not bool(combat_state.get("active", false)):
				_show_house_map()
		)

	var _shop_prof := _shop_profile_for_location(cur_id)
	if not _shop_prof.is_empty():
		_add_choice("商店 / 交易（%s）" % str(_shop_prof.get("name", "商店")), func(): _show_shop(cur_id), false, -1, "", [], Color("#8a7a5a"))

	if not event_pending and selected_scenario_id == "whispers_fogport_drug" and _wf_ina_is_companion():
		_add_choice("和伊娜交談", _wf_ina_talk, false, -1, "", [], Color("#cdb4db"))
	if not event_pending and selected_scenario_id == "whispers_fogport_drug" and _wf_evelyn_is_companion():
		_add_choice("與艾琳交談", _wf_evelyn_talk, false, -1, "", [], Color("#cdb4db"))
	if not event_pending:
		_add_choice("隊伍編成", func(): _show_party_formation_menu(), false, -1, "", [], Color("#9ad1a3"))
	# Pause / suspend
	_add_choice("暫停調查（暫時存檔）", _suspend_investigation, false, -1, "", [], Color("#d4a017"))

	# Escape option
	var can_escape := cur_id == _house_map_escape_landmark()
	var done_count := _house_map_discovered_count()
	var total_ev := maxi(1, _house_map_total_events())
	var escape_threshold := maxi(6, int(total_ev / 3))
	if can_escape:
		var escape_label := "嘗試離開此處" if done_count >= escape_threshold else "嘗試離開此處（探索不足，風險較高）"
		_add_choice(escape_label, _house_try_escape)

func _house_move_to(target_id: String) -> void:
	if house_map_state.is_empty(): return
	if bool(house_map_state.get("event_pending", false)):
		_log("[color=#f4a261]你必須先完成當前事件，才能再次移動。[/color]")
		return
	if bool(investigator.get("unconscious", false)) or int(investigator.get("hp", 0)) <= 0:
		if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
			_log("[color=#f4a261]你因魔法值耗盡而昏迷，無法行動。需自然恢復至少 1 點 MP。[/color]")
		else:
			_log("[color=#f4a261]你目前處於昏迷/無法行動狀態。[/color]")
		_show_house_map()
		return
	var lm: Dictionary = house_map_state.get("landmarks", {})
	if not lm.has(target_id): return
	house_map_state["current"] = target_id
	house_map_state["floor"] = str(lm[target_id].get("floor","1F"))
	_log("你移動到[b]%s[/b]。" % str(lm[target_id].get("name", target_id)))
	_play_move_sfx(3)
	_advance_game_time(10, "地圖移動")
	_house_trigger_landmark_event(target_id)
	_wf_ina_maybe_chatter(target_id)
	_wf_evelyn_maybe_chatter(target_id)

func _house_use_stairs(target_id: String) -> void:
	if house_map_state.is_empty(): return
	if bool(house_map_state.get("event_pending", false)):
		_log("[color=#f4a261]你必須先完成當前事件，才能再次移動。[/color]")
		return
	if bool(investigator.get("unconscious", false)) or int(investigator.get("hp", 0)) <= 0:
		if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
			_log("[color=#f4a261]你因魔法值耗盡而昏迷，無法行動。需自然恢復至少 1 點 MP。[/color]")
		else:
			_log("[color=#f4a261]你目前處於昏迷/無法行動狀態。[/color]")
		_show_house_map()
		return
	var lm: Dictionary = house_map_state.get("landmarks", {})
	if not lm.has(target_id): return
	house_map_state["current"] = target_id
	house_map_state["floor"] = str(lm[target_id].get("floor","1F"))
	_log("你沿著樓梯前往[b]%s[/b]。" % str(lm[target_id].get("name", target_id)))
	_play_move_sfx(3)
	_advance_game_time(10, "地圖移動")
	_house_trigger_landmark_event(target_id)
	_wf_ina_maybe_chatter(target_id)
	_wf_evelyn_maybe_chatter(target_id)

func _trigger_doremy_honden_intro(lm_id: String) -> void:
	house_map_state["dream_doremy_met"] = true
	var san_before := int(investigator.get("san", 0))
	var san_max := maxi(1, int(investigator.get("max_san", san_before)))
	var san_target := clampi(san_before, 1, 99)
	var san_roll := _roll_d100()
	var san_ok := san_roll <= san_target
	_log_with_portrait("res://assets/portraits/doremy_sweet.jpg", "[b]本殿 - 夢境的引導者[/b]
你踏入本殿，空氣中瀰漫著淡淡的甜香。一名身披奇特服裝、頭戴紅色睡帽的少女靜靜飄在神龕前，身形如幻影般若隱若現，她微笑看著你，彷彿早已等候多時。")
	_log("[color=#cdb4db]你感受到來自夢境深處的注視……必須進行一次 SAN 檢定。[/color]")
	_log("[b]SAN 檢定[/b]：擲出 %d / 目標 %d → [b]%s[/b]" % [san_roll, san_target, "成功" if san_ok else "失敗"])
	if not san_ok:
		_lose_san(1, "初見哆來咪·蘇伊特")
		if _check_end():
			return
	else:
		_log("[color=#90be6d]你穩住心神，接受了眼前夢境般的存在。[/color]")
	var lines: Array[String] = [
		"「你好，歡迎來到夢境的夾縫，我一直在等你。」",
		"「我名叫哆來咪·蘇伊特，是這場夢境的引導者，簡單的說就是嚮導，你叫我哆來咪就行。」",
		"「我想你一定很疑惑，這裡是什麼地方，還有為什麼自己會在這裡。」",
		"「你所看到的這座森林和神社，其實是兩個不同時空彼此交會的錨點。在這座神社周圍佈下的結界，原本是為了阻隔兩個時空、防止它們互相接觸而引發災難的防線。」",
		"「但是由於這一邊的\"幻想\"太過強大，原本的結界就快撐不住了，你所看到神社腐朽破敗的景象，就是此處的結界不斷被這邊的幻想所侵蝕的結果。」",
		"她飄到我面前，紫紅色的眼眸直視著我，語氣轉為嚴肅：「之所以\"邀請\"你來到這個夢境，也是無可奈何，因為我們是另一邊的人，我們的能力在這裡起不了太大作用。」",
		"「唯獨夢境例外，夢境連結著所有人的潛意識與幻想，這是我們唯一能和這邊的人接觸的方法。」",
		"「而我們需要一位這邊的人作為我們的鏡像，才能干涉這個世界的事物，否則我就算想拔起這裡的一根草都沒辦法。」",
		"「也就是說，我需要你的協助，來\"打掃\"一下這座神社。」",
		"「具體的說，在這座神社各處都留著一些信物，找到這些信物帶過來，只要你能找到足夠多的信物，我就可以用信物喚醒這座神社的記憶，讓這座神社的結界重新運作，而作為回報，在事情完成之後我就能送你回到原來的世界。」"
	]
	_doremy_honden_intro_step(lines, 0, lm_id)

func _doremy_honden_intro_step(lines: Array, idx: int, lm_id: String, sub_idx: int = 0) -> void:
	if _check_end():
		return
	if idx >= lines.size():
		_log("[color=#cdb4db]哆來咪·蘇伊特靜靜飄回神龕旁，等待你帶回神社的信物。[/color]")
		_show_house_map()
		return
	var line := str(lines[idx])
	var pieces: Array[String] = _split_text_on_closing_quotes(line)
	if sub_idx >= pieces.size():
		_doremy_honden_intro_step(lines, idx + 1, lm_id, 0)
		return
	_log_with_portrait("res://assets/portraits/doremy_sweet.jpg", "[color=#cdb4db]%s[/color]" % pieces[sub_idx])
	_clear_choices()
	var has_more_piece := sub_idx < pieces.size() - 1
	var next_label := "繼續" if (has_more_piece or idx < lines.size() - 1) else "結束"
	_add_choice(next_label, func(_more=has_more_piece, _si=sub_idx):
		if _more:
			_doremy_honden_intro_step(lines, idx, lm_id, _si + 1)
		else:
			_advance_game_time(1, "與NPC對話")
			_doremy_honden_intro_step(lines, idx + 1, lm_id, 0)
	)


func _doremy_restore_shrine_and_complete() -> void:
	var turned_in := _ancient_shrine_relic_turned_in_count()
	var carried := _ancient_shrine_relic_carried_count()
	var total := _ancient_shrine_relic_defs().size()
	if turned_in < 5:
		if carried > 0 and (turned_in + carried) >= 5:
			_log("[color=#f4a261]你身上還有信物尚未交付給哆來咪。請先交付信物。[/color]")
		else:
			_log("[color=#f4a261]信物還不夠，至少需要交付 5 件。[/color]")
		_show_house_map()
		return
	house_map_state["dream_seal_restored_by_doremy"] = true
	house_map_state["dream_seal_active"] = false
	_log_with_portrait("res://assets/portraits/doremy_sweet.jpg", "[b]哆來咪·蘇伊特接納信物的記憶[/b]
[color=#cdb4db]「很好……有了這些信物，我就能喚醒神社殘留的記憶。」[/color]")
	_log("信物的記憶在哆來咪掌中浮起，化作柔和的光點，流入本殿的神龕與梁柱之間。腐朽的神社彷彿吐出一口長久被壓抑的氣息，外圍的結界重新編織，阻隔了兩個時空的侵蝕。")
	if turned_in >= total:
		investigator["ancient_shrine_all_relics_unlocked"] = true
		investigator["pow_growth_eligible"] = true
		_unlock_achievement("ancient_shrine_all_relics", "古社幽夢：收集全部信物")
		_log("[b][color=#f4d35e]你已交付全部神社信物！[/color][/b] 神社的記憶完整甦醒，結界穩固如初。")
		_log("[color=#90be6d]獲得獎勵：幕間意志（POW）成長檢定資格 + 成就「神社記憶歸還」。[/color]")
	else:
		_log("[color=#90be6d]你已交付足夠的信物（%d/%d），神社結界重新運作。[/color]" % [turned_in, total])
		_log("[color=#adb5bd]若交付全部 8 件信物，可獲得 POW 成長獎勵與成就。[/color]")
	var _skills: Dictionary = investigator.get("skills", {})
	var _myth_old := int(_skills.get("神祕學見聞", _skill_value("神祕學見聞")))
	var _myth_new := mini(99, _myth_old + 5)
	_skills["神祕學見聞"] = _myth_new
	investigator["skills"] = _skills
	_log("[color=#90be6d]完成哆來咪的委託，你對夢境與神祕的理解加深了（神祕學見聞 %d -> %d）。[/color]" % [_myth_old, _myth_new])
	_show_ancient_shrine_outro()

func _house_trigger_landmark_event(lm_id: String) -> void:
	# 移動時觸發所在地標的一個事件
	_house_investigate(lm_id, true)

func _house_investigate(lm_id: String, from_move: bool = false, category: String = "investigate") -> void:
	if house_map_state.is_empty(): return
	if bool(investigator.get("unconscious", false)) or int(investigator.get("hp", 0)) <= 0:
		if not from_move:
			if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
				_log("[color=#f4a261]你因魔法值耗盡而昏迷，無法行動。需自然恢復至少 1 點 MP。[/color]")
			else:
				_log("[color=#f4a261]你目前處於昏迷/無法行動狀態，無法行動。[/color]")
		_show_house_map()
		return
	var lm: Dictionary = house_map_state.get("landmarks", {})
	var lmd: Dictionary = lm.get(lm_id, {})
	if category == "investigate" and bool(lmd.get("needs_light", false)) and not _has_light_source():
		_log("[color=#f4a261]%s 漆黑無光。你需要光源（如手電筒、蠟燭、打火機）才能調查此地點。[/color]" % str(lmd.get("name","這裡")))
		_show_house_map()
		return
	if selected_scenario_id == "ancient_shrine_dream" and lm_id == "honden":
		if not bool(house_map_state.get("dream_doremy_met", false)):
			_show_house_map(true)
			_trigger_doremy_honden_intro(lm_id)
			return
	if selected_scenario_id == "whispers_fogport_drug":
		if _wf_should_trigger_location_entry(lm_id):
			_show_house_map(true)
			_wf_trigger_location_entry(lm_id)
			return
	if from_move:
		if selected_scenario_id == "whispers_fogport_drug" and _wf_try_random_move_encounter(lm_id):
			return
		_show_house_map()
		return
	var triggered: Dictionary = house_map_state.get("triggered", {})
	var tr: Array = triggered.get(lm_id, [])
	var available: Array = _house_available_events(lm_id, category)
	if available.is_empty():
		match category:
			"chat":
				_log("這裡目前沒有可聊天的對象。")
			"quest":
				_log("這裡目前沒有可進行的任務/互動。")
			_:
				_log("這個地點已沒有新發現。")
		_show_house_map()
		return
	var _open_event := func(pick: Dictionary) -> void:
		var eid2 := str(pick.get("id",""))
		_show_house_map(true)
		_log("[b]%s - %s[/b]
%s" % [str(lmd.get("name","")), str(pick.get("title","事件")), str(pick.get("text",""))])

		var options: Array = pick.get("options", [])
		if options.is_empty():
			# backward compat: single effect
			if _house_event_category(pick) != "chat":
				if not tr.has(eid2):
					tr.append(eid2)
					triggered[lm_id] = tr
					house_map_state["triggered"] = triggered
			var eff = pick.get("effect", null)
			if eff is Callable:
				(eff as Callable).call()
			if _check_end():
				return
			_show_house_map()
			return

		_clear_choices()
		_log("[color=#adb5bd]請選擇你的行動：[/color]")
		for i in range(options.size()):
			var opt: Dictionary = options[i]
			var otext := str(opt.get("text", "選項%d" % (i+1)))
			var ocb = func(o=opt):
				var rtext := str(o.get("result_text", ""))
				if rtext != "":
					_log_with_portrait(_get_investigator_portrait(), rtext)
				if not _is_leave_option(o) and _house_event_category(pick) != "chat":
					if not tr.has(eid2):
						tr.append(eid2)
						triggered[lm_id] = tr
						house_map_state["triggered"] = triggered
				var eff2 = o.get("effect", null)
				if eff2 is Callable:
					(eff2 as Callable).call()
				if _check_end():
					return
				if bool(combat_state.get("active", false)):
					return
				_fog_house_check_cult_intel_achievement()
				if bool(house_map_state.get("suppress_house_map_once", false)):
					house_map_state["suppress_house_map_once"] = false
					return
				_show_house_map()
			_add_choice(otext, ocb, false, 0, str(opt.get("check", "")), opt.get("req_items", []), opt.get("accent", Color("#4f7899")))

	if available.size() == 1:
		_open_event.call(available[0])
		return

	# 多個可互動事件：全部列出，不隨機抽選
	_show_house_map(true)
	_log("[color=#adb5bd]此地點有多個可互動項目，請選擇：[/color]")
	_clear_choices()
	for e in available:
		var ev: Dictionary = e
		var title := str(ev.get("title", "互動"))
		_add_choice(title, func(p=ev): _open_event.call(p), false, -1, "", [], Color("#4f7899"))
	_add_choice("返回", func(): _show_house_map(), false, -1, "", [], Color("#777777"))

func _house_event_category(e: Dictionary) -> String:
	var cat := str(e.get("category", "")).strip_edges().to_lower()
	if cat in ["chat", "talk", "npc", "dialogue"]:
		return "chat"
	if cat in ["quest", "mission", "task"]:
		return "quest"
	if cat in ["investigate", "investigation", "search"]:
		return "investigate"
	var eid := str(e.get("id", "")).to_lower()
	var title := str(e.get("title", ""))
	var text := str(e.get("text", ""))
	var blob := "%s %s %s" % [eid, title, text]
	if ("talk" in eid) or ("chat" in eid) or ("對話" in blob) or ("交談" in blob) or ("閒聊" in blob):
		return "chat"
	if ("quest" in eid) or ("任務" in blob) or ("中和劑" in blob) or ("注射" in blob) or ("委託" in blob):
		return "quest"
	return "investigate"

func _house_available_events(lm_id: String, category: String = "investigate") -> Array:
	var lm: Dictionary = house_map_state.get("landmarks", {})
	var lmd: Dictionary = lm.get(lm_id, {})
	var events: Array = lmd.get("events", [])
	var triggered: Dictionary = house_map_state.get("triggered", {})
	var tr: Array = triggered.get(lm_id, [])
	var available: Array = []
	for e in events:
		if _house_event_category(e) != category:
			continue
		if e.has("visible_if"):
			var vif = e.get("visible_if")
			var vis_ok := true
			if vif is Callable:
				vis_ok = bool((vif as Callable).call())
			elif vif is bool:
				vis_ok = bool(vif)
			if not vis_ok:
				continue
		var eid := str(e.get("id",""))
		var is_triggered := tr.has(eid)
		var repeat_ok := false
		if is_triggered and e.has("repeat_until"):
			var ru = e.get("repeat_until")
			var cond_met := false
			if ru is Callable:
				cond_met = bool((ru as Callable).call())
			elif ru is String:
				cond_met = bool(investigator.get(str(ru), false))
			elif ru is Dictionary:
				var all_met := true
				for k in (ru as Dictionary).keys():
					var ks := str(k)
					var expected = (ru as Dictionary).get(k)
					if ks.begins_with("house_state:"):
						var hk := ks.substr("house_state:".length())
						if bool(house_map_state.get(hk, false)) != bool(expected):
							all_met = false
							break
					else:
						if bool(investigator.get(ks, false)) != bool(expected):
							all_met = false
							break
				cond_met = all_met
			repeat_ok = not cond_met
		if (not is_triggered) or repeat_ok:
			available.append(e)
	return available
func _is_leave_option(opt: Dictionary) -> bool:
	if bool(opt.get("leave", false)):
		return true
	var t := str(opt.get("text", "")).strip_edges()
	if t == "離開" or t == "先離開":
		return true
	if t.begins_with("離開") or t.begins_with("先離開"):
		return true
	return false

func _fog_house_seal_broken() -> bool:
	if selected_scenario_id != "fog_harbor_house":
		return true
	if not bool(house_map_state.get("seal_active", false)):
		return true
	return bool(house_map_state.get("seal_circle_broken", false)) or bool(house_map_state.get("seal_spell_broken", false))

func _fog_house_cult_clue_defs() -> Array[Dictionary]:
	return [
		{"flag":"clue_symbol", "name":"奇怪符號殘頁", "desc":"相簿殘頁邊角的奇怪符號，與教團儀式有關。"},
		{"flag":"clue_ritual", "name":"儀式筆記線索", "desc":"關於召喚、封印或儀式的筆記內容。"},
		{"flag":"house_seal_clue", "name":"結界符文線索", "desc":"與封鎖舊屋結界相關的符文或低語線索。"},
		{"flag":"house_heard_name", "name":"牆後低語人名", "desc":"牆後低語中聽到的零碎人名。"},
		{"flag":"house_cult_invitation", "name":"教團邀請函", "desc":"一封寫給『夜梟聚會』的邀請函，署名是神祕教團。"},
		{"flag":"house_cult_roster", "name":"教團名冊殘頁", "desc":"記錄成員代號與聚會日期的名冊殘頁。"},
		{"flag":"house_cult_relic", "name":"教團聖物印記", "desc":"刻有教團徽記的聖物或印記。"}
	]

func _fog_house_cult_clue_count() -> int:
	var n := 0
	for d in _fog_house_cult_clue_defs():
		if bool(investigator.get(str(d.get("flag","")), false)):
			n += 1
	return n

func _fog_house_cult_intel_unlocked() -> bool:
	return bool(investigator.get("fog_house_cult_intel_unlocked", false))

func _fog_house_check_cult_intel_achievement() -> void:
	if selected_scenario_id != "fog_harbor_house":
		return
	if _fog_house_cult_intel_unlocked():
		return
	var needed := 4
	var count := _fog_house_cult_clue_count()
	if count < needed:
		return
	investigator["fog_house_cult_intel_unlocked"] = true
	investigator["pow_growth_eligible"] = true
	var got: Array[String] = []
	for d in _fog_house_cult_clue_defs():
		if bool(investigator.get(str(d.get("flag","")), false)):
			got.append(str(d.get("name","")))
	_log("[b][color=#f4d35e]特殊成就達成：拼湊神祕教團情報[/color][/b]")
	_log("你將收集到的線索拼湊起來：%s。" % "、".join(got))
	_log("你推斷出舊屋曾是某個神祕教團的聚會據點，他們以儀式、符文與封印隱藏活動，並在屋內留下名冊、邀請函與聖物印記。這份情報足以揭露教團的存在。")
	_log("[color=#90be6d]達成舊屋劇本特殊成就！你獲得幕間「意志（POW）成長檢定」獎勵資格。[/color]")
	_unlock_achievement("fog_house_cult_intel", "詭屋異夢")

func _fog_house_cult_clue_progress_text() -> String:
	var count := _fog_house_cult_clue_count()
	var needed := 4
	if _fog_house_cult_intel_unlocked():
		return "神祕教團情報：已拼湊（%d/%d）" % [count, _fog_house_cult_clue_defs().size()]
	return "神祕教團情報：%d/%d（達到 %d 可拼湊）" % [count, _fog_house_cult_clue_defs().size(), needed]

func _fog_house_can_cast_break_seal() -> bool:
	if selected_scenario_id != "fog_harbor_house":
		return false
	if bool(house_map_state.get("seal_spell_broken", false)) or bool(house_map_state.get("seal_circle_broken", false)):
		return true
	# has spellbook knowledge or knows the spell/method
	if bool(investigator.get("house_break_seal_book", false)):
		return true
	# if learned a relevant spell in spell system (guardian_seal not the same, but allow ward/banish-like knowledge)
	for sid in _known_spells():
		var sp := _get_spell(str(sid))
		var cat := str(sp.get("category", ""))
		var nm := str(sp.get("name", ""))
		if cat.find("防護") != -1 or cat.find("驅逐") != -1 or nm.find("結界") != -1 or nm.find("破除") != -1:
			return true
	return false

func _fog_house_cast_break_seal() -> void:
	if _fog_house_seal_broken():
		_log("結界已經被破除了。")
		_show_house_map()
		return
	var can := _fog_house_can_cast_break_seal()
	if not can:
		_log("[color=#f4a261]你還不知道如何施法破除結界。也許需要找到相關的魔法書或線索。[/color]")
		_show_house_map()
		return
	var cost_mp := 6
	var cost_san := 1
	_log("你嘗試施法破除封鎖舊屋的結界……")
	# allow spending MP, can burn HP
	if not _spend_mp(cost_mp, "破除結界法術", true):
		_show_house_map()
		return
	_lose_san(cost_san, "施法破除結界")
	if _check_end():
		return
	var skill_val := maxi(_skill_value("神祕學見聞"), int(investigator.get("attrs", {}).get("POW", 50)))
	var roll := _roll_d100()
	var target := clampi(skill_val, 5, 95)
	var ok := roll <= target
	_log("[b]破除結界檢定（神祕學見聞/POW）[/b]：擲出 %d / 目標 %d → %s" % [roll, target, "成功" if ok else "失敗"])
	if ok:
		house_map_state["seal_spell_broken"] = true
		house_map_state["seal_active"] = false
		_log("[b][color=#90be6d]結界符文碎裂，封鎖大門與窗戶的無形力量消散了！你現在可以離開舊屋。[/color][/b]")
	else:
		_log("[color=#f4a261]法術未能完全破除結界，你感到魔力反噬，但仍可再嘗試。[/color]")
		_lose_hp(1, "結界反噬")
		if _check_end():
			return
	_show_house_map()

func _fog_house_break_circle() -> void:
	if _fog_house_seal_broken():
		_log("結界已經被破除了。")
		_show_house_map()
		return
	if not bool(investigator.get("house_found_seal_circle", false)):
		_log("[color=#f4a261]你尚未找到封鎖舊屋的魔法陣。[/color]")
		_show_house_map()
		return
	if not bool(investigator.get("house_has_circle_incantation", false)):
		_log("[color=#f4a261]你已找到魔法陣，但還不知道破壞它的簡易咒語。也許可以在書房找到線索。[/color]")
		_show_house_map()
		return
	_log("你照著書房找到的簡易咒語，開始破壞封鎖舊屋的魔法陣……")
	# 簡易咒語破陣：直接唸誦，承受一次精神衝擊
	_lose_san(1, "唸誦破陣咒語的精神衝擊")
	if _check_end():
		return
	house_map_state["seal_circle_broken"] = true
	house_map_state["seal_active"] = false
	_log("[b][color=#90be6d]你唸出簡易咒語，魔法陣符文逐一熄滅！封鎖大門與窗戶的結界隨之崩解。你現在可以離開舊屋。[/color][/b]")
	_show_house_map()

func _ancient_shrine_relic_defs() -> Array:
	return [
		{"id":"shrine_relic_gohei", "name":"泛黃的舊御幣（祓除之杖）"},
		{"id":"shrine_relic_shimenawa", "name":"鬆脫的注連繩結（境界的標記）"},
		{"id":"shrine_relic_ema", "name":"積灰的賽錢箱木牌（信仰的錨點）"},
		{"id":"shrine_relic_ribbon", "name":"褪色蝴蝶結（巫女的記憶）"},
		{"id":"shrine_relic_sake_cup", "name":"缺口的素燒酒盞（宴會的餘溫）"},
		{"id":"shrine_relic_sakura_petal", "name":"陳舊的御守(願望的象徵)"},
		{"id":"shrine_relic_spirit_tablet", "name":"無名的焦黑神主牌（遺忘的信仰）"},
		{"id":"shrine_relic_yin_yang_orb", "name":"失去光澤的陰陽玉（鎮社之寶）"}
	]

func _ancient_shrine_relics_turned_in() -> Array:
	var arr = house_map_state.get("dream_relics_turned_in", [])
	if not (arr is Array):
		arr = []
	return arr

func _ancient_shrine_relic_turned_in_count() -> int:
	return _ancient_shrine_relics_turned_in().size()

func _ancient_shrine_relic_carried_count() -> int:
	var n := 0
	for d in _ancient_shrine_relic_defs():
		var rid := str(d.get("id",""))
		if _has_item(rid) and not _ancient_shrine_relics_turned_in().has(rid):
			n += 1
	return n

func _ancient_shrine_relic_total_obtained() -> int:
	var n := 0
	var turned: Array = _ancient_shrine_relics_turned_in()
	for d in _ancient_shrine_relic_defs():
		var rid := str(d.get("id",""))
		if turned.has(rid) or _has_item(rid):
			n += 1
	return n

func _ancient_shrine_relic_count() -> int:
	return _ancient_shrine_relic_total_obtained()

func _ancient_shrine_has_all_relics() -> bool:
	return _ancient_shrine_relic_turned_in_count() >= _ancient_shrine_relic_defs().size()

func _ancient_shrine_relic_progress_text() -> String:
	var defs := _ancient_shrine_relic_defs()
	var carried: Array[String] = []
	var turned: Array[String] = []
	var turned_arr: Array = _ancient_shrine_relics_turned_in()
	for d in defs:
		var rid := str(d.get("id",""))
		var nm := str(d.get("name",""))
		if turned_arr.has(rid):
			turned.append(nm)
		elif _has_item(rid):
			carried.append(nm)
	var total := defs.size()
	var tcount := turned_arr.size()
	var ccount := carried.size()
	var txt := "神社信物：已交付 %d/%d，隨身攜帶 %d/%d" % [tcount, total, ccount, total]
	if not turned.is_empty():
		txt += "\n已交付：" + "、".join(turned)
	if not carried.is_empty():
		txt += "\n隨身攜帶：" + "、".join(carried)
	return txt

func _ancient_shrine_turn_in_carried_relics() -> Array[String]:
	_ensure_inventory_state()
	var items: Array = investigator.get("items", [])
	var turned: Array = _ancient_shrine_relics_turned_in()
	var newly: Array[String] = []
	for d in _ancient_shrine_relic_defs():
		var rid := str(d.get("id",""))
		if turned.has(rid):
			continue
		if items.has(rid):
			items.erase(rid)
			turned.append(rid)
			newly.append(str(d.get("name","")))
	investigator["items"] = items
	house_map_state["dream_relics_turned_in"] = turned
	_sync_selected_investigator_save()
	return newly

func _dream_seal_broken() -> bool:
	if selected_scenario_id != "ancient_shrine_dream":
		return true
	if not bool(house_map_state.get("dream_seal_active", false)):
		return true
	# Legacy save compatibility: old ritual/spell flags count as broken.
	return bool(house_map_state.get("dream_seal_broken_by_ritual", false)) or bool(house_map_state.get("dream_seal_broken_by_spell", false)) or bool(house_map_state.get("dream_seal_restored_by_doremy", false))

func _house_try_escape() -> void:
	if house_map_state.is_empty(): return
	var place := _house_map_title()
	_clear_choices()

	# Fog harbor house: barrier must be broken before leaving
	if selected_scenario_id == "fog_harbor_house" and not _fog_house_seal_broken():
		_log("[b]大門與窗戶被結界封鎖[/b]：你無法直接離開%s。你必須先破除結界。" % place)
		_log("[color=#adb5bd]可行方法：在二樓書房找到破壞魔法陣的簡易咒語，或取得破除結界的魔法書/知識後自行施法破除。[/color]")
		if bool(investigator.get("house_found_seal_circle", false)):
			if bool(investigator.get("house_has_circle_incantation", false)):
				_add_choice("唸誦簡易咒語破壞魔法陣", _fog_house_break_circle, false, -1, "SAN")
			else:
				_add_choice("破壞已發現的魔法陣（需要書房的簡易咒語）", _fog_house_break_circle, true, -1, "SAN")
		if _fog_house_can_cast_break_seal():
			_add_choice("施法破除結界（消耗 MP/SAN）", _fog_house_cast_break_seal, false, -1, "神祕學見聞")
		_add_choice("返回原來的介面", _show_house_map, false, 0)
		return
	if selected_scenario_id == "ancient_shrine_dream" and not _dream_seal_broken():
		_log("[b]夢境結界封鎖[/b]：你走向鳥居外的森林，但無形的結界將你推回。你必須先讓神社結界重新運作，才能離開這場幽夢。")
		_log("[color=#adb5bd]可行方法：在神社各處尋找信物，將足夠的信物交給本殿的哆來咪·蘇伊特，由她喚醒神社記憶並恢復結界。[/color]")
		_log("[color=#cdb4db]%s[/color]" % _ancient_shrine_relic_progress_text())
		_add_choice("返回原來的介面", _show_house_map, false, 0)
		return
	if selected_scenario_id == "whispers_fogport_drug":
		if bool(house_map_state.get("wf_ritual_stopped", false)):
			_wf_resolve_ending_after_ritual()
			return
		_log("[b]離開夜梟鎮？[/b] 滿月將至，蒼白之露仍在流通。若現在離開，你將無法阻止靜謐之家的儀式。")
		_add_choice("仍然離開（放棄調查）", func():
			_end_game(false, "你選擇離開夜梟鎮。數日後，滿月之下的新聞再也沒有傳出。[b]結局：放棄調查[/b]")
		)
		_add_choice("返回原來的介面", _show_house_map, false, 0)
		return

	var done_count := _house_map_discovered_count()
	var total_ev := maxi(1, _house_map_total_events())
	var min_escape := maxi(6, int(total_ev / 3))
	var good_escape := maxi(12, int(total_ev * 2 / 3))
	if done_count < min_escape:
		_log("你試圖離開%s，但你對此地異象了解太少，恐懼與疑惑拖住了腳步。" % place)
		var r := _check("DEX")
		if r.success and done_count >= maxi(3, int(min_escape / 2)):
			_log("你勉強找到路衝出出口，但仍覺得有什麼跟在身後。")
			_end_game(true, "你衝出%s，冷風打在臉上。你活著離開了，但此地真相仍有許多未解。[b]結局：勉強逃離[/b]" % place)
			return
		else:
			_lose_san(1, "逃離失敗的恐慌")
			_log("你未能成功離開，只能退回。")
			if _check_end(): return
			_add_choice("返回原來的介面", _show_house_map, false, 0)
			return
	# enough exploration - allow escape check
	if done_count < good_escape:
		var r1 := _check("DEX")
		if r1.success:
			_end_game(true, "你帶著零碎線索逃出%s。你活著離開了，但心中仍留有陰影。[b]結局：倉促逃離[/b]" % place)
		else:
			_lose_san(1, "逃離時的驚險")
			if _check_end(): return
			_end_game(true, "你在驚險中逃出%s，雖然狼狽，但總算保住性命。[b]結局：驚險逃離[/b]" % place)
		return
	var r2 := _check_with_companion("DEX")
	if r2.success:
		_end_game(true, "你掌握了足夠線索，在恐懼吞沒你之前衝出%s。異象在身後退去，但你終於逃離。[b]結局：調查後逃離[/b]" % place)
	else:
		_lose_san(rng.randi_range(0,1), "逃離時的驚險")
		_lose_hp(rng.randi_range(0,1), "逃離時擦傷")
		if _check_end(): return
		_end_game(true, "你在混亂中撞開出口逃出%s。你受了點傷，但總算活著離開。[b]結局：驚險逃離[/b]" % place)
func _show_ancient_shrine_outro() -> void:
	if intro_overlay == null:
		escaped = true
		_clear_unused_scenario_key_items()
		_enter_interlude()
		return
	intro_busy = false
	intro_finish_mode = "ancient_shrine_outro"
	intro_image_paths = {
		1: "res://assets/portraits/ancient_shrine_outro_cast.jpg",
		2: "res://assets/portraits/ancient_shrine_outro_shrine.jpg",
		3: "res://assets/portraits/ancient_shrine_outro_farewell.jpg"
	}
	intro_image_index = 0
	intro_segment_index = 0
	intro_segments_quote_split = false
	intro_segments = [
		{"text": "當你把最後一件信物交到哆來咪手上時，哆來咪的四周開始浮現出色彩鮮活的夢境泡影，你看見她的身影不再虛無飄渺，輪廓逐漸變得明顯。", "image": 1},
		{"text": "「你做到了呢，夢境的旅人。」「屬於這座神社的『記憶』與『夢想』，已經十分足夠了。」", "image": 1},
		{"text": "「接下來，就交給我吧——『夢符「捕夢網」』。」", "image": 1, "whiteout_after": true},
		{"text": "你看到周遭漂浮的夢境泡影凝縮成一個光彩奪目的光球，然後光球迸裂，一股溫暖而磅礴的靈力以本殿為中心，如潮水般向整座神社擴散開來！", "image": 1},
		{"text": "你驚訝地走出本殿，站在緣側上望向四周，只見眼前這座原本殘破不堪的廢墟正在以肉眼可見的速度「重生」。", "image": 1},
		{"text": "原本脆化呻吟的木造走廊與梁柱，在流光的撫觸下恢復了溫潤厚實的木色，屋瓦重新變得整齊堅固。", "image": 1},
		{"text": "門口那只龜裂的賽錢箱煥然一新，注連繩變得飽滿潔白，破敗的鳥居也重新煥發出莊嚴的朱紅色光澤。", "image": 1, "switch_after": 2},
		{"text": "壓抑的濃霧與詭異的靜謐徹底消散，夜風中傳來清脆的鈴鐺聲與蟲鳴聲，雖然肉眼看不到，但你可以感覺到哆來咪所說的結界已再次壟罩此處。", "image": 2},
		{"text": "「這才是『博麗神社』原本該有的樣子。」哆來咪不知何時走到了我身旁，臉上掛著滿意的笑容。", "image": 2, "switch_after": 3},
		{"text": "「多虧了你的幫忙，我們終於可以踏出第一步了，作為約定，現在我會為你打開回到原來世界的通道。」", "image": 3},
		{"text": "「當然，這只是個開始，接下來你或者其他的\"鏡像\"可能會面對比這裡險惡十倍百倍的考驗，而這個夢境，將來或許可以提供你一些幫助或指引。」哆來咪抬手，在面前的空氣中輕輕一撥，一扇散發著柔和白光的夢境之門隨即浮現。", "image": 3},
		{"text": "她對我行了一個優雅的謝禮，「那麼再會了，親愛的旅人，願你今晚能睡個好覺。」", "image": 3, "end_after": true}
	]
	if main_v: main_v.visible = false
	if title_screen: title_screen.visible = false
	if creation_screen: creation_screen.visible = false
	_clear_choices()
	_set_intro_image(1)
	intro_image.modulate.a = 1.0
	if intro_whiteout != null:
		intro_whiteout.visible = false
		intro_whiteout.color = Color(1, 1, 1, 0)
	intro_overlay.visible = true
	intro_overlay.modulate.a = 0.0
	intro_dialog_text.text = ""
	intro_hint_label.text = "點擊畫面繼續（按住 Ctrl 加速）"
	var tw := create_tween()
	tw.tween_property(intro_overlay, "modulate:a", 1.0, 0.15 if Input.is_key_pressed(KEY_CTRL) else 0.8)
	await tw.finished
	_show_intro_segment(0)

func _show_ancient_shrine_intro() -> void:
	if intro_overlay == null:
		_init_ancient_shrine_dream_map()
		_show_house_map()
		return
	intro_busy = false
	intro_finish_mode = "ancient_shrine_intro"
	intro_image_paths = {
		1: "res://assets/portraits/ancient_shrine_intro_forest.jpg",
		2: "res://assets/portraits/ancient_shrine_intro_shrine.jpg"
	}
	intro_image_index = 0
	intro_segment_index = 0
	intro_segments_quote_split = false
	intro_segments = [
		{"text": "不知是夢還是現實，你一個人意識矇矓的走在夜晚濃霧籠罩的森林小徑上。", "image": 1},
		{"text": "四周的老樹高聳入雲，枝葉交錯遮蔽了大部分的月光，腳下踩著鬆軟潮濕的落葉與泥土，奇異地聽不見半點蟲鳴鳥叫，彷彿整座森林都陷入了永恆的沉睡。", "image": 1},
		{"text": "如果是平時，置身這陰森的環境應該會讓你感到膽寒，然而此時比起恐懼你心中更多的是好奇，你非常想知道這條小徑究竟會引領你前往何處。", "image": 1, "switch_after": 2},
		{"text": "不知走了多久，前方的迷霧微微散開，一段長滿滑膩青苔、因歲月侵蝕而顯得歪斜不齊的古老石階出現在眼前。", "image": 2},
		{"text": "石階的盡頭，矗立著一座油漆剝落、斑駁褪色的破敗鳥居，在昏暗的月色下投射出孤寂而神祕的剪影。", "image": 2},
		{"text": "穿過鳥居往裡望去，便是一座年久失修、在夜風中顯得搖搖欲墜的荒廢木造神社。", "image": 2},
		{"text": "就在你停下腳步、猶豫著是否該踏入這片陌生領域的瞬間，一陣如水波般輕柔卻無比清晰的女性聲音，毫無預警地直接在我腦海深處響起：", "image": 2},
		{"text": "「……夢境的旅人啊，請別害怕。」", "image": 2},
		{"text": "那聲音清澈而溫柔，卻又蘊含著能讓人信服的力量，彷彿跨越了遙遠的夢境邊界傳遞而來。", "image": 2},
		{"text": "「……穿過鳥居、順著石階上來吧。我在神社的正殿等著你……請一定要過來，我需要你的協助……。」", "image": 2},
		{"text": "聲音隨著夜風漸漸消散，只留下微弱的餘韻在耳畔迴盪。", "image": 2, "end_after": true},
	]
	if main_v: main_v.visible = false
	if title_screen: title_screen.visible = false
	if creation_screen: creation_screen.visible = false
	_clear_choices()
	_set_intro_image(1)
	intro_image.modulate.a = 1.0
	if intro_whiteout != null:
		intro_whiteout.visible = false
		intro_whiteout.color = Color(1, 1, 1, 0)
	intro_overlay.visible = true
	intro_overlay.modulate.a = 0.0
	intro_dialog_text.text = ""
	intro_hint_label.text = "點擊畫面繼續（按住 Ctrl 加速）"
	var tw := create_tween()
	tw.tween_property(intro_overlay, "modulate:a", 1.0, 0.15 if Input.is_key_pressed(KEY_CTRL) else 0.8)
	await tw.finished
	_show_intro_segment(0)

func _show_whispers_fogport_drug_intro() -> void:
	if intro_overlay == null:
		_init_whispers_fogport_drug_map()
		_show_house_map()
		return
	intro_busy = false
	intro_finish_mode = "whispers_fogport_drug_intro"
	intro_image_paths = {
		1: "res://assets/portraits/wf_intro_hospital_gate.jpg"
	}
	intro_image_index = 0
	intro_segment_index = 0
	intro_segments_quote_split = false
	intro_segments = [
		{"text": "十一月的冷風捲著枯黃的落葉，拍打著夜梟鎮斑駁的柏油街道。時間明明是早上，天色卻已陰沉得像是傍晚，鎮上的老鐘樓傳來幾聲低沉的報時鐘響，在空蕩的街區裡迴盪出幾分孤寂。", "image": 1},
		{"text": "昨天深夜，你接到學生時代的老友艾琳·卡特醫生的來電。", "image": 1},
		{"text": "你感覺到她在電話裡的聲音似乎帶著一絲緊張與疲憊，顯然不是打電話來敘舊的。", "image": 1},
		{"text": "「……我就長話短說了，我碰到了一點工作上的麻煩，因為這事不太合乎醫院裡的工作規範，加上我最近太忙沒辦法親自處理，所以我需要你的幫忙。」", "image": 1},
		{"text": "她並沒有在電話裡透露太多細節，只與你約好今天早上在她的診療室碰面。", "image": 1},
		{"text": "你拉緊了大衣領口，停下腳步。面前這棟建築，便是艾琳的工作場所「夜梟鎮立綜合醫院」。", "image": 1, "end_after": true}
	]
	if main_v: main_v.visible = false
	if title_screen: title_screen.visible = false
	if creation_screen: creation_screen.visible = false
	_clear_choices()
	_set_intro_image(1)
	intro_image.modulate.a = 1.0
	if intro_whiteout != null:
		intro_whiteout.visible = false
		intro_whiteout.color = Color(1, 1, 1, 0)
	intro_overlay.visible = true
	intro_overlay.modulate.a = 0.0
	intro_dialog_text.text = ""
	intro_hint_label.text = "點擊畫面繼續（按住 Ctrl 加速）"
	var tw := create_tween()
	tw.tween_property(intro_overlay, "modulate:a", 1.0, 0.15 if Input.is_key_pressed(KEY_CTRL) else 0.8)
	await tw.finished
	_show_intro_segment(0)

func _show_wf_black_market_ina_scene() -> void:
	if intro_overlay == null:
		_show_house_map()
		return
	intro_busy = false
	intro_finish_mode = "wf_black_market_ina_scene"
	intro_image_paths = {
		1: "res://assets/portraits/wf_black_market_ina_taine.jpg"
	}
	intro_image_index = 0
	intro_segment_index = 0
	intro_segments_quote_split = false
	intro_segments = [
		{"text": "　你們穿梭在城中區的黑市，伊娜帶領你轉進一處不起眼的狹小巷弄，顯然這裡是只有少數人知道的秘密交易地點。\n你有些疑惑一個女大學生怎麼會知道這種地方，伊娜明白你的心思，說道「我們所要找的人叫『泰妮』，她是這裡的黑市商人，事實上，我之所以被警察逮捕，就是泰妮去通風報信的。」", "image": 1},
		{"text": "伊娜看你一臉錯愕的表情，繼續解釋道：「我之所以認識泰妮，是因為她也曾加入『靜謐之家』，跟我一樣算是新人，聚會時經常碰面，那時候她表現得非常友善，我們很快就變熟了。」\n「她總是表現的非常虔誠，每次集體試藥都表現得比誰都狂熱。但其實，我無意間撞見過她把發下來的藥水偷偷吐進袖口的暗袋裡，不像我，她根本沒中毒。」", "image": 1},
		{"text": "伊娜深吸了一口氣，聲音壓得更低：「後來我偷偷跟蹤她的行跡，發現她的真實身分是這座鎮上的黑市商人。她混進『靜謐之家』根本不是為了尋求什麼心靈體驗，而是盯上了『蒼白之露』在地下市場的暴利——她想偷出配方，自己大量生產、倒賣給外地的毒販。」", "image": 1},
		{"text": "「接下來的事情你應該也知道，我打算脫離教團的掌控，我以保守她的秘密做交換，拜託她掩護我逃亡。」\n「我知道找她幫忙很危險，但那時我也是走投無路了，接下來你應該也猜到，她轉頭就把我出賣了。她滿腦子只有生意和利潤，對什麼救人、揭發教團根本沒興趣。」", "image": 1},
		{"text": "「但泰妮是個聰明人，她只做穩賺不賠的買賣。如果我們把艾琳醫生的研究報告給她看，讓她明白這東西會把所有買家都變成廢人，甚至連她自己都會被牽連進去，她就一定會放棄生產配方的念頭。為了自保、或許她會反過來幫助我們。」", "image": 1},
		{"text": "「她手上有不少監聽或跟蹤設備，甚至連炸藥都能弄到手，要對抗教團，我們會需要這些東西。」\n「等會見到她，由我先開口穩住她，報告的細節就交給你來說明了。」", "image": 1, "end_after": true}
	]
	if main_v: main_v.visible = false
	if title_screen: title_screen.visible = false
	if creation_screen: creation_screen.visible = false
	_clear_choices()
	_set_intro_image(1)
	intro_image.modulate.a = 1.0
	if intro_whiteout != null:
		intro_whiteout.visible = false
		intro_whiteout.color = Color(1, 1, 1, 0)
	intro_overlay.visible = true
	intro_overlay.modulate.a = 0.0
	intro_dialog_text.text = ""
	intro_hint_label.text = "點擊畫面繼續（長按 Ctrl 加速）"
	var tw := create_tween()
	tw.tween_property(intro_overlay, "modulate:a", 1.0, 0.15 if Input.is_key_pressed(KEY_CTRL) else 0.8)
	await tw.finished
	_show_intro_segment(0)

func _show_wf_black_market_tiny_meeting_scene() -> void:
	if intro_overlay == null:
		_show_house_map()
		return
	intro_busy = false
	intro_finish_mode = "wf_black_market_tiny_meeting_scene"
	intro_image_paths = {
		1: "res://assets/portraits/wf_black_market_tiny_meeting.jpg"
	}
	intro_image_index = 0
	intro_segment_index = 0
	intro_segments_quote_split = false
	intro_segments = [
		{"text": "櫃台前，一名身材嬌小的年輕女性正忙著招攬客人。在看到你們走進店裡時，她的動作突然僵住了。\n她先是打量了你一會，然後再看向伊娜，嘴角勾起一抹耐人尋味的冷笑：「哇哦……我還以為這時候妳已經在工廠的地下室裡流著口水唱聖歌了呢，伊娜。莫非世上真的有神蹟？」", "image": 1},
		{"text": "伊娜的身體明顯僵硬了一瞬：「泰妮……我不是為了綁架的事來找妳的，開門見山地說，我需要你的幫忙。」\n泰妮聳了聳肩，順手從桌上拿起一罐冰汽水拉開拉環，說道：\n「幫忙？我已經『幫』過妳一次忙了，我實在不覺得還能幫妳什麼。」", "image": 1},
		{"text": "泰妮轉過頭來盯著站在伊娜身旁的你，一旁幾名「店員」也對你投來銳利的目光。\n她抿了一口汽水，說道：「不過……既然你的朋友有本事從警察和那群瘋子手裡把妳救出來，還敢大搖大擺地摸到我的地盤上，說明你們手上肯定有什麼可以跟我交易的籌碼。」", "image": 1},
		{"text": "泰妮眼神裡透著精明與戒備：「在黑市裡，買賣只看商品的價值，而商品的價值則由我來判斷。」\n「看在以前一起待過『靜謐之家』的交情上，我說不定還能提供你們一點優惠。說吧，你們想跟我做什麼買賣？」", "image": 1, "end_after": true}
	]
	if main_v: main_v.visible = false
	if title_screen: title_screen.visible = false
	if creation_screen: creation_screen.visible = false
	_clear_choices()
	_set_intro_image(1)
	intro_image.modulate.a = 1.0
	if intro_whiteout != null:
		intro_whiteout.visible = false
		intro_whiteout.color = Color(1, 1, 1, 0)
	intro_overlay.visible = true
	intro_overlay.modulate.a = 0.0
	intro_dialog_text.text = ""
	intro_hint_label.text = "點擊畫面繼續（長按 Ctrl 加速）"
	var tw := create_tween()
	tw.tween_property(intro_overlay, "modulate:a", 1.0, 0.15 if Input.is_key_pressed(KEY_CTRL) else 0.8)
	await tw.finished
	_show_intro_segment(0)

func _show_wf_hospital_first_meeting() -> void:
	if intro_overlay == null:
		investigator["wf_quest_accepted"] = true
		_show_house_map()
		return
	intro_busy = false
	intro_finish_mode = "wf_hospital_first_meeting"
	intro_image_paths = {
		1: "res://assets/portraits/wf_evelyn_first_meeting.jpg"
	}
	intro_image_index = 0
	intro_segment_index = 0
	intro_segments_quote_split = false
	intro_segments = [
		{"text": "「你來了，說實在的若非萬不得已，我真不想一開口就讓你捲進這種麻煩事裡。」\n艾琳揉了揉眉心，聲音壓得極低。", "image": 1},
		{"text": "「但聽說你曾經接觸過一些奇特的事件，況且我也找不到比你更適合而且能信任的人了。」", "image": 1},
		{"text": "她翻開檔案夾，指著幾張腦波圖與血液生化檢測報告：\n「過去這三週，急診室陸續收治了五名年輕患者。」", "image": 1},
		{"text": "「他們送來時的症狀一模一樣——重度低體溫、雙眼眼球不自主劇烈震顫，嘴裡反覆念著完全無法辨識的音節。」\n「但腦波卻呈現出一種我從沒見過的狀態，持續在高頻與低頻之間切換。」", "image": 1},
		{"text": "艾琳拿出一張放大的顯微鏡照片，上面能看到乳白色的結晶體附著在紅血球表面。", "image": 1},
		{"text": "「我在他們的血液裡驗出了一種未知的合成生物鹼，鎮上的黑市和年輕人圈子裡似乎管這東西叫『蒼白之露』或者是『白淚』。」", "image": 1},
		{"text": "「只要服用一點，據說就能讓人看見比以往所知任何致幻性藥物更強烈的幻覺。」", "image": 1},
		{"text": "「更奇怪的是，這些患者在恢復意識後，儘管外表看似正常，卻不約而同地集體搬進了鎮上東區一個名叫『靜謐之家』的靈修團體。」", "image": 1},
		{"text": "她停頓了一下，眼神往門縫外瞥了一眼，語氣變得更加森冷。", "image": 1},
		{"text": "「我原本打算把這些異常檢體送去州立實驗室，並向鎮警局報案。」\n「但就在前天早上，我親眼看見警局的副局長和『靜謐之家』的負責人站在醫院後門低聲交談。」", "image": 1},
		{"text": "「當天下午，我鎖在保險櫃裡的兩份備份樣本就不翼而飛了——這座小鎮的警察只怕是靠不住了。」", "image": 1},
		{"text": "艾琳從檔案最底層抽出一張夾著證件照的病歷表，照片上是一名留著長髮、神情有些憂鬱的年輕女孩。", "image": 1},
		{"text": "「這是這起事件裡唯一一個沒有順從他們的人——伊娜·萊恩。」\n「她是四天前被室友送來急診的，當時她的藥物中毒反應比其他人都劇烈。」", "image": 1},
		{"text": "「但在醒來後卻表現出極度的恐懼，甚至試圖用碎玻璃割傷自己來保持清醒。」\n「前天半夜，她趁著護理師換班時偷偷拔掉點滴逃出了醫院，至今下落不明。」", "image": 1},
		{"text": "艾琳將伊娜的病歷推到你手邊，目光誠懇地看著你。", "image": 1},
		{"text": "「伊娜身上一定有著關於『蒼白之露』與『靜謐之家』的關鍵秘密，而且她現在的戒斷症狀隨時可能要了她的命。」", "image": 1},
		{"text": "「她現在不能相信警察，也不敢回醫院。」\n「我希望你能幫我找到她、確保她的安全，如果可以，還希望你能弄到未稀釋的蒼白之露藥品樣本給我化驗。」", "image": 1},
		{"text": "「我查過她的資料，她就讀於夜梟鎮社區大學的藝術系。」\n「那裡有一些她的同學和社團朋友，我建議你先從那邊開始打聽她的下落。」", "image": 1, "end_after": true}
	]
	if main_v: main_v.visible = false
	if title_screen: title_screen.visible = false
	if creation_screen: creation_screen.visible = false
	_clear_choices()
	_set_intro_image(1)
	intro_image.modulate.a = 1.0
	if intro_whiteout != null:
		intro_whiteout.visible = false
		intro_whiteout.color = Color(1, 1, 1, 0)
	intro_overlay.visible = true
	intro_overlay.modulate.a = 0.0
	intro_dialog_text.text = ""
	intro_hint_label.text = "點擊畫面繼續（按住 Ctrl 加速）"
	var tw := create_tween()
	tw.tween_property(intro_overlay, "modulate:a", 1.0, 0.15 if Input.is_key_pressed(KEY_CTRL) else 0.8)
	await tw.finished
	_show_intro_segment(0)

func _set_intro_image(idx: int) -> void:
	intro_image_index = idx
	var path := str(intro_image_paths.get(idx, intro_image_paths.get(str(idx), "")))
	if path != "" and ResourceLoader.exists(path):
		intro_image.texture = load(path)
	else:
		intro_image.texture = null

func _split_text_on_closing_quotes(text: String) -> Array[String]:
	var pieces: Array[String] = []
	var start_i := 0
	var i := 0
	var n := text.length()
	while i < n:
		var ch := text[i]
		if ch == "」" or ch == "”":
			var end_i := i + 1
			while end_i < n and "，。！？；：、）)".contains(text[end_i]):
				end_i += 1
			var piece := text.substr(start_i, end_i - start_i).strip_edges()
			if piece != "":
				pieces.append(piece)
			start_i = end_i
			i = end_i
			continue
		i += 1
	var tail := text.substr(start_i).strip_edges()
	if tail != "":
		pieces.append(tail)
	if pieces.is_empty():
		pieces.append(text)
	return pieces

func _split_intro_segments_on_quotes(segments: Array) -> Array:
	var out: Array = []
	for raw in segments:
		if not (raw is Dictionary):
			out.append(raw)
			continue
		var seg: Dictionary = raw
		var pieces: Array[String] = _split_text_on_closing_quotes(str(seg.get("text", "")))
		if pieces.size() <= 1:
			out.append(seg)
			continue
		for pi in range(pieces.size()):
			var sub: Dictionary = seg.duplicate(true)
			sub["text"] = pieces[pi]
			if pi < pieces.size() - 1:
				sub.erase("end_after")
				sub.erase("whiteout_after")
				sub.erase("switch_after")
			out.append(sub)
	return out

func _show_intro_segment(idx: int) -> void:
	if idx == 0 and not intro_segments_quote_split:
		intro_segments_quote_split = true
		intro_segments = _split_intro_segments_on_quotes(intro_segments)
	if idx < 0 or idx >= intro_segments.size():
		_finish_intro_overlay()
		return
	intro_segment_index = idx
	var seg: Dictionary = intro_segments[idx]
	intro_dialog_text.text = "[color=#f3efe6]%s[/color]" % str(seg.get("text", ""))
	intro_hint_label.text = "點擊畫面繼續（按住 Ctrl 加速）"

func _advance_intro_overlay() -> void:
	if intro_overlay == null or not intro_overlay.visible or intro_busy:
		return
	if intro_segments.is_empty():
		_finish_intro_overlay()
		return
	var seg: Dictionary = intro_segments[intro_segment_index]
	intro_busy = true
	if bool(seg.get("end_after", false)):
		var tw_end := create_tween()
		tw_end.tween_property(intro_overlay, "modulate:a", 0.0, 0.15 if Input.is_key_pressed(KEY_CTRL) else 0.8)
		await tw_end.finished
		intro_busy = false
		_finish_intro_overlay()
		return
	if bool(seg.get("whiteout_after", false)):
		var _fast_wo := Input.is_key_pressed(KEY_CTRL)
		if intro_whiteout != null:
			intro_whiteout.visible = true
			intro_whiteout.color = Color(1, 1, 1, 0)
			var tw_wo_in := create_tween()
			tw_wo_in.tween_property(intro_whiteout, "color:a", 1.0, 0.2 if _fast_wo else 1.0)
			await tw_wo_in.finished
			var tw_wo_hold := create_tween()
			tw_wo_hold.tween_interval(0.05 if _fast_wo else 0.25)
			await tw_wo_hold.finished
			var tw_wo_out := create_tween()
			tw_wo_out.tween_property(intro_whiteout, "color:a", 0.0, 0.2 if _fast_wo else 0.9)
			await tw_wo_out.finished
			intro_whiteout.visible = false
		intro_busy = false
		_show_intro_segment(intro_segment_index + 1)
		return
	if seg.has("switch_after"):
		var next_img := int(seg.get("switch_after", intro_image_index))
		var _fast := Input.is_key_pressed(KEY_CTRL)
		var tw_out := create_tween()
		tw_out.tween_property(intro_image, "modulate:a", 0.0, 0.1 if _fast else 0.45)
		await tw_out.finished
		_set_intro_image(next_img)
		intro_dialog_text.text = ""
		var tw_in := create_tween()
		tw_in.tween_property(intro_image, "modulate:a", 1.0, 0.1 if _fast else 0.45)
		await tw_in.finished
		intro_busy = false
		_show_intro_segment(intro_segment_index + 1)
		return
	intro_busy = false
	_show_intro_segment(intro_segment_index + 1)

func _finish_intro_overlay() -> void:
	if intro_overlay != null:
		intro_overlay.visible = false
		intro_overlay.modulate.a = 1.0
		intro_image.modulate.a = 1.0
	if intro_whiteout != null:
		intro_whiteout.visible = false
		intro_whiteout.color = Color(1, 1, 1, 0)
	var mode := intro_finish_mode
	intro_busy = false
	intro_segments = []
	intro_segment_index = 0
	intro_segments_quote_split = false
	intro_finish_mode = ""
	intro_image_paths = {}
	if mode == "ancient_shrine_outro":
		escaped = true
		_clear_unused_scenario_key_items()
		_enter_interlude()
		return
	if mode == "whispers_fogport_drug_intro":
		_init_whispers_fogport_drug_map()
		_show_house_map()
		return
	if mode == "wf_hospital_first_meeting":
		investigator["wf_quest_accepted"] = true
		_show_house_map()
		return
	if mode == "wf_black_market_ina_scene":
		_show_house_map()
		return
	if mode == "wf_black_market_tiny_meeting_scene":
		_show_house_map()
		return
	# default: ancient_shrine_intro
	_init_ancient_shrine_dream_map()
	_show_house_map()

func _build_event_queue() -> void:
	if selected_scenario_id == "fog_harbor_house":
		_init_fog_house_map()
		event_queue = ["house_map_explore"]
		return
	if selected_scenario_id == "tomb_robber_case":
		_init_tomb_town_map()
		event_queue = ["house_map_explore"]
		return
	if selected_scenario_id == "fog_harbor_mystery":
		_init_fog_harbor_mystery_map()
		event_queue = ["house_map_explore"]
		return
	if selected_scenario_id == "ancient_shrine_dream":
		house_map_state = {}
		event_queue = ["ancient_shrine_intro"]
		return
	if selected_scenario_id == "whispers_fogport_drug":
		house_map_state = {}
		event_queue = ["whispers_fogport_drug_intro"]
		return
	if selected_scenario_id == "combat_test_range":
		_init_combat_test_range_map()
		event_queue = ["house_map_explore"]
		return
	# fallback: map exploration
	_init_fog_house_map()
	event_queue = ["house_map_explore"]

func _redisplay_current_event() -> void:
	if current_event_id == "":
		return
	_dispatch_event(current_event_id)

func _next_event() -> void:
	if _check_end():
		return
	_check_temp_hp_worsen()
	if bool(investigator.get("unconscious", false)):
		# 如果昏迷/瀕死，嘗試讓同行者救援（非戰鬥場景）
		if _companion_can_act():
			_companion_try_rescue_protagonist()
		if bool(investigator.get("unconscious", false)):
			_log("[color=#f4a261]你仍處於昏迷/瀕死狀態，無法繼續行動。需要急救或醫學治療。[/color]")
			_clear_choices()
			_add_choice("等待同行者救援/休息", func(): _next_event())
			_add_choice("查看人物/NPC資料", _show_investigator_sheet)
			return
	# Map exploration mode for fog harbor house
	if _is_map_scenario() and not house_map_state.is_empty():
		_show_house_map()
		return
	if current_event_index >= event_queue.size():
		if selected_scenario_id == "fog_harbor_house":
			_end_game(true, "你踉蹌衝出舊屋，夜梟的冷風迎面吹來。身後的門緩緩關上，彷彿什麼都沒發生過……[b]結局：安全逃離[/b]")
		else:
			_end_game(true, "你完成了調查並安全離開危險區域。[b]結局：安全逃離[/b]")
		return
	var ev := str(event_queue[current_event_index])
	current_event_index += 1
	current_event_id = ev
	_dispatch_event(ev)

func _dispatch_event(ev: String) -> void:
	match ev:
		"house_map_explore":
			_show_house_map()
		"ancient_shrine_intro":
			_show_ancient_shrine_intro()
		"whispers_fogport_drug_intro":
			_show_whispers_fogport_drug_intro()
		"foyer":
			_event_foyer()
		"study":
			_event_study()
		"whisper":
			_event_whisper()
		"cellar":
			_event_cellar()
		"ritual":
			_event_ritual()
		"ghoul_encounter":
			_event_ghoul_encounter()
		"escape":
			_event_escape()
		_:
			_next_event()

func _event_foyer() -> void:
	_log("[b]門廳[/b]\n舊屋門廳堆滿灰塵。樓梯旁有一面破裂的鏡子，鏡中似乎有影子比你慢一步移動。")
	_clear_choices()
	_add_choice("仔細觀察鏡子（偵查）", func():
		var r := _check("偵查")
		if r.success:
			_log("你發現鏡子後方藏著一張舊地圖，標記了地下室的位置。這對之後有幫助。")
			investigator["has_map"] = true
		else:
			_lose_san(1, "鏡中的影子對你露出不屬於你的笑容。")
			if not _check_end(): _next_event()
			return
		_next_event()
	)
	_add_choice("避開鏡子，直接搜索門廳（聆聽）", func():
		var r := _check("聆聽")
		if r.success:
			_log("你聽見地板下有微弱水滴聲，判斷地下室可能有通道。")
			investigator["heard_drip"] = true
		else:
			_log("你什麼也沒聽到，只感到寒意沿著脊背爬上來。")
		_next_event()
	)

func _event_study() -> void:
	_log("[b]書房[/b]\n書房裡散落著泛黃筆記。最後一頁寫著：『不要回答它的名字』。")
	_clear_choices()
	_add_choice("研讀筆記（圖書館使用）", func():
		var r := _check("圖書館使用")
		if r.success:
			_log("你理解了部分符號，知道儀式可以被打斷。獲得線索：『打斷儀式』。")
			investigator["knows_ritual"] = true
		else:
			_lose_san(2, "筆記中的幾何圖形讓你頭痛欲裂。")
			if _check_end(): return
		_next_event()
	)
	_add_choice("快速翻找有用物品（偵查）", func():
		var r := _check("偵查")
		if r.success:
			_log("你找到一瓶舊急救藥酒。")
			_heal_hp(2, "使用急救藥酒")
			_maybe_grant_random_weapon(0.35)
			_maybe_grant_random_armor(0.25)
			_maybe_grant_random_gear(0.30)
		else:
			_log("你只翻到灰塵與破碎的墨水瓶。")
		_next_event()
	)

func _event_whisper() -> void:
	_log("[b]走廊低語[/b]\n走廊盡頭的黑暗中，有聲音輕輕呼喚你的名字。它承諾告訴你離開的方法。")
	_clear_choices()
	_add_choice("穩住心神，拒絕回應（POW）", func():
		var skill := "意志對抗" if investigator["skills"].has("意志對抗") else "POW"
		var r := _check(skill)
		if r.success:
			_log("你咬緊牙關，低語漸漸退去。你保持了清醒。")
		else:
			_lose_san(3, "低語滲入你的思緒，你看見不該看的海底之影。")
			if _check_end(): return
		_next_event()
	)
	_add_choice("試著理解它在說什麼（神祕學見聞）", func():
		var r := _check("神祕學見聞")
		if r.success:
			_log("你辨認出那是某種召喚的殘響，並因此知道後門的方向。")
			investigator["knows_backdoor"] = true
			_lose_san(1, "知識的代價沉重。")
			if _check_end(): return
		else:
			_lose_san(4, "你理解了太多。")
			if _check_end(): return
		_next_event()
	)

func _event_cellar() -> void:
	_log("[b]地下室[/b]\n地下室潮濕陰冷。角落有一個被鎖住的木箱，旁邊地面有拖行的黏液痕跡。")
	_clear_choices()
	_add_choice("檢查木箱（偵查）", func():
		var bonus := 10 if investigator.get("has_map", false) else 0
		var r := _check("偵查", bonus)
		if r.success:
			_log("你打開木箱，找到一把生鏽的後門鑰匙。")
			investigator["has_key"] = true
			_maybe_grant_random_weapon(0.45)
			_maybe_grant_random_armor(0.25)
			_maybe_grant_random_gear(0.30)
		else:
			_log("木箱鎖死了，你浪費了時間，黏液痕跡似乎更近了。")
			_lose_hp(1, "在慌亂中撞傷")
			if _check_end(): return
		_next_event()
	)
	_add_choice("沿著黏液痕跡追查（潛行）", func():
		var r := _check("潛行")
		if r.success:
			_log("你悄悄靠近，看見一團蠕動的陰影滑入排水口。你避開了危險。")
		else:
			_lose_hp(3, "陰影猛然撲來，你勉強掙脫")
			_lose_san(2, "那不是任何自然生物")
			if _check_end(): return
		_next_event()
	)

func _event_ritual() -> void:
	_log("[b]儀式房間[/b]\n你闖入一間畫滿符號的房間，燭火無風自燃。地上有一個尚未完成的儀式陣。")
	_clear_choices()
	_add_choice("打斷儀式（神祕學見聞/INT）", func():
		var use_skill := "神祕學見聞" if _skill_value("神祕學見聞") >= int(investigator["attrs"].get("INT",50)) else "INT"
		var bonus := 15 if investigator.get("knows_ritual", false) else 0
		var r := _check(use_skill, bonus)
		if r.success:
			_log("你踢翻燭台、抹去關鍵符號。陣紋發出刺耳聲後熄滅。")
			investigator["ritual_stopped"] = true
		else:
			_lose_san(4, "儀式反衝讓你看見群星間的巨大輪廓")
			_lose_hp(1, "灼熱的符文燙傷你的手")
			if _check_end(): return
		_next_event()
	)
	_add_choice("奪路逃跑（DEX）", func():
		var r := _check("DEX")
		if r.success:
			_log("你敏捷地穿過房間，沒有被符文灼傷。")
		else:
			_lose_hp(2, "你被翻倒的燭台灼傷")
			if _check_end(): return
		_next_event()
	)

# --- 劇本：盜墓者的蹤跡（地圖模式：迷霧小鎮） ---
func _init_tomb_town_map() -> void:
	house_map_state = {
		"floor": "鎮區",
		"current": "town_gate",
		"triggered": {},
		"landmarks": _tomb_town_landmarks(),
		"escaped": false,
		"needs_center": true
	}
	_log("[b][color=#f4a261]你抵達被濃霧籠罩的迷霧小鎮。委託人要你追查盜墓賊的蹤跡，並查明墓園附近的異象。從鎮口開始，調查各地點、蒐集證據，最後安全離開小鎮。[/color][/b]")

func _tomb_town_landmarks() -> Dictionary:
	return {
		"town_gate": {
			"name":"鎮口", "floor":"鎮區",
			"desc":"小鎮入口的舊木牌在霧中吱呀作響。泥地上有車輪痕與凌亂腳印，通往鎮內。",
			"neighbors":["police_station","hospital"],
			"events":[
				{"id":"tg_1","title":"委託傳單","text":"告示板上釘著博物館的委託傳單，提到盜墓賊與墓園異聲。","options":[
					{"text":"仔細閱讀傳單","result_text":"你記下委託細節與可疑地點。","effect":func(): investigator["tr_clue"]=true; _log("你取得委託線索，知道應重點調查圖書館、酒吧與墓園。")},
					{"text":"詢問路人（交涉：話術/心理學/外貌/信用評級）","result_text":"你試著向路人打聽。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success:
							investigator["tr_clue"]=true
							_log("路人壓低聲音說，最近有人半夜從墓園方向運東西進鎮。")
						else:
							_log("路人匆匆離開，不願多談。")},
					{"text":"直接進鎮","result_text":"你收起傳單，踏入小鎮。","effect":func(): _log("你決定先自行觀察。")}
				]},
				{"id":"tg_2","title":"泥濘腳印","text":"地上有新鮮泥濘腳印，一路延伸向鎮內。","options":[
					{"text":"追蹤腳印（偵查）","result_text":"你蹲下檢查腳印。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							investigator["tr_tracks"]=true
							_log("你辨認出至少三人腳印，還混著拖行重物的痕跡。")
						else:
							_log("霧氣太重，腳印很快變得模糊。")},
					{"text":"拍照/記錄（偵查）","result_text":"你記錄腳印方向。","effect":func():
						var bonus := 20 if _has_item("notebook_pencil") else 0
						var r=_check_with_companion("偵查", bonus)
						if r.success:
							investigator["tr_tracks"]=true
							_log("你記下腳印方向與深度，之後或許能比對。")
						else:
							_log("記錄不完整，但你仍記得大致方向。")},
					{"text":"不理會","result_text":"你沒有跟著腳印走。","effect":func(): _log("你先把注意力放在鎮內。")}
				]},
				{"id":"tg_3","title":"霧中低語","text":"濃霧裡似乎有人低聲唸著什麼，轉頭卻空無一人。","options":[
					{"text":"穩住心神（POW）","result_text":"你穩住呼吸。","effect":func():
						var r=_check_with_companion("POW")
						if r.success:
							_log("你壓下不安，低語聲漸漸消散。")
						else:
							_lose_san(1, "霧中低語")},
					{"text":"仔細聆聽（聆聽）","result_text":"你試著聽清內容。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success:
							investigator["tr_cult_rumor"]=true
							_log("你聽到「靜謐之家……開門……」的片段。")
						else:
							_lose_san(1, "聽見不祥低語")
						if _check_end(): return},
					{"text":"加快腳步離開","result_text":"你快步進鎮。","effect":func(): _log("你不想在鎮口久留。")}
				]}
			]
		},
		"police_station": {
			"name":"警察局", "floor":"鎮區",
			"desc":"警察局燈光昏暗，值班警員神情疲憊。牆上貼著失蹤與盜墓相關的通報。",
			"neighbors":["town_gate","town_square","pharmacy"],
			"events":[
				{"id":"ps_1","title":"失蹤通報","text":"佈告欄上有多張失蹤通報，其中幾人最後出現在墓園附近。","options":[
					{"text":"比對通報（偵查）","result_text":"你比對通報資訊。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							investigator["tr_clue"]=true
							_log("你發現失蹤者多與盜墓或夜間活動有關，時間集中在最近兩週。")
						else:
							_log("通報太多，你一時難以整理出規律。")},
					{"text":"詢問值班警員（交涉：話術/心理學/外貌/信用評級）","result_text":"你向警員打聽。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success:
							investigator["tr_map"]=true
							_log("警員給你一張簡略地圖，標出墓園、廢棄礦坑與下水道入口。")
						else:
							_log("警員只說這是鎮上敏感話題，不願多談。")},
					{"text":"離開佈告欄","result_text":"你記下幾個名字後離開。","effect":func(): _log("你決定稍後再整理線索。")}
				]},
				{"id":"ps_2","title":"扣押證物","text":"證物架上有一把沾泥的撬棍與破碎的陪葬飾品。","options":[
					{"text":"檢查證物（偵查）","result_text":"你仔細查看證物。","effect":func():
						var bonus := 20 if _has_item("magnifying_glass") else 0
						var r=_check_with_companion("偵查", bonus)
						if r.success:
							investigator["tr_cult_note"]=true
							_log("你在飾品縫隙發現靜謐之家教團的徽記刻痕。")
						else:
							_log("證物看起來只是普通盜墓工具。")},
					{"text":"申請查看紀錄（圖書館使用）","result_text":"你翻閱警局紀錄。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success:
							investigator["tr_clue"]=true
							_log("紀錄顯示盜墓案與教團傳聞在同一時間增加。")
						else:
							_log("紀錄雜亂，你沒找到明確關聯。")},
					{"text":"不碰證物","result_text":"你沒有碰證物。","effect":func(): _log("你避免引起不必要的注意。")}
				]},
				{"id":"ps_3","title":"疲憊警員","text":"值班警員揉著太陽穴，說自己最近常做噩夢。","options":[
					{"text":"安撫他（心理學）","result_text":"你試著安撫警員。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success:
							_log("警員平靜下來，感謝你的傾聽。")
							_heal_hp(1, "短暫休息")
						else:
							_log("警員勉強點頭，但仍顯得緊張。")},
					{"text":"詢問噩夢內容（聆聽）","result_text":"你聆聽他的描述。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success:
							investigator["tr_knows_ghoul"]=true
							_log("他夢見蒼白人形從墓穴爬出，呼吸帶著腐臭。")
						else:
							_lose_san(1, "噩夢描述")
						if _check_end(): return},
					{"text":"結束談話","result_text":"你沒有追問。","effect":func(): _log("你讓警員繼續休息。")}
				]}
			]
		},
		"town_square": {
			"name":"市政廣場", "floor":"鎮區",
			"desc":"廣場中央的噴泉已乾涸，四周是公告欄與長椅。霧氣讓人群顯得稀疏。",
			"neighbors":["police_station","library","restaurant"],
			"events":[
				{"id":"tsq_1","title":"鎮民議論","text":"幾個鎮民低聲討論最近的盜墓與失蹤事件。","options":[
					{"text":"加入談話（交涉：話術/心理學/外貌/信用評級）","result_text":"你試著加入討論。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success:
							investigator["tr_clue"]=true
							_log("鎮民提到酒吧裡有人收購古物，墓園守墓人哈洛最近很緊張。")
						else:
							_log("鎮民對陌生人保持警惕。")},
					{"text":"偷聽（聆聽）","result_text":"你在旁邊聆聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success:
							investigator["tr_cult_rumor"]=true
							_log("你聽見有人提到靜謐之家教團在鎮外聚會。")
						else:
							_log("你只聽到零碎抱怨。")},
					{"text":"離開廣場","result_text":"你穿過廣場。","effect":func(): _log("你沒有停留太久。")}
				]},
				{"id":"tsq_2","title":"流浪漢警告","text":"一名流浪漢抓住你的袖子，說墓園地下有東西在呼吸。","options":[
					{"text":"聽他說完（心理學）","result_text":"你耐心聽他說。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success:
							investigator["tr_knows_ghoul"]=true
							_log("他描述的細節不像胡言亂語：蒼白、爪子、腐肉氣味。")
						else:
							_lose_san(1, "混亂的警告")
						if _check_end(): return},
					{"text":"給他一點幫助（魅惑）","result_text":"你表示善意。","effect":func():
						var r=_check_with_companion("魅惑")
						if r.success:
							_maybe_grant_random_gear(0.4)
							_log("流浪漢感謝你，塞給你一件他撿到的小東西。")
						else:
							_log("他只是搖頭，喃喃自語。")},
					{"text":"甩開離開","result_text":"你抽回袖子。","effect":func(): _log("流浪漢的眼神讓你不舒服。")}
				]},
				{"id":"tsq_3","title":"公告欄地圖","text":"公告欄上有一張褪色的鎮區地圖。","options":[
					{"text":"抄下地圖（偵查）","result_text":"你記錄重要地點。","effect":func():
						investigator["tr_map"]=true
						_log("你抄下圖書館、醫院、酒吧、墓園與礦坑的位置。")},
					{"text":"檢查背面（偵查）","result_text":"你掀開地圖背面。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							investigator["tr_cult_rumor"]=true
							_log("背面有人潦草寫著「靜謐之家不在此處」。")
						else:
							_log("背面只有霉斑。")},
					{"text":"不理會","result_text":"你離開公告欄。","effect":func(): _log("你已經大致認得路了。")}
				]}
			]
		},
		"library": {
			"name":"圖書館", "floor":"鎮區",
			"desc":"安靜的圖書館瀰漫舊紙與灰塵的氣味。地方史與神祕傳聞的書架似乎被人翻過。",
			"neighbors":["town_square","newspaper_office","bar"],
			"events":[
				{"id":"lib_1","title":"地方史檔案","text":"你找到一本小鎮地方史，記載墓園與礦坑的舊事件。","options":[
					{"text":"查閱檔案（圖書館使用）","result_text":"你仔細查閱。","effect":func():
						var bonus := 20 if _has_item("notebook_pencil") else 0
						var r=_check_with_companion("圖書館使用", bonus)
						if r.success:
							investigator["tr_map"]=true; investigator["tr_clue"]=true
							_log("你找到舊礦坑通往墓穴的記錄，並標記在地圖上。")
						else:
							_log("資料零散，你只得到模糊印象。")},
					{"text":"尋找新聞剪報（偵查）","result_text":"你翻找剪報。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							investigator["tr_cult_rumor"]=true
							_log("剪報提到靜謐之家教團曾以慈善團體名義在鎮上活動。")
						else:
							_log("剪報大多破損，難以辨認。")},
					{"text":"安靜休息","result_text":"你在閱讀區短暫休息。","effect":func(): _heal_hp(1, "圖書館短暫休息")}
				]},
				{"id":"lib_2","title":"被撕掉的書頁","text":"一本宗教史書被撕去幾頁，書邊留有泥手印。","options":[
					{"text":"比對借閱紀錄（圖書館使用）","result_text":"你查閱紀錄。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success:
							investigator["tr_cult_note"]=true
							_log("紀錄顯示同一人反覆借閱屍鬼與墓葬儀式相關書籍。")
						else:
							_log("借閱紀錄不完整。")},
					{"text":"檢查泥手印（偵查）","result_text":"你檢查手印。","effect":func():
						var bonus := 20 if _has_item("magnifying_glass") else 0
						var r=_check_with_companion("偵查", bonus)
						if r.success:
							investigator["tr_tracks"]=true
							_log("泥土與墓園附近的土質相似，可能是盜墓賊留下的。")
						else:
							_log("手印太模糊，無法判斷。")},
					{"text":"不碰書本","result_text":"你把書放回架上。","effect":func(): _log("你不想破壞現場。")}
				]},
				{"id":"lib_3","title":"低語書架","text":"你經過一排封閉書架時，耳邊響起細小低語。","options":[
					{"text":"穩住心神（POW）","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success:
							_log("你沒有被低語影響。")
						else:
							_lose_san(1, "書架低語")
						if _check_end(): return},
					{"text":"搜尋來源（偵查）","result_text":"你尋找來源。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_grant_gear("notebook_pencil")
							_log("你沒找到聲音來源，但在書架後發現一本遺落的筆記本。")
						else:
							_log("你什麼也沒找到。")},
					{"text":"離開書架","result_text":"你遠離那排書架。","effect":func(): _log("低語聲隨之消失。")}
				]}
			]
		},
		"newspaper_office": {
			"name":"報社", "floor":"鎮區",
			"desc":"報社裡堆滿舊報紙與印刷油墨味。編輯桌上有關於墓園異象的未刊稿。",
			"neighbors":["library","train_station","theater"],
			"events":[
				{"id":"no_1","title":"未刊稿","text":"一篇未刊稿寫著墓園傳來叫聲與盜墓者失蹤。","options":[
					{"text":"閱讀未刊稿（圖書館使用）","result_text":"你閱讀稿件。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success:
							investigator["tr_clue"]=true
							_log("稿件指出盜墓賊最後一次被目擊是在墓園守墓小屋附近。")
						else:
							_log("稿件內容凌亂，缺乏關鍵細節。")},
					{"text":"詢問編輯（交涉：話術/心理學/外貌/信用評級）","result_text":"你向編輯詢問。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success:
							investigator["tr_cult_rumor"]=true
							_log("編輯低聲說，有人警告他不要再追查靜謐之家教團。")
						else:
							_log("編輯說那只是謠言，拒絕多談。")},
					{"text":"放下稿件","result_text":"你不再翻看。","effect":func(): _log("你記住了幾個關鍵字。")}
				]},
				{"id":"no_2","title":"照片檔案","text":"檔案櫃裡有幾張墓園夜間照片。","options":[
					{"text":"檢查照片（偵查）","result_text":"你仔細檢查。","effect":func():
						var bonus := 20 if _has_item("magnifying_glass") else 0
						var r=_check_with_companion("偵查", bonus)
						if r.success:
							investigator["tr_knows_ghoul"]=true
							_log("你在照片邊緣看到模糊的蒼白身影，不像普通人。")
						else:
							_log("照片太模糊，看不清楚。")},
					{"text":"帶走照片","result_text":"你收起照片。","effect":func():
						investigator["tr_evidence_partial"]=true
						_log("你取得一張可疑照片，可作為部分證據。")},
					{"text":"不拿照片","result_text":"你把照片放回去。","effect":func(): _log("你不想冒險偷拿資料。")}
				]},
				{"id":"no_3","title":"印刷機故障","text":"印刷機突然卡住，發出刺耳聲響。","options":[
					{"text":"幫忙修理（機械維修）","result_text":"你嘗試修理。","effect":func():
						var r=_check_with_companion("機械維修")
						if r.success:
							_grant_gear("flashlight")
							_log("編輯感謝你，送你一支備用手電筒。")
						else:
							_log("你沒能修好，但至少避免了更大損壞。")},
					{"text":"檢查雜物（偵查）","result_text":"你查看雜物。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_maybe_grant_random_gear(0.5)
							_log("你在雜物堆中找到一件還能用的物品。")
						else:
							_log("只有油污與廢紙。")},
					{"text":"離開報社","result_text":"你離開吵雜的房間。","effect":func(): _log("印刷機聲讓你頭痛。")}
				]}
			]
		},

		"train_station": {
			"name":"火車站", "floor":"鎮區",
			"desc":"火車站幾乎空無一人，時刻表停在很久以前。行李室有被撬開的痕跡。",
			"neighbors":["newspaper_office","clock_tower"],
			"events":[
				{"id":"trn_1","title":"行李室","text":"行李室的鎖被撬開，地上有泥土與碎布。","options":[
					{"text":"檢查撬痕（偵查）","result_text":"你檢查鎖頭。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_tracks"]=true; _log("撬痕很新，泥土與墓園方向一致。")
						else: _log("你看不出太多細節。")},
					{"text":"撬開箱子（STR）","result_text":"你嘗試撬開箱子。","effect":func():
						var bonus := 20 if _has_item("crowbar") else 0
						var r=_check_with_companion("STR", bonus)
						if r.success: _grant_gear("rope_grappling_hook"); _log("箱子裡有一捆繩索與攀岩鉤。")
						else: _log("箱子太牢固，你沒能打開。")},
					{"text":"離開","result_text":"你關上門。","effect":func(): _log("你不想被誤會成小偷。")}
				]},
				{"id":"trn_2","title":"售票員回憶","text":"老售票員說最近有幾個陌生人深夜搭貨車離開。","options":[
					{"text":"詢問細節（交涉：話術/心理學/外貌/信用評級）","result_text":"你追問細節。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_clue"]=true; _log("他記得其中一人提過「礦坑下還有東西」。")
						else: _log("他只記得模糊印象。")},
					{"text":"觀察反應（心理學）","result_text":"你觀察他的表情。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: investigator["tr_cult_rumor"]=true; _log("他提到靜謐之家教團時明顯害怕。")
						else: _log("你看不出他是否隱瞞什麼。")},
					{"text":"結束詢問","result_text":"你感謝售票員。","effect":func(): _log("他鬆了一口氣。")}
				]},
				{"id":"trn_3","title":"月台霧影","text":"霧氣濃厚的月台上，你看到一個身影一閃而過。","options":[
					{"text":"追上去（DEX）","result_text":"你追向霧影。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: investigator["tr_tracks"]=true; _log("你追到一條濕腳印，確認有人在附近活動。")
						else: _lose_hp(1, "月台滑倒")
						if _check_end(): return},
					{"text":"聆聽腳步聲（聆聽）","result_text":"你屏息聆聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: _log("腳步聲往鎮外方向消失了。") else: _log("霧氣吞沒了所有聲音。")},
					{"text":"不追","result_text":"你留在原地。","effect":func(): _log("你決定不在霧中冒險。")}
				]}
			]
		},
		"hospital": {
			"name":"醫院", "floor":"鎮區",
			"desc":"小鎮醫院消毒水味濃重。急診紀錄上有幾起不尋常的抓傷與驚恐病例。",
			"neighbors":["town_gate","pharmacy","general_store"],
			"events":[
				{"id":"hp_1","title":"急診紀錄","text":"值班護士讓你看了一眼近期急診紀錄。","options":[
					{"text":"分析傷口（醫學）","result_text":"你檢視紀錄。","effect":func():
						var r=_check_with_companion("醫學")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("傷口是不規則抓撕痕跡，不像普通野獸或人類。")
						else: _log("你缺乏足夠資訊判斷。")},
					{"text":"詢問傷者（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問護士。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_clue"]=true; _log("護士說有傷者提到「墓園下面有人在唱歌」。")
						else: _log("護士以隱私為由拒絕透露。")},
					{"text":"離開","result_text":"你沒有繼續追問。","effect":func(): _log("你先記下看到的資訊。")}
				]},
				{"id":"hp_2","title":"藥品儲藏室","text":"儲藏室門半掩，一個急救箱放在架子上。","options":[
					{"text":"拿取急救箱","result_text":"你檢查急救箱。","effect":func():
						if not _grant_gear("first_aid_kit"): _heal_hp(2, "醫院急救物資")},
					{"text":"整理藥品（醫學）","result_text":"你幫忙整理。","effect":func():
						var r=_check_with_companion("醫學")
						if r.success: _grant_gear("antiseptic"); _log("護士感謝你，讓你帶走一瓶消毒酒精。")
						else: _log("你整理了一部分，但沒有特別收穫。")},
					{"text":"不拿東西","result_text":"你關上門。","effect":func(): _log("你決定不隨意拿取醫院物資。")}
				]},
				{"id":"hp_3","title":"驚恐病患","text":"一名病患緊抓床單，說自己在墓園看到死人站起來。","options":[
					{"text":"安撫病患（心理學）","result_text":"你試著安撫。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("病患冷靜後描述：蒼白、瘦長、像人但不是人。")
						else: _lose_san(1, "病患的恐懼感染了你")
						if _check_end(): return},
					{"text":"給予鎮靜建議（醫學）","result_text":"你提供建議。","effect":func():
						var r=_check_with_companion("醫學")
						if r.success: _log("病患呼吸逐漸平穩。") else: _log("病患仍在顫抖。")},
					{"text":"悄悄離開","result_text":"你離開病房。","effect":func(): _log("病患的話讓你背脊發冷。")}
				]}
			]
		},
		"pharmacy": {
			"name":"藥局", "floor":"鎮區",
			"desc":"藥局櫃檯後方擺滿藥瓶，老闆警覺地看著你。角落有一箱剛送達的貨物。",
			"neighbors":["police_station","hospital","restaurant","old_bookstore"],
			"events":[
				{"id":"ph_1","title":"可疑訂單","text":"櫃檯上有一張大量購買鎮靜劑與繃帶的訂單。","options":[
					{"text":"詢問訂單（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問老闆。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_cult_rumor"]=true; _log("老闆說訂單是靜謐之家教團的人下的。")
						else: _log("老闆說這是顧客隱私。")},
					{"text":"偷看細節（偵查）","result_text":"你迅速掃過訂單。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_clue"]=true; _log("你記下送貨地點靠近碼頭倉庫。")
						else: _log("你沒看清楚。")},
					{"text":"不追問","result_text":"你裝作沒看到。","effect":func(): _log("你轉而查看其他商品。")}
				]},
				{"id":"ph_2","title":"藥品補給","text":"老闆願意出售一些常用藥品。","options":[
					{"text":"拿取消毒酒精","result_text":"你取得消毒酒精。","effect":func():
						if true: _heal_hp(1, "藥房消毒用品"); _log("你使用了藥房的消毒用品處理傷口。")},
					{"text":"拿取嗅鹽","result_text":"你取得嗅鹽。","effect":func():
						if not _grant_gear("smelling_salts"): _log("你已經有嗅鹽了。")},
					{"text":"不購買","result_text":"你離開櫃台。","effect":func(): _log("你決定節省資源。")}
				]},
				{"id":"ph_3","title":"可疑顧客","text":"一名披著斗篷的人匆匆離開，掉下一張紙片。","options":[
					{"text":"撿起紙片（偵查）","result_text":"你撿起紙片。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_cult_note"]=true; _log("紙片上畫著靜謐之家教團徽記與「墓園之下」字樣。")
						else: _log("紙片被雨水浸糊，大部分看不清。")},
					{"text":"追上去（DEX）","result_text":"你試著追上那人。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: investigator["tr_cult_rumor"]=true; _log("你遠遠看到他往教堂方向消失。")
						else: _log("你在人群與霧氣中跟丟了。")},
					{"text":"不理會","result_text":"你沒有追上去。","effect":func(): _log("你把注意力放回藥局。")}
				]}
			]
		},
		"restaurant": {
			"name":"餐館", "floor":"鎮區",
			"desc":"溫暖的餐館裡飄著燉肉香氣，但客人們都壓低聲音說話。",
			"neighbors":["town_square","pharmacy","bar","church"],
			"events":[
				{"id":"rt_1","title":"熱食與休息","text":"老闆端上一盤熱食，說你看起來需要休息。","options":[
					{"text":"吃飯休息","result_text":"你坐下休息。","effect":func(): _heal_hp(1, "熱食休息")},
					{"text":"與老闆閒聊（魅惑）","result_text":"你與老闆閒聊。","effect":func():
						var r=_check_with_companion("魅惑")
						if r.success: investigator["tr_clue"]=true; _log("老闆提到盜墓賊曾在這裡吃飯，離開時往墓園方向走。")
						else: _log("老闆只聊了些天氣與瑣事。")},
					{"text":"安靜用餐","result_text":"你安靜吃完。","effect":func(): _log("熱食讓你稍微恢復精神。")}
				]},
				{"id":"rt_2","title":"醉客牢騷","text":"一名醉客抱怨教堂附近夜裡常有怪聲。","options":[
					{"text":"追問怪聲（聆聽）","result_text":"你仔細聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["tr_cult_rumor"]=true; _log("他說聽到像是祈禱又像是哀嚎的聲音。")
						else: _log("醉客說得含糊不清。")},
					{"text":"安撫醉客（心理學）","result_text":"你安撫醉客。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: _log("醉客冷靜下來，向你道謝。") else: _log("他仍然喋喋不休。")},
					{"text":"不理他","result_text":"你換個位置。","effect":func(): _log("你不想捲入醉漢的抱怨。")}
				]},
				{"id":"rt_3","title":"後廚異響","text":"後廚傳來碰撞聲，老闆臉色發白。","options":[
					{"text":"進去查看（偵查）","result_text":"你進入後廚。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("lighter_matches"); _log("原來是老鼠打翻雜物。你順手拿起一盒火柴。")
						else: _lose_san(1, "黑暗中的驚嚇")
						if _check_end(): return},
					{"text":"小心接近（潛行）","result_text":"你悄悄靠近。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: _log("你確認只是小動物，虛驚一場。") else: _log("你踩到鍋子，嚇了自己一跳。")},
					{"text":"留在座位","result_text":"你沒有起身。","effect":func(): _log("老闆自己去處理了。")}
				]}
			]
		},
		"bar": {
			"name":"酒吧", "floor":"鎮區",
			"desc":"昏暗的酒吧裡煙霧瀰漫。酒保擦著杯子，角落的客人刻意避開目光。",
			"neighbors":["library","restaurant","theater","school"],
			"events":[
				{"id":"bar_1","title":"酒保情報","text":"酒保似乎知道鎮上最近的可疑人物。","options":[
					{"text":"套話（交涉：話術/心理學/外貌/信用評級）","result_text":"你試著套話。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_clue"]=true; investigator["tr_cult_rumor"]=true; _log("酒保說盜墓賊常來這裡，後來開始與靜謐之家教團的人接觸。")
						else: _log("酒保只說自己什麼都沒看見。")},
					{"text":"觀察客人（心理學）","result_text":"你觀察酒吧客人。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: investigator["tr_tracks"]=true; _log("角落有個人聽到「墓園」就緊張地離開。")
						else: _log("你看不出特別可疑的人。")},
					{"text":"安靜喝水","result_text":"你沒有打擾任何人。","effect":func(): _log("你在酒吧短暫休息。")}
				]},
				{"id":"bar_2","title":"角落交易","text":"你注意到兩人在角落交換一個布包。","options":[
					{"text":"偷聽交易（聆聽）","result_text":"你靠近偷聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["tr_cult_note"]=true; _log("你聽到「靜謐之家教團」、「墓室」與「今晚」等字眼。")
						else: _log("音樂聲太吵，你聽不清楚。")},
					{"text":"追蹤（潛行）","result_text":"你試著追蹤。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: investigator["tr_tracks"]=true; _log("你跟到巷口，看到對方往碼頭倉庫方向離開。")
						else: _log("對方察覺後迅速消失在霧中。")},
					{"text":"不介入","result_text":"你假裝沒看見。","effect":func(): _log("你避免引起麻煩。")}
				]},
				{"id":"bar_3","title":"烈酒壓驚","text":"酒保遞給你一杯廉價威士忌，說這鎮最近不太平。","options":[
					{"text":"喝一口","result_text":"你喝下一口烈酒。","effect":func():
						if not _has_item("whiskey_flask"): _grant_gear("whiskey_flask")
						else:
							var san_before := int(investigator.get("san", 0))
							investigator["san"] = mini(int(investigator.get("max_san", san_before)), san_before + 1)
							_update_status(); _log("[color=#90be6d]你感到稍微安心（SAN +1）。[/color]")},
					{"text":"婉拒","result_text":"你婉拒了酒。","effect":func(): _log("你保持清醒。")},
					{"text":"追問傳聞（心理學）","result_text":"你追問。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success:
							investigator["tr_knows_ghoul"]=true; _lose_san(1, "恐怖傳聞")
							if _check_end(): return
							_log("酒保壓低聲音說，有人看見墓園裡有東西在吃屍體。")
						else: _log("酒保搖頭，不願再說。")}
				]}
			]
		},
		"theater": {
			"name":"劇院", "floor":"鎮區",
			"desc":"老舊劇院的舞台布幕破損，空蕩座位間迴盪著細微回聲。",
			"neighbors":["newspaper_office","bar","clock_tower","park"],
			"events":[
				{"id":"th_1","title":"後台道具","text":"後台堆著舊道具箱，裡面可能有有用的東西。","options":[
					{"text":"翻找道具箱（偵查）","result_text":"你翻找箱子。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(5, 15), "道具箱中的零錢"); _log("你找到一些零錢和舊票根。")
						else: _log("箱子裡只有破布與灰塵。")},
					{"text":"帶走繩索道具","result_text":"你拿起繩索。","effect":func():
						if true: _add_cash(rng.randi_range(5, 15), "後台零錢"); _log("你已經有繩索了，順手拿了些零錢。")},
					{"text":"離開後台","result_text":"你沒有多拿東西。","effect":func(): _log("舞台後方太安靜了。")}
				]},
				{"id":"th_2","title":"空座位低語","text":"你明明獨自一人，卻聽見觀眾席傳來低語。","options":[
					{"text":"穩住心神（POW）","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("低語像幻覺般消失。") else: _lose_san(1, "劇院幻聽")
						if _check_end(): return},
					{"text":"大聲喝問（恐嚇）","result_text":"你喝問是誰。","effect":func():
						var r=_check_with_companion("恐嚇")
						if r.success: _log("回聲散去，什麼也沒有出現。") else: _lose_san(1, "回聲中的低語")
						if _check_end(): return},
					{"text":"快步離開","result_text":"你離開劇院。","effect":func(): _log("你不想再聽那聲音。")}
				]},
				{"id":"th_3","title":"舊海報","text":"一張舊海報背後貼著一張手繪地圖。","options":[
					{"text":"查看地圖（偵查）","result_text":"你查看地圖。","effect":func():
						investigator["tr_map"]=true; _log("地圖標出墓園、守墓小屋與廢棄礦坑的位置。")},
					{"text":"比對符號（神祕學見聞）","result_text":"你比對符號。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["tr_ward"]=true; _log("你認出一個防護符號，或許能對抗地下異物。")
						else: _log("符號看起來像普通塗鴉。")},
					{"text":"不理會","result_text":"你放下海報。","effect":func(): _log("你沒有多做停留。")}
				]}
			]
		},
		"clock_tower": {
			"name":"鐘樓", "floor":"鎮區",
			"desc":"鐘樓的指針停在午夜。從高處可以俯瞰小鎮，但霧氣遮蔽了遠方。",
			"neighbors":["train_station","theater","bridge"],
			"events":[
				{"id":"ct_1","title":"俯瞰小鎮","text":"你爬上鐘樓，試著從高處觀察小鎮動向。","options":[
					{"text":"觀察墓園方向（偵查）","result_text":"你望向墓園。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_clue"]=true; _log("你看到墓園附近有微弱火光。")
						else: _log("霧太濃，看不清楚。")},
					{"text":"觀察碼頭（偵查）","result_text":"你望向碼頭。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_tracks"]=true; _log("你看到碼頭倉庫附近有人影移動。")
						else: _log("霧氣遮住了碼頭方向。")},
					{"text":"下樓","result_text":"你離開鐘樓。","effect":func(): _log("高處的風讓你冷靜了一些。")}
				]},
				{"id":"ct_2","title":"卡住的齒輪","text":"鐘樓齒輪卡住，發出刺耳摩擦聲。","options":[
					{"text":"修理齒輪（機械維修）","result_text":"你檢查齒輪。","effect":func():
						var r=_check_with_companion("機械維修")
						if r.success: _log("鐘聲短暫響起，嚇走了附近的烏鴉。") else: _log("齒輪鏽死了，無法修復。")},
					{"text":"用力扳動（STR）","result_text":"你用力扳動。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _maybe_grant_random_gear(0.4); _log("齒輪動了一下，上方掉落一個小物件。")
						else: _lose_hp(1, "扳動齒輪拉傷")
						if _check_end(): return},
					{"text":"不碰機械","result_text":"你退後。","effect":func(): _log("你不想讓鐘樓塌下來。")}
				]},
				{"id":"ct_3","title":"鐘樓陰影","text":"你在樓梯間看到一個蜷縮的影子，靠近才發現只是舊外套。","options":[
					{"text":"檢查外套（偵查）","result_text":"你檢查口袋。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(8, 20), "外套口袋裡的零錢"); _log("你在口袋裡找到一些零錢。")
						else: _log("口袋裡只有灰塵。")},
					{"text":"冷靜離開（POW）","result_text":"你壓下驚嚇。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你穩住心神。") else: _lose_san(1, "虛驚一場")
						if _check_end(): return},
					{"text":"直接離開","result_text":"你快步下樓。","effect":func(): _log("虛驚一場。")}
				]}
			]
		},

		"general_store": {
			"name":"雜貨店", "floor":"鎮區",
			"desc":"雜貨店貨架凌亂，老闆說最近鎮上治安很差，很多東西都被偷。",
			"neighbors":["hospital","old_bookstore","residential_area"],
			"events":[
				{"id":"gs_1","title":"補給採購","text":"你可以在這裡買到一些基本補給。","options":[
					{"text":"買手電筒","result_text":"你買了一支手電筒。","effect":func():
						if true: _add_cash(rng.randi_range(0,0)); _log("你確認了補給，但暫時不需要再買手電筒。")},
					{"text":"買急救用品","result_text":"你買了消毒用品。","effect":func():
						_heal_hp(1, "急救用品"); _log("你買了一些簡易急救用品。")},
					{"text":"不買","result_text":"你離開櫃台。","effect":func(): _log("你先看看別的。")}
				]},
				{"id":"gs_2","title":"老闆的抱怨","text":"老闆抱怨有人半夜撬門，但什麼值錢的都沒偷，只翻了繩索和鏟子。","options":[
					{"text":"追問細節（偵查）","result_text":"你追問。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_tracks"]=true; _log("你確認竊賊需要的是盜墓工具，而非金錢。")
						else: _log("老闆記不清細節。")},
					{"text":"安撫老闆（魅惑）","result_text":"你安撫他。","effect":func():
						var r=_check_with_companion("魅惑")
						if r.success: _maybe_grant_random_gear(0.4); _log("老闆感謝你，送你一件小東西。")
						else: _log("老闆還是很緊張。")},
					{"text":"離開","result_text":"你離開雜貨店。","effect":func(): _log("你記下這條線索。")}
				]},
				{"id":"gs_3","title":"可疑貨箱","text":"店後有個貨箱，上面沾著墓土。","options":[
					{"text":"打開貨箱（STR）","result_text":"你打開貨箱。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _grant_gear("crowbar"); _log("貨箱裡有一根撬棍，看來被人藏在這裡。")
						else: _log("貨箱釘得很緊，你打不開。")},
					{"text":"檢查泥土（偵查）","result_text":"你檢查泥土。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_tracks"]=true; _log("泥土與墓園方向一致。") else: _log("只是普通泥土。")},
					{"text":"不碰","result_text":"你沒有碰貨箱。","effect":func(): _log("你不想惹麻煩。")}
				]}
			]
		},
		"old_bookstore": {
			"name":"舊書店", "floor":"鎮區",
			"desc":"舊書店狹窄陰暗，書架堆到天花板。店主神情警惕，似乎不歡迎陌生人。",
			"neighbors":["pharmacy","general_store","church","tailor_shop"],
			"events":[
				{"id":"ob_1","title":"禁書角落","text":"角落書架上有幾本關於墓葬與神祕儀式的書。","options":[
					{"text":"查閱書籍（圖書館使用）","result_text":"你翻閱書籍。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["tr_ward"]=true; investigator["tr_cult_rumor"]=true; _log("你找到驅邪符號的記載，也看到靜謐之家教團的名稱。")
						else: _log("內容艱澀，你難以理解。")},
					{"text":"詢問店主（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問店主。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_cult_note"]=true; _log("店主小聲說，教團的人買走了關於「地下饑餓者」的書。")
						else: _log("店主否認知道任何事。")},
					{"text":"離開","result_text":"你離開書架。","effect":func(): _log("店主鬆了一口氣。")}
				]},
				{"id":"ob_2","title":"撕頁殘本","text":"一本殘本的缺頁與圖書館那本相符。","options":[
					{"text":"比對殘頁（偵查）","result_text":"你比對殘頁。","effect":func():
						var bonus := 20 if _has_item("magnifying_glass") else 0
						var r=_check_with_companion("偵查", bonus)
						if r.success: investigator["tr_evidence_partial"]=true; _log("殘頁記載了靜謐之家教團的儀式輪廓，可作為證據。")
						else: _log("你看不出明確關聯。")},
					{"text":"帶走殘本","result_text":"你買下殘本。","effect":func():
						investigator["tr_cult_note"]=true; _log("殘本中夾著一張寫有教團徽記的紙條。")},
					{"text":"放回去","result_text":"你放回殘本。","effect":func(): _log("你不想引起店主注意。")}
				]},
				{"id":"ob_3","title":"店主的恐懼","text":"店主的手在發抖，眼神不時飄向窗外。","options":[
					{"text":"觀察他的恐懼（心理學）","result_text":"你觀察店主。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: investigator["tr_cult_rumor"]=true; _log("他害怕的不是你，而是窗外可能路過的教團成員。")
						else: _log("你無法確定他在害怕什麼。")},
					{"text":"承諾保護（交涉：話術/心理學/外貌/信用評級）","result_text":"你承諾保護他。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: _grant_gear("magnifying_glass"); _log("店主感激地送你一個放大鏡，說「你會用到」。")
						else: _log("店主搖頭，說沒人能保護他。")},
					{"text":"離開","result_text":"你離開舊書店。","effect":func(): _log("門鈴在身後叮噹作響。")}
				]}
			]
		},
		"church": {
			"name":"教堂", "floor":"鎮區",
			"desc":"古老教堂的彩繪玻璃破裂，長椅間積滿灰塵。祭壇附近有不尋常的蠟燭痕跡。",
			"neighbors":["restaurant","old_bookstore","school","hardware_store"],
			"events":[
				{"id":"ch_1","title":"祭壇蠟燭","text":"祭壇附近有新蠟燭痕跡，排列方式不像正常祈禱。","options":[
					{"text":"辨識排列（神祕學見聞）","result_text":"你檢查蠟燭痕跡。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["tr_cult_note"]=true; investigator["tr_ward"]=true; _log("這是靜謐之家教團的儀式排列，但你也看出破綻與防護符號。")
						else: _lose_san(1, "不祥的儀式痕跡")
						if _check_end(): return},
					{"text":"拍下/記錄（偵查）","result_text":"你記錄現場。","effect":func():
						var bonus := 20 if _has_item("notebook_pencil") else 0
						var r=_check_with_companion("偵查", bonus)
						if r.success: investigator["tr_evidence_partial"]=true; _log("你記下蠟燭排列與符號，可作為部分證據。")
						else: _log("你記錄得不夠完整。")},
					{"text":"離開祭壇","result_text":"你退後。","effect":func(): _log("祭壇周圍的空氣令人不安。")}
				]},
				{"id":"ch_2","title":"懺悔室低語","text":"懺悔室裡傳來低語，像有人在祈禱。","options":[
					{"text":"聆聽內容（聆聽）","result_text":"你靠近聆聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["tr_cult_rumor"]=true; _log("你聽到「地下饑餓者將醒」的句子。")
						else: _lose_san(1, "懺悔室低語")
						if _check_end(): return},
					{"text":"打開門（DEX）","result_text":"你猛然開門。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("裡面空無一人，只剩一支熄滅的蠟燭。") else: _log("門卡住了，裡面的聲音也停止了。")},
					{"text":"不打擾","result_text":"你離開懺悔室。","effect":func(): _log("你決定不冒險。")}
				]},
				{"id":"ch_3","title":"神父日記","text":"祭壇抽屜裡有一本神父日記。","options":[
					{"text":"閱讀日記（圖書館使用）","result_text":"你翻閱日記。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["tr_clue"]=true; investigator["tr_evidence_partial"]=true; _log("日記記載靜謐之家教團滲透教堂，並提到墓園地下有密室。")
						else: _lose_san(1, "日記中的恐懼內容")
						if _check_end(): return},
					{"text":"帶走日記","result_text":"你收起日記。","effect":func():
						investigator["tr_evidence_partial"]=true; _log("你帶走日記作為證據。")},
					{"text":"放回抽屜","result_text":"你放回日記。","effect":func(): _log("你不想留下翻動痕跡。")}
				]}
			]
		},
		"school": {
			"name":"學校", "floor":"鎮區",
			"desc":"廢棄的學校教室裡桌椅歪斜，黑板上還留著粉筆字。",
			"neighbors":["bar","church","park","bank"],
			"events":[
				{"id":"sch_1","title":"黑板塗鴉","text":"黑板上畫著奇怪符號，像小孩模仿某種儀式圖案。","options":[
					{"text":"辨識符號（神祕學見聞）","result_text":"你檢查符號。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["tr_cult_rumor"]=true; _log("符號與靜謐之家教團的徽記相似，可能有人在鎮上散播影響。")
						else: _log("你看不出具體意義。")},
					{"text":"擦掉符號","result_text":"你擦掉黑板。","effect":func(): _log("粉筆灰散落，你感覺稍微安心。")},
					{"text":"拍照/記錄（偵查）","result_text":"你記錄下來。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_evidence_partial"]=true; _log("你記下符號作為線索。") else: _log("記錄不清楚。")}
				]},
				{"id":"sch_2","title":"教師辦公桌","text":"辦公桌抽屜裡有一份學生失蹤名單。","options":[
					{"text":"查看名單（偵查）","result_text":"你查看名單。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_clue"]=true; _log("名單中的日期與盜墓事件高度重疊。")
						else: _log("名單資訊有限。")},
					{"text":"搜尋抽屜（偵查）","result_text":"你翻找抽屜。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(5, 15), "抽屜中的零錢"); _log("你找到一些零錢和零碎紙條。")
						else: _log("抽屜裡只有粉筆。")},
					{"text":"離開","result_text":"你離開教室。","effect":func(): _log("空蕩教室讓人不安。")}
				]},
				{"id":"sch_3","title":"操場風聲","text":"操場上的風發出像哨子般的聲音。","options":[
					{"text":"聆聽風聲（聆聽）","result_text":"你仔細聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: _log("你確認只是風穿過破窗。") else: _lose_san(1, "怪異風聲")
						if _check_end(): return},
					{"text":"穩住心神（POW）","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你沒有被影響。") else: _lose_san(1, "不安")
						if _check_end(): return},
					{"text":"快步離開","result_text":"你離開操場。","effect":func(): _log("你回到走廊。")}
				]}
			]
		},
		"park": {
			"name":"公園", "floor":"鎮區",
			"desc":"公園長椅潮濕，樹木在霧中像張開的爪子。地上有被拖行的痕跡。",
			"neighbors":["theater","school","bridge","post_office"],
			"events":[
				{"id":"pk_1","title":"拖行痕跡","text":"泥地上有拖行痕跡，通往橋邊方向。","options":[
					{"text":"追蹤痕跡（偵查）","result_text":"你追蹤痕跡。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_tracks"]=true; _log("痕跡像是重物被拖向碼頭倉庫。")
						else: _log("痕跡在草地上中斷。")},
					{"text":"檢查泥土（科學(生物學)）","result_text":"你檢查泥土。","effect":func():
						var r=_check_with_companion("科學(生物學)")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("你發現腐敗氣味與不尋常的黏液殘留。")
						else: _log("你無法判斷。")},
					{"text":"離開","result_text":"你離開公園。","effect":func(): _log("你不想在霧中久留。")}
				]},
				{"id":"pk_2","title":"長椅上的背包","text":"長椅上有個被遺棄的背包。","options":[
					{"text":"打開背包（偵查）","result_text":"你打開背包。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _maybe_grant_random_gear(0.6); investigator["tr_clue"]=true; _log("背包裡有盜墓工具和一張墓園草圖。")
						else: _log("背包裡只有破布。")},
					{"text":"小心檢查陷阱（偵查）","result_text":"你先檢查。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(10, 25), "背包中的零錢"); _log("沒有陷阱，你在背包裡找到一些零錢。")
						else: _lose_hp(1, "被背包內的尖物割傷")
						if _check_end(): return},
					{"text":"不碰","result_text":"你離開背包。","effect":func(): _log("可能是陷阱。")}
				]},
				{"id":"pk_3","title":"霧中雕像","text":"公園雕像的臉在霧中看起來像在扭曲。","options":[
					{"text":"直視雕像（POW）","result_text":"你直視雕像。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你穩住心神，雕像只是石頭。") else: _lose_san(1, "扭曲幻覺")
						if _check_end(): return},
					{"text":"檢查雕像基座（偵查）","result_text":"你檢查基座。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_cult_rumor"]=true; _log("基座上刻著靜謐之家教團的徽記。")
						else: _log("基座只有苔蘚。")},
					{"text":"離開","result_text":"你不再看雕像。","effect":func(): _log("你繞過雕像。")}
				]}
			]
		},
		"bridge": {
			"name":"橋邊", "floor":"鎮區",
			"desc":"石橋下的河水黑暗緩慢。橋邊欄杆上綁著一截斷繩。",
			"neighbors":["clock_tower","park","dock_warehouse"],
			"events":[
				{"id":"brg_1","title":"斷繩","text":"欄杆上的斷繩看起來是最近才綁上去的。","options":[
					{"text":"檢查繩索（偵查）","result_text":"你檢查繩索。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_tracks"]=true; _log("繩索上有泥土與血跡，可能有人從橋下運東西。")
						else: _log("繩索很普通。")},
					{"text":"沿河岸查看（追蹤）","result_text":"你沿河岸查看。","effect":func():
						var r=_check_with_companion("追蹤")
						if r.success: investigator["tr_clue"]=true; _log("你發現通往碼頭倉庫的隱蔽小路。")
						else: _log("河岸太滑，你沒有找到路。")},
					{"text":"離開","result_text":"你離開橋邊。","effect":func(): _log("河水的氣味令人不適。")}
				]},
				{"id":"brg_2","title":"橋下聲響","text":"橋下傳來水聲與某種拖行聲。","options":[
					{"text":"探頭查看（偵查）","result_text":"你探頭查看。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("你看到一個蒼白身影在橋下陰影中移動。")
						else: _lose_san(1, "橋下的黑影")
						if _check_end(): return},
					{"text":"丟石頭試探","result_text":"你丟下一顆石頭。","effect":func():
						_log("水聲變亂，之後一切歸於沉寂。")},
					{"text":"離開","result_text":"你不想靠近。","effect":func(): _log("你快步離開橋邊。")}
				]},
				{"id":"brg_3","title":"被遺棄的工具","text":"橋邊草叢裡有一個破布包。","options":[
					{"text":"打開布包","result_text":"你打開布包。","effect":func():
						_add_cash(rng.randi_range(8, 20), "橋邊布包裡的零錢"); _log("裡面是一些零錢。")},
					{"text":"小心檢查（偵查）","result_text":"你先檢查。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(10, 25), "橋邊布包裡的零錢"); investigator["tr_clue"]=true; _log("布包裡有一些零錢和一張寫著「礦坑」的紙條。")
						else: _log("你沒有發現特別的東西。")},
					{"text":"不碰","result_text":"你離開。","effect":func(): _log("你不確定那是誰的東西。")}
				]}
			]
		},
		"residential_area": {
			"name":"住宅區", "floor":"鎮區",
			"desc":"安靜的住宅區家家戶戶關著窗。門口信箱塞滿未取的報紙。",
			"neighbors":["general_store","tailor_shop","farmhouse"],
			"events":[
				{"id":"ra_1","title":"失蹤住戶","text":"一戶人家門沒鎖，屋內凌亂，像是匆忙離開。","options":[
					{"text":"搜查屋內（偵查）","result_text":"你搜查屋內。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_clue"]=true; _log("你找到一本日記，提到住戶聽見墓園傳來呼喚。")
						else: _log("屋內沒有明顯線索。")},
					{"text":"聆聽動靜（聆聽）","result_text":"你仔細聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: _log("屋內很安靜，沒有其他人。") else: _lose_san(1, "空屋中的錯覺")
						if _check_end(): return},
					{"text":"離開","result_text":"你關上門。","effect":func(): _log("你不想侵犯太多隱私。")}
				]},
				{"id":"ra_2","title":"鄰居證詞","text":"一位鄰居透過門縫說，最近常看到穿斗篷的人半夜活動。","options":[
					{"text":"追問細節（交涉：話術/心理學/外貌/信用評級）","result_text":"你追問。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_cult_rumor"]=true; _log("鄰居說他們往教堂和墓園方向走。")
						else: _log("鄰居害怕地關上門縫。")},
					{"text":"安撫鄰居（心理學）","result_text":"你安撫他。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: _log("鄰居稍微安心，感謝你。") else: _log("鄰居仍然很害怕。")},
					{"text":"離開","result_text":"你離開住宅區。","effect":func(): _log("這裡的氣氛壓抑。")}
				]},
				{"id":"ra_3","title":"後院井口","text":"一戶人家的後院井口蓋著木板，木板上有抓痕。","options":[
					{"text":"打開井口（STR）","result_text":"你掀開木板。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _log("井下只有黑水與腐臭味，你聽見遠處水流聲。") else: _log("木板太重，你沒能掀開。")},
					{"text":"檢查抓痕（偵查）","result_text":"你檢查抓痕。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("抓痕不像人類留下的，邊緣有乾涸的污漬。")
						else: _log("抓痕已經風化，看不清楚。")},
					{"text":"離開","result_text":"你蓋回木板。","effect":func(): _log("井下的氣味讓你作嘔。")}
				]}
			]
		},
		"tailor_shop": {
			"name":"裁縫店", "floor":"鎮區",
			"desc":"裁縫店裡掛著未完成的衣物。角落有幾件深色斗篷，布料上有泥漬。",
			"neighbors":["residential_area","old_bookstore","hardware_store","mill"],
			"events":[
				{"id":"tl_1","title":"深色斗篷","text":"幾件深色斗篷的款式相同，像是某團體的制服。","options":[
					{"text":"檢查斗篷（偵查）","result_text":"你檢查斗篷。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_cult_note"]=true; _log("斗篷內側繡著靜謐之家教團的徽記。")
						else: _log("斗篷看起來只是普通衣物。")},
					{"text":"詢問裁縫（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問裁縫。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_cult_rumor"]=true; _log("裁縫說是一群神祕人訂做的，他們付錢很大方但很嚇人。")
						else: _log("裁縫不願透露客人資訊。")},
					{"text":"離開","result_text":"你離開裁縫店。","effect":func(): _log("你記下斗篷的特徵。")}
				]},
				{"id":"tl_2","title":"修補工具","text":"工作台上有針線與布料。","options":[
					{"text":"整理傷口（急救）","result_text":"你用布料簡單包紮。","effect":func(): _heal_hp(1, "簡易包紮")},
					{"text":"拿走針線包","result_text":"你拿走針線。","effect":func(): _add_cash(rng.randi_range(5, 15), "裁縫店零錢"); _log("你沒找到針線包，但在抽屜裡找到一些零錢。")},
					{"text":"不拿","result_text":"你沒有動東西。","effect":func(): _log("你離開工作台。")}
				]},
				{"id":"tl_3","title":"窗外身影","text":"你看到窗外有斗篷身影一閃而過。","options":[
					{"text":"追出去（DEX）","result_text":"你追出去。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: investigator["tr_tracks"]=true; _log("你看到對方往墓園方向跑去。")
						else: _log("你追丟了。")},
					{"text":"躲起來觀察（潛行）","result_text":"你躲起來。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: investigator["tr_cult_rumor"]=true; _log("你聽到對方低聲說「今晚去礦坑」。")
						else: _log("你什麼也沒聽到。")},
					{"text":"不理會","result_text":"你留在店內。","effect":func(): _log("也許只是路人。")}
				]}
			]
		},

		"hardware_store": {
			"name":"五金行", "floor":"鎮區",
			"desc":"五金行裡堆滿工具與金屬零件。牆上掛著鏟子、撬棍和燈具。",
			"neighbors":["church","tailor_shop","bank","sewer_entrance"],
			"events":[
				{"id":"hw_1","title":"工具補給","text":"你可以在這裡找到實用工具。","options":[
					{"text":"拿繩索","result_text":"你拿起繩索。","effect":func():
						_add_cash(rng.randi_range(0,0)); _log("架上繩索已經賣完，你只好作罷。")},
					{"text":"拿提燈","result_text":"你拿起提燈。","effect":func():
						if not _grant_gear("lantern"): _log("你已經有照明工具了。")},
					{"text":"不拿","result_text":"你離開貨架。","effect":func(): _log("你暫時不需要工具。")}
				]},
				{"id":"hw_2","title":"被買空的鏟子","text":"鏟子架幾乎空了，店主說最近有人大量購買。","options":[
					{"text":"詢問買家（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問店主。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_clue"]=true; _log("店主說買家是幾個陌生人，還問過礦坑的路。")
						else: _log("店主記不清買家的長相。")},
					{"text":"檢查收據（偵查）","result_text":"你看收據。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_tracks"]=true; _log("收據上的送貨地址指向碼頭倉庫。")
						else: _log("收據被弄濕了，看不清。")},
					{"text":"離開","result_text":"你離開五金行。","effect":func(): _log("工具味道很重。")}
				]},
				{"id":"hw_3","title":"後門聲響","text":"後門傳來金屬碰撞聲。","options":[
					{"text":"查看後門（偵查）","result_text":"你查看後門。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _log("只是風吹動鐵桶，但地上有新鮮泥腳印。"); investigator["tr_tracks"]=true
						else: _log("後門外什麼都沒有。")},
					{"text":"小心接近（潛行）","result_text":"你悄悄接近。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: _maybe_grant_random_gear(0.3); _log("沒有人，但你撿到一件掉落的小物。")
						else: _log("你踢倒鐵桶，聲音很大。")},
					{"text":"不管它","result_text":"你留在店內。","effect":func(): _log("聲音很快停止了。")}
				]}
			]
		},
		"bank": {
			"name":"銀行", "floor":"鎮區",
			"desc":"銀行大廳安靜肅穆。保險箱區有被詢問過的紀錄，似乎有人想租用地下儲藏空間。",
			"neighbors":["school","hardware_store","post_office","cemetery"],
			"events":[
				{"id":"bk_1","title":"租借紀錄","text":"櫃員透露最近有人詢問地下儲藏室。","options":[
					{"text":"調查紀錄（圖書館使用）","result_text":"你查看紀錄。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["tr_cult_rumor"]=true; _log("租借申請人使用假名，但聯絡地址指向教堂附近。")
						else: _log("紀錄被保密，你看不到細節。")},
					{"text":"與櫃員交涉（交涉：話術/心理學/外貌/信用評級）","result_text":"你試著與櫃員交涉。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_clue"]=true; _log("櫃員說那些人對「地下通道」特別感興趣。")
						else: _log("櫃員拒絕透露更多。")},
					{"text":"離開","result_text":"你離開銀行。","effect":func(): _log("你沒有得到太多資訊。")}
				]},
				{"id":"bk_2","title":"保險箱異響","text":"保險箱區深處傳來金屬刮擦聲。","options":[
					{"text":"檢查聲音（聆聽）","result_text":"你仔細聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: _log("聲音像是老舊管道，不像有人。") else: _lose_san(1, "詭異刮擦聲")
						if _check_end(): return},
					{"text":"要求查看（交涉：話術/心理學/外貌/信用評級）","result_text":"你要求查看。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: _add_cash(rng.randi_range(15, 35), "銀行遺失物"); _log("櫃員帶你看過後無異狀，還把一筆遺失的小額現金交給你作為謝禮。")
						else: _log("櫃員拒絕讓你進入。")},
					{"text":"不理會","result_text":"你離開保險箱區。","effect":func(): _log("聲音漸漸消失。")}
				]},
				{"id":"bk_3","title":"銀行守衛","text":"守衛看起來很緊張，手一直放在警棍旁。","options":[
					{"text":"安撫守衛（心理學）","result_text":"你安撫他。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: _heal_hp(1, "短暫休息"); _log("守衛放鬆下來，讓你在休息區坐了一會兒。")
						else: _log("守衛仍然緊繃。")},
					{"text":"詢問最近狀況（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_clue"]=true; _log("守衛說最近晚上有人在下水道入口附近徘徊。")
						else: _log("守衛說一切正常。")},
					{"text":"離開","result_text":"你點頭離開。","effect":func(): _log("守衛目送你出門。")}
				]}
			]
		},
		"post_office": {
			"name":"郵局", "floor":"鎮區",
			"desc":"郵局裡堆著未送出的包裹。牆上的地圖標記著鎮內外的郵路。",
			"neighbors":["park","bank","dock_warehouse","keeper_hut"],
			"events":[
				{"id":"po_1","title":"可疑包裹","text":"一個寄往「靜謐之家教團」的包裹被退回，寄件地址模糊。","options":[
					{"text":"檢查包裹（偵查）","result_text":"你檢查包裹。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_cult_note"]=true; investigator["tr_evidence_partial"]=true; _log("包裹內是儀式用蠟燭與符號紙，你記下證據。")
						else: _log("包裹封得很緊，你不敢擅自打開。")},
					{"text":"詢問郵差（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問郵差。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_cult_rumor"]=true; _log("郵差說教團的人常在碼頭倉庫收貨。")
						else: _log("郵差不記得細節。")},
					{"text":"不碰包裹","result_text":"你離開櫃台。","effect":func(): _log("你記下包裹上的資訊。")}
				]},
				{"id":"po_2","title":"郵路地圖","text":"牆上的郵路地圖標示了小鎮周邊道路。","options":[
					{"text":"抄下地圖（偵查）","result_text":"你抄下地圖。","effect":func():
						investigator["tr_map"]=true; _log("你標記了墓園、礦坑與鎮口的路線。")},
					{"text":"尋找異常路線（圖書館使用）","result_text":"你比對路線。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["tr_clue"]=true; _log("你發現一條通往廢棄礦坑的舊郵路最近被重新標記。")
						else: _log("沒有特別發現。")},
					{"text":"離開","result_text":"你離開郵局。","effect":func(): _log("你對小鎮地形更熟悉了。")}
				]},
				{"id":"po_3","title":"遺落信件","text":"地上掉著一封未寄出的信。","options":[
					{"text":"閱讀信件（偵查）","result_text":"你讀信。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_clue"]=true; _log("信中警告收件人不要靠近墓園，說「他們已經喚醒了地下的東西」。")
						else: _lose_san(1, "信中內容令人不安")
						if _check_end(): return},
					{"text":"交還郵局","result_text":"你把信交給櫃員。","effect":func(): _log("櫃員感謝你。")},
					{"text":"不理會","result_text":"你走過信件。","effect":func(): _log("你沒有多管閒事。")}
				]}
			]
		},
		"dock_warehouse": {
			"name":"碼頭倉庫", "floor":"鎮區",
			"desc":"碼頭倉庫瀰漫鹹濕與木頭腐味。幾個箱子被移動過，地上有拖行痕跡。",
			"neighbors":["bridge","post_office","abandoned_mine"],
			"events":[
				{"id":"dw_1","title":"藏匿箱子","text":"一個箱子裡藏著盜墓工具與奇怪符號布料。","options":[
					{"text":"搜查箱子（偵查）","result_text":"你搜查箱子。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_cult_note"]=true; investigator["tr_evidence"]=true; _log("你找到靜謐之家教團徽記布料與盜墓清單，這是明確證據。")
						else: investigator["tr_evidence_partial"]=true; _log("你只找到部分可疑物品。")},
					{"text":"帶走工具","result_text":"你拿走工具。","effect":func():
						_maybe_grant_random_weapon(0.6); _maybe_grant_random_gear(0.5); _add_cash(rng.randi_range(50, 120), "在箱子裡找到現金"); _log("你從箱子裡翻出一些有用的東西。")},
					{"text":"不碰","result_text":"你離開箱子。","effect":func(): _log("你不想留下痕跡。")}
				]},
				{"id":"dw_2","title":"倉庫守衛","text":"一個穿斗篷的人在倉庫陰影處盯著你。","options":[
					{"text":"躲避（潛行）","result_text":"你躲進陰影。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: _log("你成功避開對方，沒有被發現。")
						else: _lose_san(1, "被盯上的恐懼"); if _check_end(): return; _start_combat("grave_ghoul", "陰影中撲出的不是人，而是蒼白的屍鬼！", true, true)},
					{"text":"正面對峙（恐嚇）","result_text":"你上前對峙。","effect":func():
						var r=_check_with_companion("恐嚇")
						if r.success: investigator["tr_cult_rumor"]=true; _log("對方退後一步，低聲說「靜謐之家會看到一切」後逃走。")
						else: _start_combat("grave_ghoul", "斗篷滑落，露出屍鬼扭曲的臉！", true, true)},
					{"text":"撤退","result_text":"你迅速撤退。","effect":func(): _log("你離開倉庫，心跳加速。")}
				]},
				{"id":"dw_3","title":"血跡拖痕","text":"地上有血跡拖向倉庫後門。","options":[
					{"text":"追蹤血跡（追蹤）","result_text":"你追蹤血跡。","effect":func():
						var r=_check_with_companion("追蹤")
						if r.success: investigator["tr_knows_ghoul"]=true; investigator["tr_clue"]=true; _log("血跡通往墓園方向，旁邊有非人的爪印。")
						else: _log("血跡在雨水中變淡了。")},
					{"text":"檢查血跡（醫學）","result_text":"你檢查血跡。","effect":func():
						var r=_check_with_companion("醫學")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("傷口不像刀傷，更像被爪子撕裂。")
						else: _log("你無法判斷傷口來源。")},
					{"text":"離開","result_text":"你不再跟隨。","effect":func(): _log("血跡的方向讓你不安。")}
				]}
			]
		},

		"farmhouse": {
			"name":"農舍", "floor":"鎮區",
			"desc":"鎮外農舍荒廢已久，穀倉門半開，裡面傳來牲畜騷動的聲音。",
			"neighbors":["residential_area","mill"],
			"events":[
				{"id":"fh_1","title":"穀倉異響","text":"穀倉裡有東西在移動，發出低沉聲響。","options":[
					{"text":"小心查看（潛行）","result_text":"你悄悄靠近。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: _log("只是一隻受驚的羊，你鬆了口氣。") else: _lose_san(1, "穀倉驚嚇")
						if _check_end(): return},
					{"text":"大聲驅趕","result_text":"你大聲喊叫。","effect":func(): _log("動物跑走了，穀倉安靜下來。")},
					{"text":"離開","result_text":"你不進穀倉。","effect":func(): _log("你繞過農舍。")}
				]},
				{"id":"fh_2","title":"農夫日記","text":"屋內桌上有一本農夫日記，最後幾頁字跡潦草。","options":[
					{"text":"閱讀日記（圖書館使用）","result_text":"你閱讀日記。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["tr_clue"]=true; _log("日記提到有人半夜從礦坑方向搬運東西經過農舍。")
						else: _log("字跡太亂，你看不懂。")},
					{"text":"搜查屋內（偵查）","result_text":"你搜查屋內。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(10, 25), "農舍櫃子裡的舊錢"); _log("你在櫃子裡找到一些舊錢。")
						else: _log("屋內沒有有用的東西。")},
					{"text":"離開","result_text":"你放下日記。","effect":func(): _log("農舍的氣氛令人沉重。")}
				]},
				{"id":"fh_3","title":"田地腳印","text":"農舍後方田地有一串通往磨坊的腳印。","options":[
					{"text":"追蹤腳印（追蹤）","result_text":"你追蹤腳印。","effect":func():
						var r=_check_with_companion("追蹤")
						if r.success: investigator["tr_tracks"]=true; _log("腳印從礦坑方向來，往磨坊去了。")
						else: _log("泥土鬆軟，腳印很快消失。")},
					{"text":"檢查腳印（偵查）","result_text":"你檢查腳印。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_clue"]=true; _log("腳印很深，像是扛著重物的人留下的。")
						else: _log("你看不出什麼。")},
					{"text":"不追","result_text":"你留在原地。","effect":func(): _log("你記下方向。")}
				]}
			]
		},
		"mill": {
			"name":"磨坊", "floor":"鎮區",
			"desc":"舊磨坊的風車葉片緩慢轉動，發出吱嘎聲。磨坊內部堆滿麵粉袋與灰塵。",
			"neighbors":["farmhouse","tailor_shop","sewer_entrance"],
			"events":[
				{"id":"ml_1","title":"麵粉袋後","text":"你在麵粉袋後發現一個藏匿的小空間。","options":[
					{"text":"搜查空間（偵查）","result_text":"你搜查。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _maybe_grant_random_gear(0.6); investigator["tr_clue"]=true; _log("你找到盜墓賊藏起來的補給品。")
						else: _log("空間裡只有灰塵。")},
					{"text":"聆聽動靜（聆聽）","result_text":"你聽了聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: _log("磨坊下方似乎有水流聲。") else: _log("只有風車聲。")},
					{"text":"離開","result_text":"你離開藏匿處。","effect":func(): _log("麵粉味讓你想打噴嚏。")}
				]},
				{"id":"ml_2","title":"磨坊機械","text":"磨坊齒輪還能運轉，但看起來很危險。","options":[
					{"text":"檢查機械（機械維修）","result_text":"你檢查機械。","effect":func():
						var r=_check_with_companion("機械維修")
						if r.success: _add_cash(rng.randi_range(10, 25), "磨坊機械旁的零錢"); _log("你從機械旁找到一些零錢。")
						else: _log("你沒發現什麼有用的。")},
					{"text":"用力轉動（STR）","result_text":"你用力轉動。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _log("齒輪轉動，露出地板下一個暗格，但裡面是空的。") else: _lose_hp(1, "被機械擦傷")
						if _check_end(): return},
					{"text":"不碰","result_text":"你遠離機械。","effect":func(): _log("安全第一。")}
				]},
				{"id":"ml_3","title":"夜間目擊","text":"磨坊牆上有人用炭筆寫著：『別去墓園下面』。","options":[
					{"text":"檢查字跡（偵查）","result_text":"你檢查字跡。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("字跡顫抖，像是極度恐懼的人寫的。")
						else: _log("字跡已經模糊。")},
					{"text":"穩住心神（POW）","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你沒有被警告嚇倒。") else: _lose_san(1, "不祥警告")
						if _check_end(): return},
					{"text":"離開","result_text":"你離開磨坊。","effect":func(): _log("警告留在你腦海裡。")}
				]}
			]
		},
		"sewer_entrance": {
			"name":"下水道入口", "floor":"鎮區",
			"desc":"下水道入口鐵柵半開，惡臭與潮氣湧出。牆上有奇怪的符號標記。",
			"neighbors":["mill","hardware_store","cemetery"],
			"events":[
				{"id":"se_1","title":"符號標記","text":"鐵柵旁有靜謐之家教團的符號標記。","options":[
					{"text":"辨識符號（神祕學見聞）","result_text":"你檢查符號。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["tr_cult_note"]=true; investigator["tr_ward"]=true; _log("你辨認出教團標記與防護符號，知道這條路通向某個儀式地點。")
						else: _lose_san(1, "不祥符號")
						if _check_end(): return},
					{"text":"記錄符號（偵查）","result_text":"你記錄符號。","effect":func():
						investigator["tr_evidence_partial"]=true; _log("你記下符號作為證據。")},
					{"text":"不碰","result_text":"你後退。","effect":func(): _log("你不想觸碰那些符號。")}
				]},
				{"id":"se_2","title":"惡臭通道","text":"下水道裡傳來腐臭味，像有什麼死物在裡面。","options":[
					{"text":"進入查看（偵查）","result_text":"你進入通道。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_knows_ghoul"]=true; investigator["tr_clue"]=true; _log("你發現爪印與拖痕，通往墓園地下方向。")
						else: _lose_hp(1, "在黑暗中絆倒")
						if _check_end(): return},
					{"text":"用光源探查（需照明）","result_text":"你舉起光源。","effect":func():
						if not _has_light_source(): _log("[color=#f4a261]你沒有照明工具，不敢深入。[/color]"); return
						investigator["tr_knows_ghoul"]=true; _log("光線照出牆上的抓痕與腐臭黏液。")},
					{"text":"離開","result_text":"你關上鐵柵。","effect":func(): _log("惡臭讓你反胃。")}
				]},
				{"id":"se_3","title":"地下低語","text":"你聽見下水道深處傳來低語與滴水聲。","options":[
					{"text":"聆聽（聆聽）","result_text":"你仔細聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["tr_cult_rumor"]=true; _log("你聽到模糊的祈禱聲，像是教團儀式。")
						else: _lose_san(1, "地下低語")
						if _check_end(): return},
					{"text":"穩住心神（POW）","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你壓下恐懼。") else: _lose_san(1, "不安")
						if _check_end(): return},
					{"text":"離開","result_text":"你離開入口。","effect":func(): _log("低語聲漸漸遠去。")}
				]}
			]
		},
		"cemetery": {
			"name":"墓園", "floor":"鎮區",
			"desc":"濃霧籠罩的墓園，傾倒墓碑間有新鮮泥土與爪痕。空氣中瀰漫腐敗氣息。",
			"neighbors":["bank","sewer_entrance","keeper_hut"],
			"events":[
				{"id":"cem_1","title":"被挖開的墓穴","text":"一座墓穴被挖開，棺木破裂，裡面空無一物。","options":[
					{"text":"檢查墓穴（偵查）","result_text":"你檢查墓穴。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_clue"]=true; investigator["tr_knows_ghoul"]=true; _log("你發現爪痕與拖行痕跡，不像盜墓賊，而像某種生物把屍體拖走。")
						else: _log("墓穴裡只有泥土與碎木。")},
					{"text":"檢查棺木（醫學）","result_text":"你檢查棺木。","effect":func():
						var r=_check_with_companion("醫學")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("棺木內側有抓痕，像是從裡面或外面被猛烈破壞。")
						else: _log("你看不出特別的。")},
					{"text":"離開墓穴","result_text":"你後退。","effect":func(): _log("墓穴的氣味令人作嘔。")}
				]},
				{"id":"cem_2","title":"屍鬼出沒","text":"霧中傳來咀嚼聲，一隻蒼白屍鬼從墓碑後抬起頭！","options":[
					{"text":"準備戰鬥","result_text":"你拔出武器。","effect":func():
						_start_combat("grave_ghoul", "屍鬼從墓碑後撲出！", true, true)},
					{"text":"利用防護符號（神祕學見聞）","result_text":"你嘗試逼退它。","effect":func():
						var bonus := 20 if bool(investigator.get("tr_ward", false)) else 0
						var r=_check_with_companion("神祕學見聞", bonus)
						if r.success: _log("屍鬼畏縮後退，你趁機脫身。")
						else: _start_combat("grave_ghoul", "符號無效，屍鬼撲了上來！", true, true)},
					{"text":"逃跑（DEX）","result_text":"你轉身逃跑。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你甩開屍鬼，躲到墓碑後。") else: _start_combat("grave_ghoul", "你被屍鬼追上了！", true, true)}
				]},
				{"id":"cem_3","title":"教團祭壇痕跡","text":"墓園深處有一圈燒過的蠟燭與粉筆符號。","options":[
					{"text":"調查符號（神祕學見聞）","result_text":"你調查符號。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["tr_cult_note"]=true; investigator["tr_evidence"]=true; _log("你確認這是靜謐之家教團的儀式現場，並記錄下完整證據。")
						else: investigator["tr_evidence_partial"]=true; _log("你只能記下部分符號。")},
					{"text":"搜尋周圍（偵查）","result_text":"你搜尋周圍。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _maybe_grant_random_weapon(0.5); _maybe_grant_random_gear(0.5); _log("你在祭壇旁找到盜墓賊遺留的物資。")
						else: _log("周圍沒有其他東西。")},
					{"text":"離開","result_text":"你離開祭壇。","effect":func(): _log("你不想在這裡停留太久。")}
				]}
			]
		},
		"keeper_hut": {
			"name":"守墓小屋", "floor":"鎮區",
			"desc":"墓園旁的小木屋，門口掛著油燈。屋內傳來輕微咳嗽聲。",
			"neighbors":["post_office","cemetery","abandoned_mine"],
			"events":[
				{"id":"kh_1","title":"守墓人哈洛","text":"守墓人哈洛坐在屋內，神情疲憊但警覺。","options":[
					{"text":"詢問盜墓賊（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問哈洛。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["tr_clue"]=true; investigator["tr_knows_ghoul"]=true; _log("哈洛說盜墓賊打開了不該開的墓室，之後屍鬼開始出現。")
						else: _log("哈洛說得很少，只叫你小心。")},
					{"text":"邀請同行（交涉：話術/心理學/外貌/信用評級）","result_text":"你邀請哈洛同行。","effect":func():
						if not _has_companion_slot():
							_log("同行者已滿（最多 3 人），酒館客只提供資訊。"); investigator["tr_clue"]=true; return
						var r=_best_social_check_with_companion(10)
						if r.success:
							_add_companion_member({"id":"tavern_nightwatch","name":"酒館守夜人","role":"守夜人","hp":10,"max_hp":10,"san":50,"max_san":50,"mp":10,"luck":45,"attrs":{"STR":55,"CON":60,"SIZ":50,"DEX":45,"APP":40,"INT":60,"POW":50,"EDU":45,"LUCK":45},"skills":{"偵查":55,"聆聽":60,"鬥毆(鬥毆)":35,"閃避":40,"信用":22,"潛行":30,"神祕學知識":20}})
							_log("[color=#90be6d]酒館守夜人加入同行。[/color]"); _update_status()
						else:
							_log("酒館客沒答應，但給了你一些零錢當報酬。"); _add_cash(rng.randi_range(10, 25), "酒館客報酬")},
					{"text":"休息片刻","result_text":"你在小屋休息。","effect":func(): _heal_hp(1, "守墓小屋休息")}
				]},
				{"id":"kh_2","title":"哈洛的筆記","text":"桌上有哈洛記錄的墓園異象筆記。","options":[
					{"text":"閱讀筆記（圖書館使用）","result_text":"你閱讀筆記。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["tr_evidence_partial"]=true; investigator["tr_cult_rumor"]=true; _log("筆記記錄了靜謐之家教團成員在墓園出沒的時間與路線。")
						else: _log("筆記內容凌亂，你只看懂一部分。")},
					{"text":"詢問筆記內容（心理學）","result_text":"你詢問哈洛。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: investigator["tr_knows_ghoul"]=true; _log("哈洛顫抖著說，他親眼看見屍體從墓穴爬出。")
						else: _log("哈洛不想再回憶那些事。")},
					{"text":"不看","result_text":"你沒有翻筆記。","effect":func(): _log("你尊重哈洛的隱私。")}
				]},
				{"id":"kh_3","title":"防護物資","text":"哈洛給你看他準備的防護物資。","options":[
					{"text":"拿取補給物資","result_text":"你拿了些物資。","effect":func():
						_add_cash(rng.randi_range(10, 20), "哈洛的補給"); _log("你拿到一些補給物資。")},
					{"text":"拿取繃帶","result_text":"你拿了繃帶。","effect":func():
						if not _grant_gear("bandage"): _heal_hp(2, "急救包")},
					{"text":"不拿","result_text":"你婉拒了。","effect":func(): _log("哈洛把東西收回去。")}
				]}
			]
		},
		"abandoned_mine": {
			"name":"廢棄礦坑", "floor":"鎮區",
			"desc":"廢棄礦坑入口被木板封住，但木板已被撬開。坑內吹出陰冷潮濕的風。",
			"neighbors":["dock_warehouse","keeper_hut"],
			"events":[
				{"id":"am_1","title":"礦坑入口","text":"入口木板被撬開，地上有新的腳印與繩索痕跡。","options":[
					{"text":"進入礦坑（偵查）","result_text":"你進入礦坑。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_clue"]=true; _log("你發現礦坑深處通往墓穴的通道，還有教團留下的標記。")
						else: _lose_hp(1, "礦坑落石")
						if _check_end(): return},
					{"text":"點燈探路（需照明）","result_text":"你舉起光源。","effect":func():
						if not _has_light_source(): _log("[color=#f4a261]你沒有照明工具，無法安全進入礦坑。[/color]"); return
						investigator["tr_map"]=true; _log("光線照出通道牆上的舊地圖與教團符號。")},
					{"text":"不進入","result_text":"你留在入口。","effect":func(): _log("坑內的風讓你不寒而慄。")}
				]},
				{"id":"am_2","title":"礦坑深處的屍鬼","text":"礦坑深處傳來抓刮聲，一隻屍鬼從黑暗中爬出！","options":[
					{"text":"迎戰","result_text":"你準備戰鬥。","effect":func():
						_start_combat("grave_ghoul", "礦坑深處的屍鬼撲向你！", true, true)},
					{"text":"用防護符號逼退（神祕學見聞）","result_text":"你嘗試逼退。","effect":func():
						var bonus := 20 if bool(investigator.get("tr_ward", false)) else 0
						var r=_check_with_companion("神祕學見聞", bonus)
						if r.success: _log("屍鬼畏縮退回黑暗。") else: _start_combat("grave_ghoul", "屍鬼沒有退縮！", true, true)},
					{"text":"逃回入口（DEX）","result_text":"你逃跑。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你逃回入口，屍鬼沒有追出來。") else: _start_combat("grave_ghoul", "屍鬼追上了你！", true, true)}
				]},
				{"id":"am_3","title":"教團藏匿點","text":"礦坑角落有教團藏匿的箱子，裡面有儀式物品與文件。","options":[
					{"text":"搜查證據（偵查）","result_text":"你搜查箱子。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["tr_evidence"]=true; investigator["tr_cult_note"]=true; _log("你找到靜謐之家教團的儀式文件與盜墓交易紀錄，證據確鑿。")
						else: investigator["tr_evidence_partial"]=true; _log("你只找到零碎文件。")},
					{"text":"拿走有用物資","result_text":"你翻找物資。","effect":func():
						_maybe_grant_random_weapon(0.6); _maybe_grant_random_armor(0.4); _grant_gear("adrenaline"); _log("你找到一些有用的物資，其中包括一支腎上腺素。")},
					{"text":"離開","result_text":"你離開礦坑。","effect":func(): _log("你帶著線索離開陰冷的礦坑。")}
				]}
			]
		}
	}

func _init_fog_harbor_mystery_map() -> void:
	house_map_state = {
		"floor": "夜梟鎮",
		"current": "harbor_pier",
		"triggered": {},
		"landmarks": _fog_harbor_mystery_landmarks(),
		"escaped": false,
		"needs_center": true
	}
	_log("[b][color=#f4a261]你踏上夜梟鎮的碼頭棧橋。濃霧中傳來船鐘與遠方海浪聲，鎮民議論著失蹤者與夜裡的怪異歌聲。調查各地點，找出夜梟疑雲的真相，然後從碼頭棧橋安全離開。[/color][/b]")

func _fog_harbor_mystery_landmarks() -> Dictionary:
	return {
		"harbor_pier": {
			"name":"碼頭棧橋", "floor":"夜梟鎮",
			"desc":"夜梟鎮的主要碼頭，木板濕滑，繫著幾艘搖晃的漁船。這裡是你進出小鎮的地方。",
			"neighbors":["fish_market","dock_office"],
			"events":[
				{"id":"hp1","title":"濕滑木板","text":"碼頭木板濕滑，你差點滑倒。","options":[
					{"text":"穩住身體（DEX）","result_text":"你試著穩住。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你穩住腳步。") else: _lose_hp(1, "碼頭滑倒")
						if _check_end(): return},
					{"text":"抓住繩索（STR）","result_text":"你抓住繩索。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _log("你抓住繩索穩住身體。") else: _lose_hp(1, "碼頭滑倒")
						if _check_end(): return},
					{"text":"小心前進","result_text":"你放慢速度。","effect":func(): _log("你安全走過濕滑路段。")}
				]},
				{"id":"hp2","title":"船夫傳聞","text":"一名老船夫說夜裡看見霧中有燈光在海面移動。","options":[
					{"text":"詢問細節（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問老船夫。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_clue"]=true; _log("他說燈光常在燈塔與走私洞穴方向出現。")
						else: _log("老船夫只是搖頭，不願多說。")},
					{"text":"聆聽海聲（聆聽）","result_text":"你聆聽海面。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["fh_rumor"]=true; _log("你聽見霧中像是歌聲，又像是哀嚎。")
						else: _log("只有海浪聲。")},
					{"text":"離開","result_text":"你離開船夫。","effect":func(): _log("你記下傳聞。")}
				]},
				{"id":"hp3","title":"漂來的箱子","text":"一個小木箱被海浪沖到碼頭邊。","options":[
					{"text":"撈起箱子（DEX）","result_text":"你嘗試撈起。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _maybe_grant_random_gear(0.6); _log("你撈起箱子，裡面有些有用的雜物。")
						else: _log("箱子又被浪沖走了。")},
					{"text":"檢查箱子（偵查）","result_text":"你檢查箱子。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("箱子上有港口倉庫的標記。")
						else: _log("箱子太破，看不出什麼。")},
					{"text":"不碰","result_text":"你不碰箱子。","effect":func(): _log("你讓它隨浪漂走。")}
				]}
			]
		},
		"fish_market": {
			"name":"魚市場", "floor":"夜梟鎮",
			"desc":"魚市場瀰漫魚腥味，攤販壓低聲音交談。最近漁獲減少，人人自危。",
			"neighbors":["harbor_pier","customs_office","lighthouse","harbor_warehouse"],
			"events":[
				{"id":"fm1","title":"漁民抱怨","text":"漁民抱怨最近海上霧氣異常，漁網常被撕破。","options":[
					{"text":"詢問漁網（偵查）","result_text":"你檢查漁網。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("漁網上的破口不像魚類造成，更像銳利爪痕。")
						else: _log("破口很亂，看不出來源。")},
					{"text":"安撫漁民（交涉：話術/心理學/外貌/信用評級）","result_text":"你安撫漁民。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_rumor"]=true; _log("漁民說走私洞穴附近常有怪聲。")
						else: _log("漁民只是嘆氣。")},
					{"text":"離開","result_text":"你離開攤位。","effect":func(): _log("魚腥味讓你想快點走。")}
				]},
				{"id":"fm2","title":"新鮮補給","text":"攤販願意賣你一些乾糧與簡單用品。","options":[
					{"text":"買繃帶/消毒品","result_text":"你買了消毒品。","effect":func():
						_heal_hp(1, "簡易處理")},
					{"text":"買火柴","result_text":"你買了火柴。","effect":func():
						if not _grant_gear("lighter_matches"): _log("你已經有火柴了。")},
					{"text":"不買","result_text":"你離開。","effect":func(): _log("你節省資源。")}
				]},
				{"id":"fm3","title":"可疑買家","text":"一個披雨衣的人買走大量鹽與油，匆匆離開。","options":[
					{"text":"追蹤（潛行）","result_text":"你試著追蹤。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: investigator["fh_tracks"]=true; _log("你看到他往港口倉庫方向走去。")
						else: _log("你在人群中跟丟了。")},
					{"text":"觀察外貌（偵查）","result_text":"你觀察他。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("你注意到他袖口有海神教堂徽記的刺繡。")
						else: _log("霧太濃，看不清楚。")},
					{"text":"不理會","result_text":"你不追。","effect":func(): _log("你繼續逛市場。")}
				]}
			]
		},
		"tavern": {
			"name":"港邊酒館", "floor":"夜梟鎮",
			"desc":"酒館裡燈光昏黃，水手們低聲談論失蹤船員與霧中的歌聲。",
			"neighbors":["customs_office","harbor_warehouse","clinic","town_square_fh"],
			"events":[
				{"id":"tv1","title":"水手謠言","text":"醉酒水手說他在霧中聽見有人唱歌，船就失控了。","options":[
					{"text":"追問（交涉：話術/心理學/外貌/信用評級）","result_text":"你追問細節。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_rumor"]=true; investigator["fh_clue"]=true; _log("水手說歌聲來自霧崖與走私洞穴之間。")
						else: _log("水手醉得說不清楚。")},
					{"text":"安撫（心理學）","result_text":"你安撫他。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: _log("水手冷靜下來，感謝你。") else: _lose_san(1, "水手的恐懼")
						if _check_end(): return},
					{"text":"離開","result_text":"你離開桌邊。","effect":func(): _log("酒館很吵。")}
				]},
				{"id":"tv2","title":"酒保情報","text":"酒保擦著杯子，眼神警惕。","options":[
					{"text":"打聽失蹤者（交涉：話術/心理學/外貌/信用評級）","result_text":"你打聽。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_clue"]=true; _log("酒保說失蹤者最後都去過港口倉庫或舊巷。")
						else: _log("酒保說他不想惹麻煩。")},
					{"text":"買情報（魅惑）","result_text":"你試著套話。","effect":func():
						var r=_check_with_companion("魅惑")
						if r.success: _grant_gear("whiskey_flask"); _log("酒保給你一小壺酒，低聲說「別相信燈塔的燈」。")
						else: _log("酒保沒有多說。")},
					{"text":"喝水休息","result_text":"你短暫休息。","effect":func(): _heal_hp(1, "短暫休息")}
				]},
				{"id":"tv3","title":"角落爭吵","text":"兩個水手為了一張地圖爭吵。","options":[
					{"text":"勸架（交涉：話術/心理學/外貌/信用評級）","result_text":"你勸架。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_map"]=true; _log("他們冷靜下來，把地圖留在桌上。你看到走私洞穴被標記。")
						else: _log("他們不理你。")},
					{"text":"趁亂拿地圖（潛行）","result_text":"你趁亂行動。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: investigator["fh_map"]=true; _log("你拿到地圖，看到霧崖與洞穴的標記。")
						else: _log("你差點被發現，只好退開。")},
					{"text":"不介入","result_text":"你不介入。","effect":func(): _log("爭吵很快平息。")}
				]}
			]
		},
		"customs_office": {
			"name":"海關辦公室", "floor":"夜梟鎮",
			"desc":"海關辦公室堆滿文件與封條。最近的貨物紀錄有明顯塗改痕跡。",
			"neighbors":["fish_market","police_station_fh","foggy_cliff","tavern"],
			"events":[
				{"id":"co1","title":"塗改貨單","text":"貨單上的目的地被反覆塗改。","options":[
					{"text":"比對紀錄（圖書館使用）","result_text":"你比對紀錄。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["fh_clue"]=true; _log("你發現被塗改的貨物都流向港口倉庫。")
						else: _log("紀錄太亂，你看不出規律。")},
					{"text":"詢問職員（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問職員。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_tracks"]=true; _log("職員小聲說有人半夜用小船運貨。")
						else: _log("職員不敢說。")},
					{"text":"離開","result_text":"你離開辦公室。","effect":func(): _log("你記下可疑點。")}
				]},
				{"id":"co2","title":"封條箱","text":"角落有一箱被沒收的物品。","options":[
					{"text":"檢查箱子（偵查）","result_text":"你檢查箱子。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("magnifying_glass"); _log("箱子裡有一個放大鏡。")
						else: _log("箱子被鎖住了。")},
					{"text":"撬開（STR）","result_text":"你嘗試撬開。","effect":func():
						var bonus := 20 if _has_item("crowbar") else 0
						var r=_check_with_companion("STR", bonus)
						if r.success: _maybe_grant_random_gear(0.5); _log("你撬開箱子，找到一些物品。")
						else: _log("鎖太牢了。")},
					{"text":"不碰","result_text":"你不碰箱子。","effect":func(): _log("你避免惹麻煩。")}
				]},
				{"id":"co3","title":"霧中船影","text":"窗外霧中有船影閃過，沒有燈號。","options":[
					{"text":"觀察（偵查）","result_text":"你觀察船影。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_tracks"]=true; _log("船影往走私洞穴方向消失。")
						else: _log("霧太濃，看不清。")},
					{"text":"記錄時間（聰明/INT）","result_text":"你記錄細節。","effect":func():
						var r=_check_with_companion("INT")
						if r.success: investigator["fh_clue"]=true; _log("你記下時間與方向，這可能是走私路線。")
						else: _log("你沒抓到關鍵細節。")},
					{"text":"關窗","result_text":"你關上窗。","effect":func(): _log("霧氣灌進來讓人發冷。")}
				]}
			]
		},
		"police_station_fh": {
			"name":"警察局", "floor":"夜梟鎮",
			"desc":"夜梟警察局人手不足，牆上貼滿失蹤案通報。",
			"neighbors":["customs_office","clinic"],
			"events":[
				{"id":"pf1","title":"失蹤案通報","text":"通報板上有多起失蹤案，受害者都與港口有關。","options":[
					{"text":"整理通報（偵查）","result_text":"你整理通報。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("你發現失蹤案集中在霧崖與走私洞穴附近。")
						else: _log("資訊太多，難以整理。")},
					{"text":"詢問警官（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問警官。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_rumor"]=true; _log("警官說有人檢舉海神教堂深夜有異常活動。")
						else: _log("警官說人手不足，沒法追查。")},
					{"text":"離開","result_text":"你離開警局。","effect":func(): _log("你記下幾個名字。")}
				]},
				{"id":"pf2","title":"證物袋","text":"證物袋裡有一枚濕潤的奇怪徽章。","options":[
					{"text":"檢查徽章（偵查）","result_text":"你檢查徽章。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_evidence"]=true; _log("徽章刻著海神教堂的變形符號，可作為證據。")
						else: investigator["fh_evidence_partial"]=true; _log("你只記下徽章的部分特徵。")},
					{"text":"詢問來源（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問來源。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_clue"]=true; _log("警官說徽章在舊巷失蹤者身上找到。")
						else: _log("警官不清楚來源。")},
					{"text":"不碰","result_text":"你不碰證物。","effect":func(): _log("你避免違規。")}
				]},
				{"id":"pf3","title":"疲憊警官","text":"值班警官看起來一夜未眠。","options":[
					{"text":"安撫（心理學）","result_text":"你安撫他。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: _heal_hp(1, "短暫休息"); _log("警官讓你坐下休息一下。")
						else: _log("他只是苦笑。")},
					{"text":"提供線索（交涉：話術/心理學/外貌/信用評級）","result_text":"你分享線索。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_clue"]=true; _log("警官答應加派人手巡邏碼頭。")
						else: _log("他說會記住，但人手不夠。")},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("警局氣氛沉重。")}
				]}
			]
		},
		"lighthouse": {
			"name":"燈塔", "floor":"夜梟鎮",
			"desc":"燈塔在霧中若隱若現，塔頂燈光忽明忽暗，彷彿有人操控。",
			"neighbors":["foggy_cliff","fish_market"],
			"events":[
				{"id":"lh1","title":"異常燈號","text":"燈塔燈光以不規則節奏閃爍。","options":[
					{"text":"觀察規律（偵查）","result_text":"你觀察燈號。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("燈號像是在向海上的船傳訊。")
						else: _log("你看不出規律。")},
					{"text":"詢問看守人（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問看守人。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_rumor"]=true; _log("看守人說最近有人半夜闖入燈塔。")
						else: _log("看守人說只是機械故障。")},
					{"text":"離開","result_text":"你離開燈塔下方。","effect":func(): _log("燈光在霧中閃爍。")}
				]},
				{"id":"lh2","title":"塔內樓梯","text":"塔內樓梯狹窄潮濕，鐵鏽味很重。","options":[
					{"text":"小心攀爬（DEX）","result_text":"你小心攀爬。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你安全爬上去。") else: _lose_hp(1, "樓梯滑倒")
						if _check_end(): return},
					{"text":"檢查扶手（偵查）","result_text":"你檢查扶手。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_tracks"]=true; _log("扶手上有新鮮泥漬，最近有人上去。")
						else: _log("只有鐵鏽。")},
					{"text":"不爬上去","result_text":"你停在下層。","effect":func(): _log("你決定不冒險。")}
				]},
				{"id":"lh3","title":"塔頂視野","text":"從塔頂可以看到霧崖與海面。","options":[
					{"text":"觀察霧崖（偵查）","result_text":"你觀察霧崖。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_map"]=true; _log("你看到霧崖下方似乎有洞穴入口。")
						else: _log("霧太濃。")},
					{"text":"穩住心神（POW）","result_text":"你抵抗眩暈。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你穩住心神。") else: _lose_san(1, "高處眩暈")
						if _check_end(): return},
					{"text":"下塔","result_text":"你下塔。","effect":func(): _log("風聲在耳邊呼嘯。")}
				]}
			]
		},
		"dock_office": {
			"name":"碼頭辦公室", "floor":"夜梟鎮",
			"desc":"碼頭辦公室裡堆著航運文件，牆角有潮濕的腳印。",
			"neighbors":["harbor_pier","harbor_warehouse","shipyard"],
			"events":[
				{"id":"do1","title":"航運紀錄","text":"航運紀錄顯示幾艘船夜間無登記出港。","options":[
					{"text":"查閱紀錄（圖書館使用）","result_text":"你查閱紀錄。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["fh_clue"]=true; _log("無登記船隻都在霧崖方向消失。")
						else: _log("紀錄被撕掉幾頁。")},
					{"text":"詢問職員（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問職員。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_tracks"]=true; _log("職員說有人威脅他別記錄夜間船隻。")
						else: _log("職員裝作不知道。")},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("辦公室很安靜。")}
				]},
				{"id":"do2","title":"潮濕腳印","text":"地上的腳印通往倉庫方向。","options":[
					{"text":"追蹤（追蹤）","result_text":"你追蹤腳印。","effect":func():
						var r=_check_with_companion("追蹤")
						if r.success: investigator["fh_tracks"]=true; _log("腳印通往港口倉庫後門。")
						else: _log("腳印很快乾了。")},
					{"text":"檢查（偵查）","result_text":"你檢查腳印。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("腳印大小不同，至少兩個人。")
						else: _log("看不出什麼。")},
					{"text":"不理會","result_text":"你不理會。","effect":func(): _log("你專注其他線索。")}
				]},
				{"id":"do3","title":"抽屜鑰匙","text":"抽屜裡有一把生鏽鑰匙。","options":[
					{"text":"拿走鑰匙","result_text":"你拿走鑰匙。","effect":func():
						_grant_gear("lockpick_set") if false else _log("你拿到一把鑰匙，但它似乎只是普通倉庫鑰匙。"); investigator["fh_clue"]=true},
					{"text":"檢查標籤（偵查）","result_text":"你檢查標籤。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("標籤寫著『倉庫後門』。")
						else: _log("標籤模糊不清。")},
					{"text":"放回去","result_text":"你放回鑰匙。","effect":func(): _log("你不想被發現。")}
				]}
			]
		},
		"harbor_warehouse": {
			"name":"港口倉庫", "floor":"夜梟鎮",
			"desc":"港口倉庫堆滿貨箱與魚網，空氣中有鹽水與腐敗的氣味。角落裡似乎有人匆忙離開的痕跡。",
			"neighbors":["fish_market","dock_office","tavern","old_alley"],
			"events":[
				{"id":"hw1","title":"翻倒的貨箱","text":"幾個貨箱被翻倒，裡面散落著奇怪的貨物。","options":[
					{"text":"搜查貨箱（偵查）","result_text":"你搜查貨箱。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; investigator["fh_evidence_partial"]=true; _log("你找到一份沾血的貨單與奇怪符號布料。")
						else: _log("貨箱裡只有腐爛的魚。")},
					{"text":"搬開貨箱（STR）","result_text":"你嘗試搬開貨箱。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _maybe_grant_random_gear(0.5); _log("你搬開貨箱，找到一些有用物資。")
						else: _lose_hp(1, "貨箱壓傷")
						if _check_end(): return},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("倉庫裡的氣味令人作嘔。")}
				]},
				{"id":"hw2","title":"可疑腳印","text":"地上的濕腳印通往後門方向。","options":[
					{"text":"追蹤腳印（追蹤）","result_text":"你追蹤腳印。","effect":func():
						var r=_check_with_companion("追蹤")
						if r.success: investigator["fh_tracks"]=true; _log("腳印延伸到舊巷方向，似乎有人經常夜間出入。")
						else: _log("腳印在潮濕地面上模糊了。")},
					{"text":"檢查後門（偵查）","result_text":"你檢查後門。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("後門鎖被人動過手腳，最近有人頻繁使用。")
						else: _log("後門看起來很普通。")},
					{"text":"保持警戒（聆聽）","result_text":"你停下聆聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: _log("你聽見遠處有船槳入水的聲音。") else: _log("只有海浪聲。")}
				]},
				{"id":"hw3","title":"藏匿的急救箱","text":"貨架後面有一個被遺忘的急救箱。","options":[
					{"text":"打開急救箱","result_text":"你打開急救箱。","effect":func():
						if not _grant_gear("first_aid_kit"): _heal_hp(2, "急救用品"); _log("你找到急救用品。")},
					{"text":"檢查周圍（偵查）","result_text":"你檢查周圍。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_evidence_partial"]=true; _log("急救箱旁有血跡拖痕，像是有人受傷被拖走。")
						else: _log("周圍沒有其他東西。")},
					{"text":"不碰","result_text":"你不碰。","effect":func(): _log("你謹慎地離開。")}
				]}
			]
		},
		"town_square_fh": {
			"name":"鎮民廣場", "floor":"夜梟鎮",
			"desc":"夜梟鎮的廣場冷清蕭條，告示板上貼著失蹤者通報。霧氣讓廣場顯得格外空曠。",
			"neighbors":["tavern","old_alley","hotel","newspaper_fh"],
			"events":[
				{"id":"ts1","title":"失蹤通報板","text":"告示板上貼滿失蹤者照片與通報。","options":[
					{"text":"仔細閱讀（偵查）","result_text":"你閱讀通報。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("多名失蹤者最後出現地點都在港口倉庫或舊巷附近。")
						else: _log("通報太多，你一時理不出頭緒。")},
					{"text":"詢問路人（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問路人。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_rumor"]=true; _log("路人說夜裡常聽見海邊禮拜堂傳來怪異歌聲。")
						else: _log("路人匆匆離開，不願多談。")},
					{"text":"離開","result_text":"你離開廣場。","effect":func(): _log("霧氣讓你感到不安。")}
				]},
				{"id":"ts2","title":"廣場雕像","text":"廣場中央的海神雕像表面有新刻的奇怪符號。","options":[
					{"text":"檢查符號（神祕學見聞）","result_text":"你檢查符號。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["fh_evidence"]=true; _log("你認出這是某種召喚儀式的標記，可作為證據。")
						else: investigator["fh_evidence_partial"]=true; _log("符號很陌生，但你把它記錄下來。")},
					{"text":"抄下符號（偵查）","result_text":"你記錄符號。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("你詳細記錄了符號的位置與形狀。")
						else: _log("霧氣太重，你只記下一部分。")},
					{"text":"不碰雕像","result_text":"你退開。","effect":func(): _log("雕像的眼睛彷彿在霧中注視你。")}
				]},
				{"id":"ts3","title":"迷路的孩子","text":"一個孩子在廣場哭泣，說找不到回家的路。","options":[
					{"text":"安撫孩子（心理學）","result_text":"你安撫孩子。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: _heal_san(1, "幫助孩子"); investigator["fh_rumor"]=true; _log("孩子平靜下來，說他看到有人在舊巷拖著袋子。")
						else: _log("孩子仍然很害怕，但你幫他找到了方向。")},
					{"text":"帶孩子到安全處（交涉：話術/心理學/外貌/信用評級）","result_text":"你帶孩子離開。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: _log("你把孩子送到附近住戶家，對方感謝你。") else: _log("你花了些時間才找到願意幫忙的人。")},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("你心裡有些不安。")}
				]}
			]
		},
		"hotel": {
			"name":"夜梟旅館", "floor":"夜梟鎮",
			"desc":"夜梟旅館老舊昏暗，櫃檯後的登記簿沾滿灰塵。走廊深處傳來滴水聲。",
			"neighbors":["clinic","town_square_fh","seaside_chapel","church_fh"],
			"events":[
				{"id":"ht1","title":"旅館登記簿","text":"登記簿上有幾個名字被劃掉。","options":[
					{"text":"檢查登記簿（偵查）","result_text":"你檢查登記簿。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; investigator["fh_evidence_partial"]=true; _log("被劃掉的名字中，有人與失蹤案通報吻合。")
						else: _log("字跡模糊，看不清楚。")},
					{"text":"詢問櫃檯（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問櫃檯。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_rumor"]=true; _log("櫃檯說那些人半夜退房後就沒再出現。")
						else: _log("櫃檯說不記得了。")},
					{"text":"離開","result_text":"你離開櫃檯。","effect":func(): _log("旅館安靜得不自然。")}
				]},
				{"id":"ht2","title":"走廊異響","text":"走廊深處傳來滴水聲與輕微拖曳聲。","options":[
					{"text":"前去查看（聆聽）","result_text":"你仔細聆聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: _log("聲音來自漏水的管道，不是什麼威脅。") else: _lose_san(1, "走廊怪聲")
						if _check_end(): return},
					{"text":"穩住心神（POW）","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你保持冷靜。") else: _lose_san(1, "不安感")
						if _check_end(): return},
					{"text":"回到大廳","result_text":"你回到大廳。","effect":func(): _log("你決定不深入。")}
				]},
				{"id":"ht3","title":"遺留物品","text":"一間空房裡有旅客遺留的行李。","options":[
					{"text":"搜查行李（偵查）","result_text":"你搜查行李。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _maybe_grant_random_gear(0.6); _log("你在行李中找到有用的物品。")
						else: _log("行李裡只有衣物。")},
					{"text":"查看筆記（圖書館使用）","result_text":"你查看筆記。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["fh_clue"]=true; _log("筆記提到「海邊禮拜堂的鐘聲在午夜響起」。")
						else: _log("筆記內容凌亂。")},
					{"text":"不翻動","result_text":"你離開房間。","effect":func(): _log("你尊重他人遺物。")}
				]}
			]
		},
		"clinic": {
			"name":"診所", "floor":"夜梟鎮",
			"desc":"夜梟診所瀰漫消毒水氣味。醫生看起來疲憊不堪，候診區有幾個受傷的漁民。",
			"neighbors":["police_station_fh","tavern","hotel"],
			"events":[
				{"id":"cl1","title":"受傷漁民","text":"一名漁民手臂有奇怪的抓傷。","options":[
					{"text":"檢查傷口（醫學）","result_text":"你檢查傷口。","effect":func():
						var r=_check_with_companion("醫學")
						if r.success: investigator["fh_clue"]=true; _log("傷口不像魚類或工具造成，更像某種生物的爪痕。")
						else: _log("你看不出傷口來源。")},
					{"text":"詢問經過（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問漁民。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_rumor"]=true; _log("漁民說他在霧崖附近看到霧中有東西移動。")
						else: _log("漁民只是顫抖，不願回想。")},
					{"text":"離開","result_text":"你離開候診區。","effect":func(): _log("診所氣氛沉重。")}
				]},
				{"id":"cl2","title":"醫療補給","text":"診所角落有一些醫療用品。","options":[
					{"text":"請求繃帶","result_text":"你請求幫助。","effect":func():
						_heal_hp(1, "簡易包紮")},
					{"text":"請求消毒用品","result_text":"你請求消毒用品。","effect":func():
						_heal_hp(1, "消毒處理"); _log("你使用診所的消毒用品簡單處理了傷口。")},
					{"text":"不打擾","result_text":"你離開。","effect":func(): _log("醫生太忙了。")}
				]},
				{"id":"cl3","title":"失蹤者病歷","text":"醫生提到最近有失蹤者曾來診所，精神狀態異常。","options":[
					{"text":"詢問病歷（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問病歷。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_clue"]=true; _log("病歷記錄顯示失蹤者反覆提到「霧中的歌聲」與海邊禮拜堂。")
						else: _log("醫生以隱私為由拒絕透露。")},
					{"text":"觀察診所（偵查）","result_text":"你觀察診所。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _maybe_grant_random_gear(0.4); _log("你在候診區找到一個被遺落的小物品。")
						else: _log("沒有特別發現。")},
					{"text":"離開","result_text":"你離開診所。","effect":func(): _log("消毒水味讓你頭痛。")}
				]}
			]
		},
		"foggy_cliff": {
			"name":"霧崖", "floor":"夜梟鎮",
			"desc":"霧崖俯瞰著黑暗海面，濃霧幾乎遮蔽視線。懸崖邊有繩索與舊腳印。",
			"neighbors":["lighthouse","customs_office"],
			"events":[
				{"id":"fc1","title":"懸崖邊緣","text":"崖邊濕滑，海風強勁。","options":[
					{"text":"小心靠近（DEX）","result_text":"你小心靠近。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你穩住身體，觀察到崖下有洞穴入口。") else: _lose_hp(1, "崖邊滑倒")
						if _check_end(): return},
					{"text":"抓住岩石（STR）","result_text":"你抓住岩石。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: investigator["fh_map"]=true; _log("你穩住身體，看到崖下通往走私洞穴的小路。") else: _lose_hp(1, "崖邊擦傷")
						if _check_end(): return},
					{"text":"退後","result_text":"你退後。","effect":func(): _log("你決定保持距離。")}
				]},
				{"id":"fc2","title":"霧中歌聲","text":"濃霧中傳來若有似無的歌聲，讓人頭暈目眩。","options":[
					{"text":"抵抗歌聲（POW）","result_text":"你試著抵抗。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: investigator["fh_rumor"]=true; _log("你撐住心神，辨認出歌聲方向來自走私洞穴。")
						else: _lose_san(1, "霧中歌聲")
						if _check_end(): return},
					{"text":"塞住耳朵離開","result_text":"你避開歌聲。","effect":func(): _log("你退到安全距離，歌聲漸弱。")},
					{"text":"聆聽細節（聆聽）","result_text":"你仔細聆聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["fh_clue"]=true; _log("歌聲中混著人聲吟唱，像是某種儀式。")
						else: _lose_san(1, "怪異歌聲"); if _check_end(): return}
				]},
				{"id":"fc3","title":"廢棄繩索","text":"崖邊釘著一根舊繩索，通向下方。","options":[
					{"text":"檢查繩索（偵查）","result_text":"你檢查繩索。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_tracks"]=true; _log("繩索是近期固定的，有人經常使用它上下崖。")
						else: _log("繩索看起來很舊，不確定安不安全。")},
					{"text":"拉動測試（STR）","result_text":"你測試繩索。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _log("繩索還算牢固。") else: _log("繩索嘎吱作響，你不敢使用。")},
					{"text":"不碰","result_text":"你不碰繩索。","effect":func(): _log("你記下這個位置。")}
				]}
			]
		},
		"shipyard": {
			"name":"造船廠", "floor":"夜梟鎮",
			"desc":"造船廠堆滿木材與工具，半成品船隻在霧中像骸骨般矗立。",
			"neighbors":["dock_office","old_alley"],
			"events":[
				{"id":"sy1","title":"工具架","text":"工具架上有各種造船工具。","options":[
					{"text":"拿取有用工具（偵查）","result_text":"你翻找工具。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							if not _grant_gear("crowbar"): _grant_gear("rope")
							_log("你找到有用的工具。")
						else: _log("大多是生鏽的工具。")},
					{"text":"檢查木屑（偵查）","result_text":"你檢查木屑。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_tracks"]=true; _log("木屑中有新鮮足跡，通往舊巷。")
						else: _log("只是普通木屑。")},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("霧氣在船架間流動。")}
				]},
				{"id":"sy2","title":"船匠抱怨","text":"船匠說最近有人半夜借用造船廠運東西。","options":[
					{"text":"詢問細節（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問船匠。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_clue"]=true; investigator["fh_rumor"]=true; _log("船匠說那些人往舊巷和港口倉庫搬運箱子。")
						else: _log("船匠不想惹麻煩。")},
					{"text":"觀察船匠（心理學）","result_text":"你觀察船匠。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: _log("船匠很害怕，他沒有說謊。") else: _log("你看不出他是否隱瞞了什麼。")},
					{"text":"離開","result_text":"你離開造船廠。","effect":func(): _log("船匠目送你離開。")}
				]},
				{"id":"sy3","title":"藏在船底的袋子","text":"一艘半成品船底下藏著一個袋子。","options":[
					{"text":"拉出袋子（STR）","result_text":"你拉出袋子。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _maybe_grant_random_weapon(0.45); _log("袋子裡有一些物資。")
						else: _log("袋子卡住了，你沒能拉出來。")},
					{"text":"檢查袋子（偵查）","result_text":"你檢查袋子。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_evidence_partial"]=true; _log("袋子上有海神教堂徽記。")
						else: _log("你看不清袋子上的標記。")},
					{"text":"不碰","result_text":"你不碰。","effect":func(): _log("你保持警惕。")}
				]}
			]
		},
		"old_alley": {
			"name":"舊巷", "floor":"夜梟鎮",
			"desc":"狹窄潮濕的舊巷，牆壁長滿青苔。巷底堆著垃圾與廢棄木箱，氣氛陰森。",
			"neighbors":["harbor_warehouse","shipyard","town_square_fh","smugglers_cave"],
			"events":[
				{"id":"oa1","title":"牆上符號","text":"巷牆上畫著奇怪的符號，像是某種指引。","options":[
					{"text":"解讀符號（神祕學見聞）","result_text":"你解讀符號。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["fh_clue"]=true; investigator["fh_evidence"]=true; _log("符號指向走私洞穴，是一種儀式標記。")
						else: investigator["fh_evidence_partial"]=true; _log("你看不懂符號，但記錄了下來。")},
					{"text":"抄下符號（偵查）","result_text":"你抄下符號。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("你記下符號，或許之後能派上用場。")
						else: _log("光線太暗，你只記下一部分。")},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("巷子讓你感到不安。")}
				]},
				{"id":"oa2","title":"可疑人影","text":"巷底閃過一個人影，迅速消失在霧中。","options":[
					{"text":"追上去（DEX）","result_text":"你追上去。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: investigator["fh_tracks"]=true; _log("你追到巷口，看到人影往海邊禮拜堂方向跑去。")
						else: _log("你在狹窄巷道中跟丟了。")},
					{"text":"躲起來觀察（潛行）","result_text":"你躲起來。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: investigator["fh_clue"]=true; _log("你看到那人丟下一個小布袋，裡面有海神教堂徽記。")
						else: _log("你沒看到更多東西。")},
					{"text":"不追","result_text":"你不追。","effect":func(): _log("你保持謹慎。")}
				]},
				{"id":"oa3","title":"廢棄木箱","text":"巷底的木箱裡似乎有東西。","options":[
					{"text":"打開木箱（偵查）","result_text":"你打開木箱。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _maybe_grant_random_gear(0.5); _log("木箱裡有一些被丟棄的物資。")
						else: _log("木箱是空的。")},
					{"text":"小心檢查陷阱（偵查）","result_text":"你小心檢查。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _heal_hp(1, "簡易包紮"); _log("沒有陷阱，你找到一些簡易包紮用品。")
						else: _lose_hp(1, "木箱碎片割傷"); if _check_end(): return},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("你不想冒險。")}
				]}
			]
		},
		"newspaper_fh": {
			"name":"港報社", "floor":"夜梟鎮",
			"desc":"港報社堆滿舊報紙與手稿。編輯桌上有關於失蹤案與海上異象的未刊稿。",
			"neighbors":["town_square_fh","smugglers_cave","church_fh"],
			"events":[
				{"id":"nf1","title":"未刊稿","text":"桌上有一篇未刊登的報導，標題是「霧中歌聲與失蹤船員」。","options":[
					{"text":"閱讀報導（圖書館使用）","result_text":"你閱讀報導。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["fh_clue"]=true; investigator["fh_rumor"]=true; _log("報導提到失蹤案與海神教堂、走私洞穴有關。")
						else: _log("報導內容零散，缺乏證據。")},
					{"text":"詢問編輯（交涉：話術/心理學/外貌/信用評級）","result_text":"你詢問編輯。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_clue"]=true; _log("編輯說他被警告不要刊登這篇報導。")
						else: _log("編輯不願多談。")},
					{"text":"離開","result_text":"你離開報社。","effect":func(): _log("印刷油墨味很重。")}
				]},
				{"id":"nf2","title":"舊報紙檔案","text":"檔案櫃裡有多年前的舊報紙。","options":[
					{"text":"翻查檔案（圖書館使用）","result_text":"你翻查檔案。","effect":func():
						var r=_check_with_companion("圖書館使用")
						if r.success: investigator["fh_clue"]=true; _log("你找到多年前類似失蹤案的報導，地點也是霧崖附近。")
						else: _log("檔案太亂，找不到有用資訊。")},
					{"text":"快速瀏覽（偵查）","result_text":"你快速瀏覽。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_rumor"]=true; _log("你看到一張舊照片，背景是海邊禮拜堂。")
						else: _log("沒有特別發現。")},
					{"text":"離開","result_text":"你離開檔案櫃。","effect":func(): _log("灰塵讓你咳嗽。")}
				]},
				{"id":"nf3","title":"記者筆記","text":"一個筆記本掉在地上，裡面有記者的調查筆記。","options":[
					{"text":"閱讀筆記（偵查）","result_text":"你閱讀筆記。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_evidence_partial"]=true; _log("筆記記錄了海神教堂深夜活動與可疑人物。")
						else: _log("筆記字跡潦草，難以辨認。")},
					{"text":"拿走筆記","result_text":"你拿走筆記。","effect":func():
						investigator["fh_clue"]=true; _log("你收好筆記，或許能作為線索。")},
					{"text":"放回原處","result_text":"你放回筆記。","effect":func(): _log("你不想驚動他人。")}
				]}
			]
		},
		"church_fh": {
			"name":"海神教堂", "floor":"夜梟鎮",
			"desc":"海神教堂陰冷潮濕，祭壇上的海神像被霧氣籠罩。空氣中有淡淡的香料與鹽味。",
			"neighbors":["hotel","newspaper_fh"],
			"events":[
				{"id":"ch1","title":"海神祭壇","text":"祭壇上擺著奇怪的貝殼與符號，像是近期有人使用。","options":[
					{"text":"檢查祭壇（偵查）","result_text":"你檢查祭壇。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_evidence"]=true; _log("你發現祭壇下藏著儀式清單，可作為證據。")
						else: investigator["fh_evidence_partial"]=true; _log("你只看到一些奇怪的痕跡。")},
					{"text":"解讀符號（神祕學見聞）","result_text":"你解讀符號。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["fh_clue"]=true; _log("符號與霧崖、走私洞穴的儀式標記一致。")
						else: _lose_san(1, "異樣符號"); if _check_end(): return},
					{"text":"離開祭壇","result_text":"你離開祭壇。","effect":func(): _log("你感到一陣寒意。")}
				]},
				{"id":"ch2","title":"牧師詢問","text":"牧師神情緊張，聲稱一切都是正常祈福儀式。","options":[
					{"text":"追問（交涉：話術/心理學/外貌/信用評級）","result_text":"你追問牧師。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["fh_rumor"]=true; _log("牧師慌張地說「那些聲音不是我們召來的」。")
						else: _log("牧師堅持什麼都不知道。")},
					{"text":"觀察神情（心理學）","result_text":"你觀察牧師。","effect":func():
						var r=_check_with_companion("心理學")
						if r.success: investigator["fh_clue"]=true; _log("牧師明顯在害怕什麼，他不是主謀，但知道內情。")
						else: _log("你看不出更多東西。")},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("牧師目送你離開，神情複雜。")}
				]},
				{"id":"ch3","title":"祈禱長椅","text":"長椅下有一個被遺落的小包。","options":[
					{"text":"檢查小包（偵查）","result_text":"你檢查小包。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("holy_symbol"); _log("你找到一個護身符。")
						else: _log("小包裡只有舊禱文。")},
					{"text":"安靜休息","result_text":"你短暫休息。","effect":func():
						_heal_san(1, "短暫祈禱"); _log("安靜的片刻讓你稍微平靜。")},
					{"text":"離開","result_text":"你離開教堂。","effect":func(): _log("鐘聲在霧中迴盪。")}
				]}
			]
		},
		"seaside_chapel": {
			"name":"海邊禮拜堂", "floor":"夜梟鎮",
			"desc":"破舊的海邊禮拜堂半塌在岩石旁，海風從破窗灌入。地上有蠟燭燒盡的痕跡。",
			"neighbors":["hotel"],
			"events":[
				{"id":"sc1","title":"燒盡的蠟燭","text":"地上有大量蠟燭殘骸，似乎最近有人在此舉行儀式。","options":[
					{"text":"檢查蠟燭痕跡（偵查）","result_text":"你檢查痕跡。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; investigator["fh_evidence"]=true; _log("蠟燭排列成儀式圖形，你記錄下來作為證據。")
						else: investigator["fh_evidence_partial"]=true; _log("你能看出有人在此聚會，但細節不清。")},
					{"text":"聆聽風聲（聆聽）","result_text":"你聆聽周圍。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["fh_rumor"]=true; _log("風聲中夾雜著遠處洞穴傳來的迴響。")
						else: _log("只有海風呼嘯。")},
					{"text":"離開","result_text":"你離開禮拜堂。","effect":func(): _log("破窗外的霧像在移動。")}
				]},
				{"id":"sc2","title":"破損聖像","text":"一尊海神聖像被打碎，碎片散落一地。","options":[
					{"text":"檢查碎片（偵查）","result_text":"你檢查碎片。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("sacred_stone_fragment"); _log("你找到一塊刻有符文的石片。")
						else: _log("只是普通碎石。")},
					{"text":"感受異樣（POW）","result_text":"你集中精神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你感到一股不安的氣息，但成功穩住心神。") else: _lose_san(1, "異樣氣息")
						if _check_end(): return},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("你不想久留。")}
				]},
				{"id":"sc3","title":"地下暗格","text":"你發現地板下有一個暗格。","options":[
					{"text":"撬開暗格（STR）","result_text":"你嘗試撬開。","effect":func():
						var bonus := 20 if _has_item("crowbar") else 0
						var r=_check_with_companion("STR", bonus)
						if r.success: _maybe_grant_random_weapon(0.35); investigator["fh_evidence_partial"]=true; _log("暗格裡有儀式用品與一些物資。")
						else: _log("暗格卡得很緊。")},
					{"text":"檢查暗格（偵查）","result_text":"你檢查暗格。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_clue"]=true; _log("暗格周圍有頻繁開合的痕跡，通往走私洞穴的人可能在此藏東西。")
						else: _log("你看不出暗格如何打開。")},
					{"text":"不動","result_text":"你不動暗格。","effect":func(): _log("你先記下位置。")}
				]}
			]
		},
		"smugglers_cave": {
			"name":"走私洞穴", "floor":"夜梟鎮",
			"desc":"霧崖下方的潮濕洞穴，堆著走私貨箱與火把。洞穴深處傳來水聲與低沉迴響。",
			"neighbors":["old_alley","newspaper_fh"],
			"events":[
				{"id":"sm1","title":"走私貨箱","text":"洞穴裡堆著走私貨箱，有些已被打開。","options":[
					{"text":"搜查貨箱（偵查）","result_text":"你搜查貨箱。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_evidence"]=true; _maybe_grant_random_gear(0.5); _log("你找到走私名單與儀式物品，這是重要證據。")
						else: investigator["fh_evidence_partial"]=true; _log("你找到一些可疑物品，但不夠完整。")},
					{"text":"聆聽洞穴深處（聆聽）","result_text":"你聆聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["fh_clue"]=true; _log("你聽見深處有水流聲與低語，像是有人在活動。")
						else: _log("只有滴水聲。")},
					{"text":"離開","result_text":"你退出洞穴。","effect":func(): _log("洞穴裡的空氣令人窒息。")}
				]},
				{"id":"sm2","title":"儀式痕跡","text":"洞穴深處有蠟燭與粉筆畫成的圓環，地上有乾涸的暗色痕跡。","options":[
					{"text":"調查儀式痕跡（偵查）","result_text":"你調查痕跡。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_evidence"]=true; investigator["fh_clue"]=true; _log("你找到儀式殘留物與失蹤者遺物，真相逐漸清晰。")
						else: _lose_san(1, "不祥痕跡"); if _check_end(): return},
					{"text":"解讀圓環（神祕學見聞）","result_text":"你解讀圓環。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: investigator["fh_clue"]=true; _log("這是呼喚海霧異物的儀式，但儀式似乎已被中斷。")
						else: _lose_san(1, "褻瀆符號"); if _check_end(): return},
					{"text":"破壞痕跡（STR）","result_text":"你破壞痕跡。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: investigator["fh_ritual_disrupted"]=true; _log("你抹掉圓環與蠟燭，洞穴中的壓迫感稍微減輕。")
						else: _log("你試著破壞，但手在發抖。")}
				]},
				{"id":"sm3","title":"洞穴深處的迴響","text":"洞穴深處傳來奇怪的迴響，彷彿有什麼在霧中呼吸。","options":[
					{"text":"穩住心神（POW）","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你壓下恐懼，沒有失去理智。") else: _lose_san(rng.randi_range(1,2), "洞穴異象")
						if _check_end(): return},
					{"text":"舉起光源觀察（偵查）","result_text":"你舉起光源。","effect":func():
						var has_light := _has_item("lighter_matches") or _has_item("lantern") or _has_item("flashlight")
						if not has_light:
							_log("你沒有可靠光源，黑暗讓你什麼都看不清。")
							return
						var r=_check_with_companion("偵查")
						if r.success: investigator["fh_evidence"]=true; _log("光線下你看到牆上刻著名字——都是失蹤者。這是決定性證據。")
						else: _lose_san(1, "牆上名字"); if _check_end(): return},
					{"text":"立刻撤退","result_text":"你撤退。","effect":func(): _log("你退出洞穴深處，冷汗直流。")}
				]}
			]
		}
	}


func _init_whispers_fogport_drug_map() -> void:
	house_map_state = {
		"floor": "夜梟鎮",
		"current": "hospital_entrance",
		"triggered": {"fogport_hospital": ["wf_h3"]},
		"landmarks": _whispers_fogport_drug_landmarks(),
		"escaped": false,
		"needs_center": true,
		"wf_sample_obtained": false,
		"wf_antidote_ready": false,
		"wf_ina_rescued": false,
		"wf_ina_trust": false,
		"wf_ina_safehouse": "",
		"wf_ina_as_companion": false,
		"wf_ina_dead": false,
		"wf_ina_ignored": false,
		"wf_ina_rescue_event_done": false,
		"wf_evelyn_dead": false,
		"wf_ritual_stopped": false,
		"wf_marcus_defeated": false,
		"wf_drug_use_count": 0,
		"wf_full_moon_days_left": 5,
		"wf_full_moon_deadline": game_minutes + 5 * 1440,
		"wf_ina_rescue_minute": -1,
		"wf_ina_care_deadline": -1,
		"wf_ina_mind_tracked": false,
		"wf_ina_rescue_deadline": game_minutes + 2 * 1440,
		"wf_ina_rescue_failed_news_shown": false,
		"wf_ina_death_cause": "",
		"wf_ina_chatter_seen": {},
		"wf_dream_clue_observatory": false,
		"wf_cannery_infiltrated": false,
		"wf_quiet_house_infiltrated": false
	}
	investigator["wf_ina_met"] = bool(investigator.get("wf_ina_met", false))
	_log("[b][color=#f4a261]夜梟鎮的夜色比想像中更沉。艾琳·卡特醫生在夜梟鎮立綜合醫院等你，三名記憶空白的患者、失控的夢囈，以及名為「蒼白之露」的藥物，把這座小鎮推向滿月之夜的邊緣。[/color][/b]")

func _wf_has_sample() -> bool:
	return bool(house_map_state.get("wf_sample_obtained", false)) or bool(investigator.get("wf_has_pale_dew_sample", false))

func _wf_mark_sample() -> void:
	house_map_state["wf_sample_obtained"] = true
	investigator["wf_has_pale_dew_sample"] = true

func _wf_ina_available() -> bool:
	return bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false))

func _wf_ina_is_companion() -> bool:
	var c := _get_companion_by_id("ina_lane")
	return _wf_ina_available() and bool(house_map_state.get("wf_ina_as_companion", false)) and not c.is_empty() and int(c.get("hp", 0)) > 0

func _wf_make_ina_companion_data() -> Dictionary:
	return {
		"id": "ina_lane",
		"name": "伊娜·萊恩",
		"role": "脫教者/藝術系學生",
		"portrait": "res://assets/portraits/ina_lane.jpg",
		"hp": 9,
		"max_hp": 9,
		"san": 45,
		"max_san": 55,
		"mp": 10,
		"luck": 50,
		"credit_rating": 20,
		"attrs": {"STR": 40, "CON": 45, "SIZ": 45, "DEX": 55, "APP": 65, "INT": 70, "POW": 60, "EDU": 55, "LUCK": 50},
		"skills": {
			"偵查": 55,
			"聆聽": 50,
			"心理學": 45,
			"潛行": 40,
			"閃避": 27,
			"圖書館使用": 45,
			"技藝(繪畫)": 70,
			"說服": 35,
			"話術": 30,
			"神祕學見聞": 25,
			"急救": 30,
			"格鬥(鬥毆)": 25
		}
	}

func _wf_ina_join_companion() -> void:
	if not _wf_ina_available():
		_log("伊娜不在你身邊。")
		return
	if _has_companion_id("ina_lane"):
		_log("伊娜已經在你身邊了。")
		return
	if not _has_companion_slot():
		_log("[color=#f4a261]同行者已滿（最多 3 人）。請先讓一位同行者離隊，再邀請伊娜。[/color]")
		return
	_add_companion_member(_wf_make_ina_companion_data())
	house_map_state["wf_ina_as_companion"] = true
	house_map_state["wf_ina_safehouse"] = "with_player"
	house_map_state["wf_ina_trust"] = true
	house_map_state["wf_ina_care_deadline"] = -1
	house_map_state["wf_ina_mind_tracked"] = false
	_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n『我可以跟著你……至少我知道他們的習慣、暗號，還有那些夢會把人帶往哪裡。』\n[color=#90be6d]伊娜加入同行。[/color]")
	_update_status()

func _wf_ina_set_safehouse(place: String, text: String = "") -> void:
	if not _wf_ina_available():
		_log("伊娜不在你身邊。")
		return
	if _has_companion_id("ina_lane"):
		_remove_companion_member("ina_lane")
	house_map_state["wf_ina_as_companion"] = false
	house_map_state["wf_ina_safehouse"] = place
	house_map_state["wf_ina_trust"] = true
	house_map_state["wf_ina_care_deadline"] = -1
	house_map_state["wf_ina_mind_tracked"] = false
	if text != "":
		_log(text)
	_update_status()

func _wf_ina_remove_companion_if_needed(reason: String = "") -> void:
	if _has_companion_id("ina_lane"):
		_remove_companion_member("ina_lane")
		house_map_state["wf_ina_as_companion"] = false
		if reason != "":
			_log(reason)

func _wf_ina_leave_companion(reason: String = "") -> void:
	if not _has_companion_id("ina_lane"):
		_log("伊娜目前不在同行隊伍中。")
		return
	_remove_companion_member("ina_lane")
	house_map_state["wf_ina_as_companion"] = false
	house_map_state["wf_ina_safehouse"] = "evelyn"
	if reason != "":
		_log(reason)
	else:
		_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n『好……我先留在這裡。你要小心。』")
	_update_status()


func _wf_evelyn_hospital_chat(topic: String) -> void:
	var steps: Array[String] = []
	match topic:
		"case":
			steps = [
				"[b]艾琳·卡特[/b]\n『夜梟鎮最近幾個月的異常病例都很相似：失眠、幻聽、對某個聲音產生依賴。』",
				"[b]艾琳·卡特[/b]\n『我一開始以為是藥物濫用，但檢體裡那種成分不像普通毒品。它更像……被設計來打開某種門。』",
				"[b]艾琳·卡特[/b]\n『如果蒼白之露真的和教團有關，那他們不是在治療人，而是在挑選能聽見『低語』的人。』"
			]
		"ina":
			if bool(house_map_state.get("wf_ina_dead", false)) and not bool(house_map_state.get("wf_ina_rescued", false)):
				steps = [
					"[b]艾琳·卡特[/b]\n『……伊娜的消息，我看到了。說實話，我到現在都還希望那只是誤報。』",
					"[b]艾琳·卡特[/b]\n『我很遺憾，沒能及時把她從那群人手裡救出來。她本來還那麼年輕，還有很多事沒來得及說清楚。』",
					"[b]艾琳·卡特[/b]\n『但為了讓她安息，我們不能就這樣停下。中和劑要做出來，靜謐之家也必須被阻止——不然還會有下一個伊娜。』"
				]
			elif bool(house_map_state.get("wf_ina_dead", false)):
				steps = [
					"[b]艾琳·卡特[/b]\n『伊娜……還是沒能撐下來。我很遺憾。』",
					"[b]艾琳·卡特[/b]\n『她留下來的線索不能白費。就算她不在了，我們也要把中和劑和這起事件的真相查到底。』"
				]
			else:
				steps = [
					"[b]艾琳·卡特[/b]\n『伊娜很聰明，但她太累了。長期被夢境和藥物影響，會讓人分不清哪些是記憶、哪些是幻覺。』",
					"[b]艾琳·卡特[/b]\n『她提到的儀式、地點、聲音……我不敢全當成假的。這座城裡，太多怪事都有人先說成『壓力太大』帶過。』"
				]
		"town":
			steps = [
				"[b]艾琳·卡特[/b]\n『夜梟鎮雖然只是個中型城鎮，但醫院急診室比你想像的忙。』",
				"[b]艾琳·卡特[/b]\n『工人、學生、流浪漢……不同的人，卻會帶著相似的傷口和恐懼來。這不是巧合。』"
			]
		_:
			steps = ["[b]艾琳·卡特[/b]\n『如果你要問我，我只能說：別在這座鎮上太相信安靜。』"]
	_wf_evelyn_chat_step(steps, 0)

func _wf_evelyn_chat_step(steps: Array[String], idx: int, sub_idx: int = 0) -> void:
	if _check_end():
		return
	if idx >= steps.size():
		_show_house_map()
		return
	var pieces: Array[String] = _split_text_on_closing_quotes(str(steps[idx]))
	if sub_idx >= pieces.size():
		_wf_evelyn_chat_step(steps, idx + 1, 0)
		return
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", pieces[sub_idx])
	_clear_choices()
	var has_more_piece := sub_idx < pieces.size() - 1
	var next_label := "繼續" if (has_more_piece or idx < steps.size() - 1) else "結束"
	_add_choice(next_label, func(_more=has_more_piece, _si=sub_idx):
		if _more:
			_wf_evelyn_chat_step(steps, idx, _si + 1)
		else:
			_advance_game_time(1, "與隊友交談")
			_wf_evelyn_chat_step(steps, idx + 1, 0)
	, false, -1, "", [], Color("#4f7899"))
func _wf_evelyn_treat_player() -> void:
	if bool(house_map_state.get("wf_evelyn_dead", false)):
		_log("[color=#f4a261]艾琳目前無法提供治療。[/color]")
		_show_house_map()
		return
	var hp_before := int(investigator.get("hp", 0))
	var max_hp := int(investigator.get("max_hp", 0))
	var injured_in_combat := bool(investigator.get("injured_in_combat", false)) and hp_before < max_hp
	var dying := bool(investigator.get("dying", false))
	var stabilized := bool(investigator.get("temp_hp_stabilized", false))
	if not injured_in_combat and not (dying and stabilized):
		_log("[color=#f4a261]艾琳：「我只能在你經歷戰鬥並受傷後，幫你做一次緊急處理。」[/color]")
		_show_house_map()
		return
	if bool(investigator.get("medicine_treated_this_injury", false)):
		_log("[color=#f4a261]艾琳：「這次戰鬥造成的傷勢我已經處理過一次了，先別再勉強。」[/color]")
		_show_house_map()
		return
	if dying and not stabilized:
		_log("[color=#f4a261]艾琳警告：「你現在太危急了，這種狀況得先穩定下來，不能直接當作一般治療。」[/color]")
		_show_house_map()
		return
	_advance_game_time(10, "艾琳治療")
	_log("艾琳讓你坐下，迅速檢查傷口並做緊急處理。")
	var roll := _roll_d100()
	var success := roll <= 90
	_log("[color=#b8c0ff]艾琳協助治療[/color]（固定 90%）：擲出 %d / 目標 90 → [b]%s[/b]" % [roll, "成功" if success else "失敗"])
	# 無論成功與否，本次戰鬥受傷後僅能治療一次
	investigator["medicine_treated_this_injury"] = true
	if not success:
		_log("艾琳盡力止血包紮，但這次處理效果不佳，傷勢沒有明顯改善。")
		_update_status()
		_show_house_map()
		return
	var heal := rng.randi_range(1, 3)
	var new_hp := mini(max_hp, maxi(1, hp_before) + heal) if (dying and stabilized) else mini(max_hp, hp_before + heal)
	investigator["hp"] = new_hp
	investigator["injured_in_combat"] = false
	if dying and stabilized:
		investigator["dying"] = false
		investigator["temp_hp_stabilized"] = false
		investigator["temp_hp"] = 0
		investigator["shock_unconscious"] = false
		if bool(investigator.get("mp_exhausted", false)) and int(investigator.get("mp", 0)) <= 0:
			investigator["unconscious"] = true
		else:
			investigator["unconscious"] = false
	_log("[color=#90be6d]艾琳治療成功：恢復 %d HP（HP %d/%d）。[/color]" % [new_hp - hp_before, int(investigator.get("hp",0)), max_hp])
	_check_major_wound_recovery()
	_update_status()
	_show_house_map()

func _wf_evelyn_can_join() -> bool:
	return bool(house_map_state.get("wf_antidote_ready", false)) \
		and not bool(house_map_state.get("wf_evelyn_dead", false))

func _wf_evelyn_is_companion() -> bool:
	var c := _get_companion_by_id("evelyn_carter")
	return bool(house_map_state.get("wf_evelyn_as_companion", false)) and not c.is_empty() and int(c.get("hp", 0)) > 0

func _wf_make_evelyn_companion_data() -> Dictionary:
	return {
		"id": "evelyn_carter",
		"name": "艾琳·卡特",
		"role": "急診醫師",
		"portrait": "res://assets/portraits/evelyn_carter.jpg",
		"hp": 10,
		"max_hp": 10,
		"san": 60,
		"max_san": 65,
		"mp": 10,
		"luck": 45,
		"credit_rating": 45,
		"equipped_weapon": "scalpel",
		"weapons": ["unarmed", "scalpel"],
		"items": ["first_aid_kit", "antiseptic", "bandage", "smelling_salts"],
		"max_item_slots": 8,
		"attrs": {"STR": 40, "CON": 55, "SIZ": 50, "DEX": 55, "APP": 60, "INT": 75, "POW": 55, "EDU": 80, "LUCK": 45},
		"skills": {
			"醫學": 95,
			"急救": 95,
			"心理學": 60,
			"科學(生物學)": 50,
			"科學(藥學)": 50,
			"偵查": 45,
			"聆聽": 40,
			"說服": 45,
			"話術": 40,
			"圖書館使用": 70,
			"閃避": 27,
			"格鬥(鬥毆)": 25
		}
	}

func _wf_evelyn_join_companion() -> void:
	if not _wf_evelyn_can_join():
		_log("[color=#f4a261]艾琳目前還不能同行。[/color]")
		return
	if _has_companion_id("evelyn_carter"):
		_log("艾琳已經在你身邊了。")
		return
	if not _has_companion_slot():
		_log("[color=#f4a261]同行者已滿（最多 3 人）。請先讓一位同行者離隊，再邀請艾琳。[/color]")
		return
	_add_companion_member(_wf_make_evelyn_companion_data())
	house_map_state["wf_evelyn_as_companion"] = true
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『我帶上藥包了。』她把診療記錄與藥劑塞進背包，『伊娜這段時間就先交給我。如果你要追靜謐之家和幕後藥頭，我不會再只待在診療裡等待了。』\n[color=#90be6d]艾琳加入同行。[/color]")
	_update_status()

func _wf_evelyn_leave_companion(reason: String = "") -> void:
	if _has_companion_id("evelyn_carter"):
		_remove_companion_member("evelyn_carter")
		house_map_state["wf_evelyn_as_companion"] = false
		if reason != "":
			_log(reason)
		else:
			_log("[color=#adb5bd]艾琳暫時留在醫院。[/color]")
		_update_status()

func _wf_location_entry_flag(lm_id: String) -> String:
	return "wf_entry_seen_%s" % lm_id

func _wf_should_trigger_location_entry(lm_id: String) -> bool:
	if house_map_state.is_empty() or selected_scenario_id != "whispers_fogport_drug":
		return false
	var lm: Dictionary = house_map_state.get("landmarks", {})
	if not lm.has(lm_id):
		return false
	if lm_id == "nightowl_black_market" and not bool(house_map_state.get("wf_black_market_ina_scene_seen", false)) and bool(house_map_state.get("wf_ina_antidote_injected", false)) and _wf_ina_is_companion():
		return true
	if lm_id == "nightowl_black_market" and bool(house_map_state.get("wf_black_market_ina_scene_seen", false)) and not bool(house_map_state.get("wf_black_market_tiny_meeting_seen", false)) and _wf_ina_is_companion():
		return true
	if bool(house_map_state.get(_wf_location_entry_flag(lm_id), false)):
		return false
	if lm_id == "fogport_hospital":
		return true
	return _wf_location_entry_scenes().has(lm_id)

func _wf_trigger_location_entry(lm_id: String) -> void:
	if lm_id == "nightowl_black_market" and not bool(house_map_state.get("wf_black_market_ina_scene_seen", false)) and bool(house_map_state.get("wf_ina_antidote_injected", false)) and _wf_ina_is_companion():
		house_map_state["wf_black_market_ina_scene_seen"] = true
		_show_wf_black_market_ina_scene()
		return
	if lm_id == "nightowl_black_market" and bool(house_map_state.get("wf_black_market_ina_scene_seen", false)) and not bool(house_map_state.get("wf_black_market_tiny_meeting_seen", false)) and _wf_ina_is_companion():
		house_map_state["wf_black_market_tiny_meeting_seen"] = true
		_show_wf_black_market_tiny_meeting_scene()
		return
	if lm_id == "fogport_hospital":
		house_map_state[_wf_location_entry_flag(lm_id)] = true
		_show_wf_hospital_first_meeting()
		return
	var scenes: Dictionary = _wf_location_entry_scenes()
	if not scenes.has(lm_id):
		_show_house_map()
		return
	house_map_state[_wf_location_entry_flag(lm_id)] = true
	var scene: Dictionary = scenes.get(lm_id, {})
	var lines: Array = scene.get("lines", [])
	if lines.is_empty():
		var oc0 = scene.get("on_complete", null)
		if oc0 is Callable and (oc0 as Callable).is_valid():
			(oc0 as Callable).call()
		_show_house_map()
		return
	_wf_location_entry_step(lm_id, lines, 0)

func _wf_location_entry_step(lm_id: String, lines: Array, idx: int, sub_idx: int = 0) -> void:
	if _check_end():
		return
	if idx >= lines.size():
		var scenes: Dictionary = _wf_location_entry_scenes()
		var scene: Dictionary = scenes.get(lm_id, {})
		var oc = scene.get("on_complete", null)
		if oc is Callable and (oc as Callable).is_valid():
			(oc as Callable).call()
		_show_house_map()
		return
	var entry: Dictionary = lines[idx] if lines[idx] is Dictionary else {"text": str(lines[idx])}
	var text := str(entry.get("text", ""))
	var portrait := str(entry.get("portrait", ""))
	var pieces: Array[String] = _split_text_on_closing_quotes(text)
	if sub_idx >= pieces.size():
		_wf_location_entry_step(lm_id, lines, idx + 1, 0)
		return
	var piece_text := pieces[sub_idx]
	if portrait != "":
		_log_with_portrait(portrait, piece_text)
	else:
		_log(piece_text)
	_clear_choices()
	var has_more_piece := sub_idx < pieces.size() - 1
	var next_label := "繼續" if (has_more_piece or idx < lines.size() - 1) else "結束"
	_add_choice(next_label, func(_more=has_more_piece, _si=sub_idx):
		if _more:
			_wf_location_entry_step(lm_id, lines, idx, _si + 1)
		else:
			_advance_game_time(1, "觀察/對話")
			_wf_location_entry_step(lm_id, lines, idx + 1, 0)
	)

func _wf_location_entry_scenes() -> Dictionary:
	var inv_name := str(investigator.get("name", "調查員"))
	return {
		"combat_test_arena": {
			"lines": [
				{"text":"[b]戰鬥測試場[/b]\n臨時搭起的測試場安靜得有些不自然，只有標線與木樁提醒你這裡是拿來演練的。"},
				{"text":"[b]戰鬥測試場[/b]\n你可以在這裡測試戰鬥流程。準備好就從調查/任務/互動中選擇測試敵人。"}
			]
		},
		"hospital_entrance": {
			"lines": [
				{"text":"[b]醫院入口大廳[/b]\n夜梟鎮立綜合醫院的自動門在你面前滑開，又緩緩合上。大廳冷白的燈光從門縫漏出，混著消毒水與酒精的氣味迎面襲來。"},
				{"text":"[b]醫院入口大廳[/b]\n掛號櫃檯前排著零星病患，牆上的公告欄貼滿夜間門診與心理衛生傳單。"},
				{"text":"[b]醫院入口大廳[/b]\n你向櫃檯人員詢問起艾琳·卡特醫生，櫃檯人員撥通電話後，確認了你的身分，禮貌的告知你艾琳醫生診療室的位置。"}
			]
		},
		"city_morgue": {
			"lines": [
				{"text":"[b]市立停屍間[/b]\n冷藏櫃的嗡鳴在狹窄走廊裡迴盪，寒氣從金屬門縫滲出。值班員工不太願意多談，只說最近「怪病」死者的報告被上頭催著快點結案。"},
				{"text":"[b]市立停屍間[/b]\n你瞥見檯面上的屍檢摘要：低體溫、眼球震顫、不明生物鹼。最後一行備註被反覆劃線——「死者入睡前仍在微笑」。"},
				{"text":"[b]市立停屍間[/b]\n這裡的紀錄或許能證明蒼白之露不只是普通毒品。"}
			]
		},
		"old_oak_pharmacy": {
			"lines": [
				{"text":"[b]老橡樹藥局[/b]\n藥局門鈴發出乾澀的聲響，櫃台後的藥師警覺地抬眼，像是把每個陌生人都先當成麻煩。空氣中有薄荷與酒精混合的氣味。"},
				{"text":"[b]老橡樹藥局[/b]\n你注意到後台採購單邊角露出不尋常的化學試劑名稱，墨水很新。有人匆忙蓋過舊帳，但蓋得不夠乾淨。"},
				{"text":"[b]老橡樹藥局[/b]\n若蒼白之露的原料或稀釋劑是從合法管道取得，這裡可能留有痕跡。你得想辦法讓藥師開口，或自己找出採購紀錄。"}
			]
		},
				"town_archive": {
			"lines": [
				{"text":"[b]鎮立檔案館[/b]\n紙張、灰塵與舊墨水的氣味混在一起。檔案館安靜得過分，只有翻頁聲偶爾提醒你這裡還有人。"},
				{"text":"[b]鎮立檔案館[/b]\n索引卡上能看到零碎的關鍵字：1950s 沼澤怪病、精神病院失火、觀測站異常星象。夜梟鎮的噩夢似乎不是第一次發生。"},
				{"text":"[b]鎮立檔案館[/b]\n如果你能把舊紀錄與現在的失蹤案串起來，也許就能找到靜謐之家真正想打開的「門」在哪裡。"}
			]
		},
				"health_annex": {
			"lines": [
				{"text":"[b]衛生分署附樓[/b]\n附樓的公告欄貼滿過期衛教單，走廊燈有一盞不停閃爍。這裡像是被鎮公所遺忘的角落，卻仍保留著公共衛生的紀錄。"},
				{"text":"[b]衛生分署附樓[/b]\n你聽說有異常病例通報被延遲處理，部分文件甚至沒有正式編號。若有人想掩蓋蒼白之露的擴散，這裡會有痕跡。"},
				{"text":"[b]衛生分署附樓[/b]\n調查時留意被抽走的檔案與重複的症狀描述。你要找的不是單一病人，而是一條被壓下去的模式。"}
			]
		},
		"back_alley_clinic": {
			"lines": [
				{"text":"[b]後巷診所[/b]\n診所藏在窄巷深處，招牌燈管閃爍不定。空氣裡混著廉價消毒水與焦慮汗味，候診的人都避免與你對視。"},
				{"text":"[b]後巷診所[/b]\n這種地方常是買不到合法處方的人最後的去處，也可能是黑市藥物流入鎮民手中的缺口。蒼白之露的名字，也許在這裡被換成另一個稱呼。"},
				{"text":"[b]後巷診所[/b]\n你得小心問話的方式——太像警察會讓人閉嘴，太像買家會讓人試探。你需要的是線索，不是一瓶來路不明的藥。"}
			]
		},
		"silver_moon_bar": {
			"lines": [
				{"text":"[b]銀月爵士酒吧[/b]\n爵士樂像薄煙一樣蓋住角落的低語。酒客們笑得很用力，但有幾雙眼睛在聽到「白淚」時明顯閃了一下。"},
				{"text":"[b]銀月爵士酒吧[/b]\n吧檯下的酒漬聞起來不只像威士忌，還有一種甜膩得過頭的香氣。黑市掮客、落魄記者、失眠的鎮民，都可能知道一點你缺的碎片。"},
				{"text":"[b]銀月爵士酒吧[/b]\n你可以花錢、花話術，或只是靜靜聽。這裡的人不怕怪談，怕的是說錯話的人消失在暗巷裡。"}
			]
		},
		"bluecrow_pawnshop": {
			"lines": [
				{"text":"[b]藍烏鴉當鋪[/b]\n當鋪裡的燈光昏黃，玻璃櫃後堆著來路不明的手錶、戒指與舊相機。老闆的眼神先掃過你的口袋，再掃過你的表情。"},
				{"text":"[b]藍烏鴉當鋪[/b]\n急需用錢的人常把祕密一起典當。若有人為了買「白淚」或逃離教團而變賣家當，這裡可能留下名字、物品或時間。"},
				{"text":"[b]藍烏鴉當鋪[/b]\n你要找的不是便宜貨，而是能把人和事件連起來的東西。問得太直接，老闆只會把你當成另一個麻煩。"}
			]
		},
		"convenience_store_24": {
			"lines": [
				{"text":"[b]24小時便利店[/b]\n冷白的日光燈把狹窄的走道照得一覽無遺。貨架上堆著罐頭、麵包、電池與廉價雨具，收銀台旁的微波爐還殘留著加熱食品的油味。"},
				{"text":"[b]24小時便利店[/b]\n店員打著哈欠整理帳本，玻璃門偶爾被夜風推得輕響。在這座鎮上，這裡算是少數還能讓人暫時喘口氣的普通地方。"}
			]
		},
				"nightowl_herald": {
			"lines": [
				{"text":"[b]夜梟先驅報[/b]\n報社裡只亮著一盞桌燈，紙張與咖啡的氣味混在一起。未刊稿堆得老高，像一座被壓住的聲音之塔。"},
				{"text":"[b]夜梟先驅報[/b]\n你一眼就看到被紅筆劃掉的標題殘句——滿月、觀測站、藍色藥物。有人不想讓這則報導見光。"},
				{"text":"[b]夜梟先驅報[/b]\n記者未必信任你，但他們可能比任何人都清楚鎮上哪些話題會讓人「消失」。你需要問出撤稿的壓力來源。"}
			]
		},
		"fogport_bookstore": {
			"lines": [
				{"text":"[b]夜梟舊書店[/b]\n書店狹窄而溫暖，紙頁的霉味與木架的舊香混在一起。老闆抬頭看你一眼，又低頭回到書頁，彷彿早已習慣怪人。"},
				{"text":"[b]夜梟舊書店[/b]\n神祕學、地方誌、精神醫學的書被隨意放在同一排。若靜謐之家的「先知」曾在鎮上活動，這裡可能有人記得他買過什麼書。"},
				{"text":"[b]夜梟舊書店[/b]\n你要找的不只是禁書，而是理解蒼白之露如何被包裝成救贖的語言。知識有時能救命，有時也會讓人看見不該看的東西。"}
			]
		},
		"fogport_hotel": {
			"lines": [
				{"text":"[b]夜梟旅館[/b]\n旅館大廳安靜得近乎空白，櫃檯鈴沒人按，牆上的時鐘慢了一拍。住客名冊半掩著，像在邀請也像在警告。"},
				{"text":"[b]夜梟旅館[/b]\n外地來的教團成員、失蹤者、或偷偷觀察鎮上動靜的人，都可能在這裡留下入住紀錄。夜梟旅館看起來普通，正適合藏不普通的人。"},
				{"text":"[b]夜梟旅館[/b]\n你得留意最近幾天的房客、未退房的行李與深夜出入的時間。別驚動櫃檯，先看清誰在看你。"}
			]

		},
		"dock7_warehouse": {
			"lines": [
				{"text":"[b]七號鐵門倉庫[/b]\n生鏽鐵門半掩著，巷子裡的積水映出倉庫內昏暗的燈光。堆高的封箱投下長長陰影，空氣裡混著鐵鏽與化學刺鼻味。"},
				{"text":"[b]七號鐵門倉庫[/b]\n這種地方是貨物流動的死角，也是謊言流動的中繼站。蒼白之露的原料、成品或偽裝貨物，都可能在這裡換手。"},
				{"text":"[b]七號鐵門倉庫[/b]\n你需要確認最近的夜間搬運與貨箱標記。若聽到不該出現的腳步聲，先找掩護——倉庫裡的工人未必只是工人。"}
			]
		},
		"abandoned_cannery": {
			"lines": [
				{"text":"[b]廢棄罐頭工廠[/b]\n工廠內瀰漫著甜膩潮濕的異味，像腐爛花瓣泡在酒精裡。停擺的輸送帶旁，玻璃管與鐵槽被改造成粗糙的蒸餾設備。"},
				{"text":"[b]廢棄罐頭工廠[/b]\n這裡很可能就是蒼白之露的提煉地。你看見藍白色結晶殘留在金屬邊緣，燈光一照，泛著不安的珍珠色澤。"},
				{"text":"[b]廢棄罐頭工廠[/b]\n若要取得原液樣本，潛行或強行突破都可能付出代價。記住艾琳的目的：你需要的是證據與樣本，不是把自己變成下一個病患。"}
			]
		},

		"lighthouse_watch": {
			"lines": [
				{"text":"[b]廢棄鐘樓[/b]\n鐘樓的木梯在風裡吱嘎作響，冷風從破窗灌入，讓整座塔像一根插進夜色的針。遠方的鎮區燈火零落，安靜得不正常。"},
				{"text":"[b]廢棄鐘樓[/b]\n流浪者說最近滿月前的夜晚特別反常，鐘聲偶爾會自己響起，像有人在塔頂低語。那些聲音與靜謐之家的儀式傳聞重疊得令人不安。"},
				{"text":"[b]廢棄鐘樓[/b]\n若觀測站的儀式真的會影響整座鎮，這座高處可能是最早看見異象的地方。你心想這裡或許有仔細調查的必要。"}
			]
		},
		"fish_dock": {
			"lines": [
				{"text":"[b]暗巷卸貨場[/b]\n潮濕霉味、機油與鐵鏽味混在一起。工人忙著搬運封箱，但談到最近的失蹤與怪夢時，手上的動作都會慢半拍。"},
				{"text":"[b]暗巷卸貨場[/b]\n有人說夜裡看到不明貨車靠站，有人說巷子深處傳來不像人的低語。這些話聽起來像醉話，卻和蒼白之露的流向對得上。"},
				{"text":"[b]暗巷卸貨場[/b]\n你可以從工人口中問出時間、車牌或貨箱去向。別小看暗巷閒聊——在夜梟鎮，謠言常常比官方紀錄更接近真相。"}
			]
		},
		"shipyard_fp": {
			"lines": [
				{"text":"[b]廢棄鐵工廠[/b]\n廢棄鐵工廠裡金屬敲擊聲斷斷續續，鐵鏈摩擦的聲音在黑暗中顯得刺耳。工人們對陌生人不太友善，但更不友善的是沉默。"},
				{"text":"[b]廢棄鐵工廠[/b]\n這裡能改裝機械，也能藏東西。若教團需要運送原料或轉移人員，廢棄鐵工廠的夜班時段會是完美掩護。"},
				{"text":"[b]廢棄鐵工廠[/b]\n觀察哪些機械最近被頻繁改裝、哪些區域不讓靠近。你要找的是不合理的忙碌，而不是表面的秩序。"}
			]
		},
		"customs_warehouse": {
			"lines": [
				{"text":"[b]封條倉庫[/b]\n倉庫內堆滿封條箱與查扣文件，空氣乾燥得讓人喉嚨發緊。每個箱子都像有合法理由存在，也因此更適合藏非法的東西。"},
				{"text":"[b]封條倉庫[/b]\n蒼白之露的化學原料若來自外地，可能會偽裝成普通貨物被查扣後又悄悄流出。你需要找的是不合理的申報、被塗改的封條或消失的紀錄。"},
				{"text":"[b]封條倉庫[/b]\n這裡的線索可能不刺激，但還是值得碰碰運氣。"}
			]
		},
		"harbor_office": {
			"lines": [
				{"text":"[b]鎮務辦事處[/b]\n辦公室牆上貼著公告與安全規章，檯面卻堆著來不及處理的文件。公務人員看起來疲憊，對你的問題有些防備。"},
				{"text":"[b]鎮務辦事處[/b]\n若你想追查夜間貨運、廢棄倉庫的使用紀錄或異常人員通行，這裡是最直接的入口。當然，前提是有人願意讓你看。"},
				{"text":"[b]鎮務辦事處[/b]\n用話術、用證件、或用耐心都行。你要的不是爭吵，而是能把蒼白之露運輸鏈串起來的那一頁紀錄。"}
			]
		},
		"quiet_house_center": {
			"lines": [
				{"text":"[b]靜謐之家社區中心[/b]\n社區中心的門口擺著拖鞋與熱茶，牆上貼著「放下痛苦、擁抱清醒」的標語。每個人都微笑得很溫柔，溫柔得有些一致。"},
				{"text":"[b]靜謐之家社區中心[/b]\n你感覺到這裡不是普通互助會。那些幾何圖形裝飾、整齊的呼吸節奏、反覆提到的「先知」，都像在替某種東西鋪路。"},
				{"text":"[b]靜謐之家社區中心[/b]\n若要靜謐之家的線索，這裡是核心據點之一。你可以潛入、打聽或假裝有興趣，但別真的喝下他們遞來的任何東西。"}
			]
		},
		"community_college": {
			"lines": [
				{"text":"[b]夜梟社區大學[/b]\n校園裡的燈光比鎮上大多數地方明亮，但學生們的臉色卻不輕鬆。失眠、焦慮、夢囈——這些詞在耳語中反覆出現。"},
				{"text":"[b]夜梟社區大學[/b]\n伊娜是這裡的藝術系學生。她的同學或朋友可能會有關於她失蹤的線索，也可能知道靜謐之家如何接觸學生。"},
				{"text":"[b]夜梟社區大學[/b]\n你要找的是伊娜的線索，還有教團吸收新人的方式。年輕人的痛苦很容易被包裝成「救贖」，這正是最危險的地方。"}
			]
		},
		"victim_family_home": {
			"lines": [
				{"text":"[b]受害者家屬住宅[/b]\n屋內開著小燈，茶几上擺著沒動過的茶杯。家屬的眼神疲憊而警惕，像是已經對陌生人的同情免疫。"},
				{"text":"[b]受害者家屬住宅[/b]\n他們描述親人醒來後的空洞眼神、夢囈中的海聲、以及對滿月的莫名恐懼。那些細節比任何檔案都更真實，也更沉重。"},
				{"text":"[b]受害者家屬住宅[/b]\n你來這裡不是為了挖傷口，而是為了阻止更多家庭變成這樣。說話時小心一點——他們需要的是答案，不是另一個把悲劇當線索的人。"}
			]
		},
		"community_library": {
			"lines": [
				{"text":"[b]社區圖書館[/b]\n圖書館比檔案館更溫暖，卻同樣安靜。幾個讀者低頭看書，但你注意到有人反覆翻著同一頁，眼神卻沒有焦點。"},
				{"text":"[b]社區圖書館[/b]\n這裡的地方報紙剪貼、社團傳單與借閱紀錄，能補足官方檔案缺的日常細節。靜謐之家可能就是從這種公共空間開始接觸受害者。"},
				{"text":"[b]社區圖書館[/b]\n找找看最近被頻繁借閱的心理自助、神祕學或夢境相關書籍。知識的流向，有時就是獵人的足跡。"}
			]
		},
		"student_dorm": {
			"lines": [
				{"text":"[b]學生宿舍[/b]\n宿舍走廊有泡麵、洗衣精與潮濕木頭的味道。門後傳來低聲交談，卻在你靠近時迅速安靜下來。"},
				{"text":"[b]學生宿舍[/b]\n你聽說有人失眠後去參加「靜謐之家」的冥想會，也有人半夜夢遊到走廊盡頭。這些症狀與蒼白之露太像了。"},
				{"text":"[b]學生宿舍[/b]\n學生們害怕被當成瘋子，所以更不敢說實話。若你想得到線索，得先讓他們相信你不是來嘲笑他們的人。"}
			]
		},
				"weather_observatory": {
			"lines": [
				{"text":"[b]廢棄氣象觀測站[/b]\n觀測站的圓頂在夜色中像一顆破裂的眼睛。鐵門外有新鮮的腳印，空氣中殘留甜膩氣味，像有人剛在這裡進行某種儀式準備。"},
				{"text":"[b]廢棄氣象觀測站[/b]\n伊娜夢中的地點、鎮誌中的異常星象、教團傳單上的滿月符號——所有線索都指向這裡。你能感覺到，現實的縫隙在這裡特別薄。"},
				{"text":"[b]廢棄氣象觀測站[/b]\n在滿月之前，你需要盡可能準備：樣本、線索、盟友與清醒的判斷。踏進去之後，每一步都可能決定夜梟鎮的結局。"}
			]
		},
				"abandoned_mine_fp": {
			"lines": [
				{"text":"[b]廢棄礦道[/b]\n礦道口吹出的冷風帶著潮濕泥土味，木製支架發出細微的嘎吱聲。黑暗深處彷彿沒有盡頭，只剩回聲。"},
				{"text":"[b]廢棄礦道[/b]\n廢棄礦道很適合藏匿人或東西。若靜謐之家需要避開鎮民視線運送原料、藏匿樣本或進行小型聚會，這裡是理想場所。"},
				{"text":"[b]廢棄礦道[/b]\n沒有足夠準備別贸然深入。你需要的是線索，不是被埋在地底的另一個失蹤案例。"}
			]
		},
		"sea_cliff_path": {
			"name":"廢棄礦道", "floor":"夜梟鎮",
			"desc":"廢棄礦道入口被木板與鐵鍊半封，潮濕冷風從坑口往外吐。坑壁上有新近摩擦的痕跡，像有人頻繁進出。",
			"neighbors":["town_archive", "health_annex", "fogport_bookstore"],
			"events":[
				{"id":"wf_g19","title":"礦道窄道","text":"廢棄礦道內部狹窄塌陷，支撐木架吱嘎作響，碎石與泥水讓落腳處極不穩。","options":[{"text":"小心前進（DEX）","check":"DEX","result_text":"你試著穿過塌陷窄道。","effect":func():
					var r = _check_with_companion("DEX")
					if r.success: _log("你在搖晃的木架與碎石間找到落腳點，安全穿過礦道窄道。")
					else: _log("你踩到鬆動碎石滑了一跤。"); _lose_hp(rng.randi_range(1,4), "跌傷")}, {"text":"返回","result_text":"你退回坑口。","effect":func(): pass}]}
			]
		},
	}

func _wf_intel_count() -> int:
	var keys := [
		"wf_rumor", "wf_cult_clue", "wf_cannery_clue", "wf_observatory_known",
		"wf_dream_clue_observatory", "wf_victim_clue", "wf_swamp_clue",
		"wf_med_clue", "wf_evelyn_clue", "wf_quiet_house_infiltrated", "wf_cannery_infiltrated"
	]
	var n := 0
	for k in keys:
		if bool(investigator.get(k, false)) or bool(house_map_state.get(k, false)):
			n += 1
	return n

func _wf_try_random_move_encounter(lm_id: String) -> bool:
	if house_map_state.is_empty() or selected_scenario_id != "whispers_fogport_drug":
		return false
	if bool(house_map_state.get("wf_ritual_stopped", false)):
		return false
	# 救出伊娜事件結束後（無論成功/失敗/忽略），移動時 1/10 遭遇追捕者，直到劇本完成
	if bool(house_map_state.get("wf_ina_rescue_event_done", false)):
		if rng.randf() < 0.1:
			_wf_trigger_cultist_ambush(lm_id)
			return true
	return false

func _wf_trigger_ina_rescue_encounter(lm_id: String) -> void:
	house_map_state["wf_ina_rescue_event_done"] = true
	_show_house_map(true)
	var loc_name := str(house_map_state.get("landmarks", {}).get(lm_id, {}).get("name", "這裡"))
	_log("[b]%s - 突發事件：暗巷追逐[/b]\n你在%s整理線索時，聽到一旁巷口傳來急促的腳步聲與壓抑的喘息。一名臉色蒼白的年輕女子從暗巷裡跌撞衝出，一名穿風衣的人緊追在她身後，手裡似乎拽著武器。" % [loc_name, loc_name])
	_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n「求你……別讓他們把我帶回去！」")
	_clear_choices()
	_add_choice("帶伊娜逃走（DEX檢定）", func():
		var r := _check_with_companion("DEX")
		if r.success:
			_wf_complete_ina_rescue("你拉著年輕女子穿過暗巷與雜物堆，甩開了追捕者。")
		else:
			_lose_hp(1, "逃跑時受傷")
			if _check_end(): return
			_wf_complete_ina_rescue("你在逃跑中受了傷，但仍勉強把年輕女子拉進安全死角。她驚魂未定地喘著氣，低聲說出教團仍在追她的事。")
	, false, -1, "DEX")
	_add_choice("直接進入戰鬥（對抗教團追捕者）", func():
		_start_combat("cultist_zealot", "靜謐之家追捕者擋住去路，低聲唸著教團的禱詞！", true, false)
		combat_state["on_win"] = func():
			if not bool(house_map_state.get("wf_ina_rescued", false)):
				_wf_complete_ina_rescue("你擊退了教團追捕者。伊娜從陰影裡走出，緊抓著背包：「謝謝你……我知道他們在哪裡活動，但我不敢一個人回去。」")
			else:
				_show_house_map()
	, false, -1, "", [], Color("#8a4a4a"))
	_add_choice("置之不理", func():
		house_map_state["wf_ina_ignored"] = true
		_log("[color=#adb5bd]你選擇不介入。女子的身影消失在暗巷深處，追捕者的腳步聲也漸漸遠去。[/color]")
		_log("[color=#f4a261]你放過了救援伊娜的機會。此後在夜梟鎮移動時，教團追捕者可能盯上你。[/color]")
		_show_house_map()
	, false, -1, "", [], Color("#6c757d"))

func _wf_complete_ina_rescue(msg: String) -> void:
	if bool(house_map_state.get("wf_ina_rescued", false)):
		_show_house_map()
		return
	house_map_state["wf_ina_rescue_event_done"] = true
	house_map_state["wf_ina_rescued"] = true
	investigator["wf_ina_met"] = true
	investigator["wf_ina_rumor"] = true
	house_map_state["wf_ina_care_deadline"] = game_minutes + 48 * 60
	_log("[color=#90be6d]%s[/color]" % msg)
	var steps: Array[String] = [
		"[b]伊娜·萊恩[/b]\n『你是誰……。求你，不要再給我藥了。』\n[color=#f4a261]伊娜看起來精神不太穩定，你必須在 48 小時內讓艾琳為她注射中和劑或妥善安置。[/color]"
	]
	_wf_ina_rescue_aftermath_step(steps, 0)

func _wf_ina_rescue_aftermath_step(steps: Array[String], idx: int, sub_idx: int = 0) -> void:
	if _check_end():
		return
	if idx >= steps.size():
		_show_house_map()
		return
	var pieces: Array[String] = _split_text_on_closing_quotes(str(steps[idx]))
	if sub_idx >= pieces.size():
		_wf_ina_rescue_aftermath_step(steps, idx + 1, 0)
		return
	_log_with_portrait("res://assets/portraits/ina_lane.jpg", pieces[sub_idx])
	_clear_choices()
	var has_more_piece := sub_idx < pieces.size() - 1
	var next_label := "繼續" if (has_more_piece or idx < steps.size() - 1) else "結束"
	_add_choice(next_label, func(_more=has_more_piece, _si=sub_idx):
		if _more:
			_wf_ina_rescue_aftermath_step(steps, idx, _si + 1)
		else:
			_advance_game_time(1, "與隊友交談")
			_wf_ina_rescue_aftermath_step(steps, idx + 1, 0)
	, false, -1, "", [], Color("#4f7899"))

func _play_dialogue_steps(steps: Array[Dictionary], idx: int, on_done: Callable, advance_minutes: int = 0, advance_reason: String = "", sub_idx: int = 0) -> void:
	if _check_end():
		return
	if idx >= steps.size():
		if on_done != null and on_done.is_valid():
			on_done.call()
		else:
			_show_house_map()
		return
	var step: Dictionary = steps[idx]
	var pieces: Array[String] = _split_text_on_closing_quotes(str(step.get("text", "")))
	if sub_idx >= pieces.size():
		_play_dialogue_steps(steps, idx + 1, on_done, advance_minutes, advance_reason, 0)
		return
	_log_with_portrait(str(step.get("portrait", "")), pieces[sub_idx])
	_clear_choices()
	var has_more_piece := sub_idx < pieces.size() - 1
	var next_label := "繼續" if (has_more_piece or idx < steps.size() - 1) else "結束"
	_add_choice(next_label, func(_more=has_more_piece, _si=sub_idx):
		if _more:
			_play_dialogue_steps(steps, idx, on_done, advance_minutes, advance_reason, _si + 1)
		else:
			if advance_minutes > 0:
				_advance_game_time(advance_minutes, advance_reason)
			_play_dialogue_steps(steps, idx + 1, on_done, advance_minutes, advance_reason, 0)
	, false, -1, "", [], Color("#4f7899"))

func _wf_ina_post_antidote_dialogue() -> void:
	house_map_state["suppress_house_map_once"] = true
	var steps: Array[String] = [
		"[b]伊娜·萊恩[/b]\n伊娜恢復了意識，她低聲說道：『謝謝你們……我本以為再也見不到外頭的太陽了。』",
		"[b]伊娜·萊恩[/b]\n『……你們在追查靜謐之家的事嗎，我聽說領導者最近在準備一場儀式。靜謐之家裡的人都說，滿月前會有『真正的清醒』降臨。』",
		"[b]伊娜·萊恩[/b]\n『但靜謐之家的領導階層不會把地點傳達給每一個信眾——他們只會允許受到信賴的信眾服下蒼白之露，在幻覺裡『聆聽』領導者的諭示。誰被選中、要去哪裡、什麼時候動身，都是在夢裡被告知的。』",
		"[b]伊娜·萊恩[/b]\n『我也不知道儀式地點，不過我知道高等級的信眾會在另一個更隱密的會所進行秘密會議，那裏也許可以找到線索。』",
		"[b]伊娜·萊恩[/b]\n『但是在這之前，我想先去見一個人，她肯定能幫得上忙，到城中區的黑市應該就能找到她。』"
	]
	_wf_ina_post_antidote_step(steps, 0)

func _wf_ina_post_antidote_step(steps: Array[String], idx: int, sub_idx: int = 0) -> void:
	if _check_end():
		return
	if idx >= steps.size():
		house_map_state["wf_ina_ritual_hint"] = true
		_show_house_map()
		return
	var pieces: Array[String] = _split_text_on_closing_quotes(str(steps[idx]))
	if sub_idx >= pieces.size():
		_wf_ina_post_antidote_step(steps, idx + 1, 0)
		return
	_log_with_portrait("res://assets/portraits/ina_lane.jpg", pieces[sub_idx])
	_clear_choices()
	var has_more_piece := sub_idx < pieces.size() - 1
	var next_label := "繼續" if (has_more_piece or idx < steps.size() - 1) else "結束"
	_add_choice(next_label, func(_more=has_more_piece, _si=sub_idx):
		if _more:
			_wf_ina_post_antidote_step(steps, idx, _si + 1)
		else:
			_advance_game_time(1, "與隊友交談")
			_wf_ina_post_antidote_step(steps, idx + 1, 0)
	, false, -1, "", [], Color("#4f7899"))

func _wf_police_learn_ina_detained(msg: String) -> void:
	if bool(house_map_state.get("wf_ina_rescued", false)) or bool(house_map_state.get("wf_ina_lead_fish_dock", false)):
		_show_house_map()
		return
	house_map_state["wf_ina_lead_police"] = true
	if bool(house_map_state.get("wf_ina_car_seen", false)):
		_log("[color=#cdb4db]你再次確認：伊娜已被車輛帶離警局。你得追查車輛去向。[/color]")
	else:
		house_map_state["wf_ina_car_seen"] = true
		_log("[color=#90be6d]%s[/color]" % msg)
		_log("[b]警局後門外[/b]\n你正準備進一步行動時，一輛警車從後門駛出。你隔著夜色看到後座裡有個熟悉的身影——是伊娜。她被押上車，車子很快開走。")
	house_map_state["suppress_house_map_once"] = true
	_clear_choices()
	_add_choice("立刻追蹤車輛（追蹤檢定）", func():
		var r = _check_with_companion("追蹤")
		if r.success:
			house_map_state["wf_ina_lead_fish_dock"] = true
			_log("[color=#90be6d]你一路尾隨到工業區邊緣，確認車輛駛往【暗巷卸貨場】方向。[/color]")
		else:
			# allow retry later at police station? keep lead_police true but not fish_dock; give another chance via a follow-up event not needed
			# simpler: still reveal with a cost
			house_map_state["wf_ina_lead_fish_dock"] = true
			_lose_hp(1, "追蹤時跌撞")
			_log("[color=#f4a261]你在混亂中追丟又跌了一跤，但仍勉強看到車輛最後轉向【暗巷卸貨場】。[/color]")
		_show_house_map()
	, false, -1, "追蹤")
	_add_choice("觀察路線追蹤（消耗 1D2 小時，偵查檢定）", func():
		_advance_game_time(rng.randi_range(1, 2) * 60, "追蹤警車")
		var r = _check_with_companion("偵查")
		if r.success:
			house_map_state["wf_ina_lead_fish_dock"] = true
			_log("[color=#90be6d]你靠路口痕跡與目擊者反應判斷出車輛駛往【暗巷卸貨場】。[/color]")
		else:
			house_map_state["wf_ina_lead_fish_dock"] = true
			_log("[color=#f4a261]你沒能完全掌握路線，但從工人那聽到警車往【暗巷卸貨場】去了。[/color]")
		_show_house_map()
	, false, -1, "偵查")
	_add_choice("暫時放棄追蹤", func():
		house_map_state["wf_ina_car_seen"] = true
		_log("[color=#adb5bd]你沒有立刻追上去，但至少知道伊娜曾被關在警局，且剛被車輛帶走。你可以稍後再回警局追查去向。[/color]")
		_show_house_map()
	)

func _wf_fish_dock_track_vehicle() -> void:
	if not bool(house_map_state.get("wf_ina_lead_fish_dock", false)) or bool(house_map_state.get("wf_ina_lead_shipyard", false)) or bool(house_map_state.get("wf_ina_rescued", false)):
		_log("這裡目前沒有可追蹤的車輛線索。")
		_show_house_map()
		return
	house_map_state["suppress_house_map_once"] = true
	_clear_choices()
	_log("[b]暗巷卸貨場 - 車輛線索[/b]\n卸貨場泥地上有新鮮輪胎痕與匆忙拖行的腳印。有人剛在這裡轉移過伊娜。")
	_add_choice("追蹤輪胎痕與腳印（追蹤）", func():
		var r = _check_with_companion("追蹤")
		if r.success:
			house_map_state["wf_ina_lead_shipyard"] = true
			_log("[color=#90be6d]你沿著輪胎痕追到廢棄鐵工廠方向，確認車輛最終駛往【廢棄鐵工廠】。[/color]")
		else:
			_log("[color=#f4a261]痕跡在泥水裡斷掉了。你需要再試一次。[/color]")
		_show_house_map()
	, false, -1, "追蹤")
	_add_choice("詢問工人並觀察路線（偵查）", func():
		var r = _check_with_companion("偵查")
		if r.success:
			house_map_state["wf_ina_lead_shipyard"] = true
			_log("[color=#90be6d]工人回想起一輛車往【廢棄鐵工廠】開去，還聽到後座傳來撞擊聲。[/color]")
		else:
			_log("[color=#f4a261]沒人願意多說，你暫時失去線索。[/color]")
		_show_house_map()
	, false, -1, "偵查")
	_add_choice("先離開", _show_house_map)

func _wf_shipyard_rescue_ina() -> void:
	if not bool(house_map_state.get("wf_ina_lead_shipyard", false)) or bool(house_map_state.get("wf_ina_rescued", false)) or bool(house_map_state.get("wf_ina_dead", false)):
		_log("這裡沒有你能立即救援的目標。")
		_show_house_map()
		return
	house_map_state["wf_ina_rescue_event_done"] = true
	_show_house_map(true)
	_log("[b]廢棄鐵工廠 - 綑綁的伊娜[/b]\n你在堆疊的鐵板後找到被繩索綑綁、嘴上貼著膠帶的伊娜。她看見你時瞳孔猛地一縮，拼命扭動身體。附近腳步聲逼近——靜謐之家的追蹤者顯然還沒走遠。")
	_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n（她發出悶聲，眼神急切地示意你快點動手。）")
	house_map_state["suppress_house_map_once"] = true
	_clear_choices()
	_add_choice("解開繩索帶她逃走（DEX檢定）", func():
		var r := _check_with_companion("DEX")
		if r.success:
			_wf_complete_ina_rescue("你迅速解開繩索，拉著伊娜穿過鐵工廠後門的暗巷，甩開追蹤者。")
		else:
			_lose_hp(1, "逃離時受傷")
			if _check_end(): return
			_wf_complete_ina_rescue("你在慌亂中割開繩索，帶著伊娜硬闖出去。你受了傷，但總算逃離了鐵工廠。")
	, false, -1, "DEX")
	_add_choice("正面迎擊追蹤者（戰鬥）", func():
		_start_combat("cultist_zealot", "靜謐之家追蹤者擋住去路，低聲念著禱詞。", true, false)
		combat_state["on_win"] = func():
			if not bool(house_map_state.get("wf_ina_rescued", false)):
				_wf_complete_ina_rescue("你擊退了追蹤者，回頭割開伊娜的繩索。她顫抖著抓住你的手臂，終於能呼吸。")
			else:
				_show_house_map()
	, false, -1, "", [], Color("#8a4a4a"))
	_add_choice("置之不理", func():
		house_map_state["wf_ina_ignored"] = true
		_log("[color=#adb5bd]你選擇不介入。伊娜被拖進暗處，鐵門在身後關上。[/color]")
		_log("[color=#f4a261]你放棄了救援伊娜。此後在夜梟鎮移動時，追蹤者可能盯上你。[/color]")
		_show_house_map()
	, false, -1, "", [], Color("#6c757d"))
func _wf_trigger_cultist_ambush(lm_id: String) -> void:
	_show_house_map(true)
	var loc_name := str(house_map_state.get("landmarks", {}).get(lm_id, {}).get("name", "這裡"))
	_log("[b]%s - 教團遭遇[/b]\n你在%s移動時，察覺附近有不自然的腳步聲。一名靜謐之家追捕者從陰影中現身——他似乎一直在找你。" % [loc_name, loc_name])
	_clear_choices()
	_add_choice("躲避追蹤（潛行檢定）", func():
		var r := _check_with_companion("潛行")
		if r.success:
			_log("[color=#90be6d]你屏住呼吸，藉著陰影與地形避開了那名教團追捕者。[/color]")
			_show_house_map()
		else:
			_log("[color=#f4a261]你沒能甩開追蹤，那名追捕者纏了上來！[/color]")
			_start_combat("cultist_pursuer", "一名靜謐之家追捕者發現你並發動攻擊。", true, false)
			combat_state["on_win"] = func(): _show_house_map()
	, false, -1, "潛行")
	_add_choice("先發制人偷襲（DEX檢定）", func():
		var r := _check_with_companion("DEX")
		if r.success:
			_log("[color=#90be6d]你搶先出手，在敵人反應前取得先機！[/color]")
			_start_combat("cultist_pursuer", "你先發制人突襲教團追捕者！", true, false)
			combat_state["on_win"] = func(): _show_house_map()
		else:
			_log("[color=#f4a261]你試圖偷襲，但被對方察覺，陷入正面衝突。[/color]")
			_start_combat("cultist_pursuer", "偷襲失敗，教團追捕者反應過來並迎戰！", true, false)
			combat_state["on_win"] = func(): _show_house_map()
	, false, -1, "DEX")
	_add_choice("正面迎戰", func():
		_start_combat("cultist_pursuer", "你拔出武器，正面迎向教團追捕者！", true, false)
		combat_state["on_win"] = func(): _show_house_map()
	, false, -1, "", [], Color("#8a4a4a"))

func _wf_ina_maybe_chatter(landmark_id: String) -> void:
	if selected_scenario_id != "whispers_fogport_drug" or not _wf_ina_is_companion():
		return
	if rng.randf() > 0.45:
		return
	var seen: Array = house_map_state.get("wf_ina_chatter_seen_list", [])
	var lines: Array[String] = [
		"『每次走在夜路裡，我都會怕那個聲音又從腦子裡冒出來……但有你在，至少我還分得清哪邊是現實。』",
		"『靜謐之家的人說『清醒』的時候，表情都很平靜。那種平靜比尖叫還可怕。』",
		"『如果我們真的能阻止儀式，也許不只我，還有很多人能從那場夢裡醒過來。』",
		"『我以前常走這些路去打工、去學校……現在每個轉角都像在看著我。』",
		"『你聽到的話，別全部往心裡去。蒼白之露最擅長的，就是把恐懼偽裝成真相。』"
	]
	var available: Array[int] = []
	for i in range(lines.size()):
		if not seen.has(i):
			available.append(i)
	if available.is_empty():
		return
	var pick: int = available[rng.randi_range(0, available.size() - 1)]
	seen.append(pick)
	house_map_state["wf_ina_chatter_seen_list"] = seen
	_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n%s" % lines[pick])

func _wf_evelyn_maybe_chatter(landmark_id: String) -> void:
	if selected_scenario_id != "whispers_fogport_drug" or not _wf_evelyn_is_companion():
		return
	if rng.randf() > 0.45:
		return
	var seen: Array = house_map_state.get("wf_evelyn_chatter_seen_list", [])
	var lines: Array[String] = [
		"『把呼吸放慢。恐懼會讓人做出錯誤判斷，我們需要清醒。』",
		"『我在醫院看過太多被藥物掏空的人……所以這次我不想只站在診療室裡。』",
		"『如果你受傷了，立刻告訴我。逞強在這種地方沒有任何意義。』",
		"『夜梟鎮的人習慣把怪事當成謠言，但謠言會害死人。』",
		"『等這件事結束後，我得把所有病例整理成紀錄。有人得記住這裡發生過什麼。』"
	]
	var available: Array[int] = []
	for i in range(lines.size()):
		if not seen.has(i):
			available.append(i)
	if available.is_empty():
		return
	var pick: int = available[rng.randi_range(0, available.size() - 1)]
	seen.append(pick)
	house_map_state["wf_evelyn_chatter_seen_list"] = seen
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n%s" % lines[pick])

func _wf_ina_talk() -> void:
	if not _wf_ina_is_companion():
		_log("伊娜目前不在你身邊。")
		_show_house_map()
		return
	_clear_choices()
	_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n她抬頭看向你，指尖還不自覺地摩挲著手腕上的舊傷痕。『你想知道什麼？』")
	_add_choice("問她關於靜謐之家教團", func():
		_advance_game_time(1, "與隊友交談")
		_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n『他們一開始不會逼你。先是聽你說話、陪你冥想、讓你覺得自己終於被理解。等你把『白淚』喝下去，夢裡的聲音就會開始告訴你：痛苦是牢籠，清醒才是罪。』")
		_wf_ina_talk_back()
	)
	_add_choice("問她關於蒼白之露與夢境", func():
		_advance_game_time(1, "與隊友交談")
		if bool(house_map_state.get("wf_antidote_ready", false)):
			_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n『有了中和劑，我終於敢相信那些夢不會永遠纏著我。但我還記得那片紫色的海……還有海底看著我的眼睛。』")
		else:
			_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n『第一次喝下去時，我以為自己真的變得『清醒』了。第二次……我在夢裡看見同組的人被陰影吞掉。隔天他就再也沒醒來。那不是真理，是獻祭。』")
		_wf_ina_talk_back()
	)
	_add_choice("問她現在的狀態", func():
		_advance_game_time(1, "與隊友交談")
		if int(companion.get("hp", 0)) < int(companion.get("max_hp", 0)):
			_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n『我還撐得住……只是有時候心跳會突然快起來，像夢還沒完全放開我。』")
		else:
			_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n『比逃出來那晚好多了。只要不閉上眼太久，我就能分清現在是現實。』")
		_wf_ina_talk_back()
	)
	_add_choice("聽聽她的看法", func():
		_advance_game_time(1, "與隊友交談")
		var lm_id := str(house_map_state.get("current", ""))
		var lines: Array[String] = []
		if lm_id == "abandoned_cannery":
			lines.append("『如果你要進去，別相信任何看起來『平靜』的人。他們越平靜，越可能已經把自己交出去了。』")
		elif lm_id == "weather_observatory":
			lines.append("『馬庫斯會讓儀式看起來像救贖。別聽他的聲音太久。』")
		elif lm_id == "quiet_house_center":
			lines.append("『我能帶你認出他們的暗號，但別讓他們發現我還活著。』")
		if bool(house_map_state.get("wf_ritual_stopped", false)):
			lines.append("『結束了嗎……夜梟鎮的人，真的能醒過來吧？』")
		elif bool(house_map_state.get("wf_antidote_ready", false)):
			lines.append("『有中和劑、有樣本，我們真的有機會。只差把儀式停下來。』")
		elif _wf_has_sample():
			lines.append("『快把樣本交給艾琳醫生。她是唯一可能把這東西逆轉的人。』")
		else:
			lines.append("『不管用什麼方法，先拿到蒼白之露的原液。沒有它，艾琳醫生什麼都做不了。』")
		var pick := lines[rng.randi_range(0, lines.size()-1)] if not lines.is_empty() else "『我們繼續走吧。』"
		_log_with_portrait("res://assets/portraits/ina_lane.jpg", "[b]伊娜·萊恩[/b]\n%s" % pick)
		_wf_ina_talk_back()
	)
	_add_choice("結束交談", _show_house_map)

func _wf_ina_talk_back() -> void:
	_clear_choices()
	if _wf_ina_is_companion():
		_add_choice("繼續和伊娜交談", _wf_ina_talk)
	_add_choice("返回地圖", _show_house_map)

func _wf_evelyn_talk() -> void:
	if not _wf_evelyn_is_companion():
		_log("艾琳目前不在你身邊。")
		_show_house_map()
		return
	_clear_choices()
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n她把醫藥包扣好，抬眼看你。『有什麼想確認的？趁現在還能好好說話。』")
	_add_choice("問她對蒼白之露的看法", func():
		_advance_game_time(1, "與隊友交談")
		if bool(house_map_state.get("wf_antidote_ready", false)):
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『中和劑能壓住症狀，但不代表事情結束。真正可怕的是有人把這種藥當成『救贖』在散布。』")
		else:
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『蒼白之露不是普通毒品。它會先給人一種被理解、被擁抱的幻覺，然後把人掏空。』")
		_wf_evelyn_talk_back()
	)
	_add_choice("問她伊娜的狀況", func():
		_advance_game_time(1, "與隊友交談")
		if bool(house_map_state.get("wf_ina_dead", false)) and not bool(house_map_state.get("wf_ina_rescued", false)):
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『……我很遺憾。我們還是沒能把伊娜救下來。』")
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『但正因為這樣，才更不能讓她白白死去。至少要把中和劑做出來，把靜謐之家和這場儀式徹底解決——這是我們現在還能替她做的事。』")
		elif bool(house_map_state.get("wf_ina_dead", false)):
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『……伊娜沒能撐過來。我很遺憾。』")
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『但我們不能停在這裡。為了讓她安息，也為了不再有人變成下一個伊娜，我們得把事情查到底。』")
		elif bool(house_map_state.get("wf_ina_antidote_injected", false)):
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『她醒過來了，但身體和精神都還很虛弱。別讓她硬撐，先穩住她。』")
		elif bool(house_map_state.get("wf_ina_rescued", false)):
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『伊娜還沒真正脫離危險。若有中和劑，我們應該盡快給她。』")
		else:
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『現在最怕的就是太晚找到她。只要有線索，我們就不能停。』")
		_wf_evelyn_talk_back()
	)
	_add_choice("問她接下來怎麼做", func():
		_advance_game_time(1, "與隊友交談")
		if bool(house_map_state.get("wf_ritual_stopped", false)):
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『儀式停下來了，但善後才剛開始。受害者還需要治療，證據也得留住。』")
		elif bool(investigator.get("wf_ritual_location_known", false)):
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『既然知道地點是廢棄氣象觀測站，就別拖。滿月一到，傷害只會更大。』")
		elif _wf_has_sample():
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『有樣本就有機會。先把能救的人救下來，再一路追到源頭。』")
		else:
			_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n『先拿到蒼白之露的證據或樣本。沒有這個，我們很難阻止更多人受害。』")
		_wf_evelyn_talk_back()
	)
	_add_choice("聽聽她的想法", func():
		_advance_game_time(1, "與隊友交談")
		var lm_id := str(house_map_state.get("current", ""))
		var lines: Array[String] = []
		if lm_id == "fogport_hospital":
			lines.append("『醫院裡每個人都在撐著。可我知道，有些傷不是繃帶能包好的。』")
		elif lm_id == "abandoned_cannery":
			lines.append("『這裡的化學味很重。別亂碰不明液體，吸入太多也不好。』")
		elif lm_id == "quiet_house_center":
			lines.append("『他們說得越溫柔，我越不放心。真正的幫助不需要把人掏空。』")
		elif lm_id == "shipyard_fp":
			lines.append("『如果有人受傷，先把人帶到安全處。我能處理，但別在槍口下逞強。』")
		if bool(house_map_state.get("wf_evelyn_as_companion", false)):
			lines.append("『我不是只想救眼前的人。我要把這件事查到能真正阻止它為止。』")
		if bool(house_map_state.get("wf_ina_antidote_injected", false)):
			lines.append("『伊娜醒來後說的那些話，你都記好了吧？那不是幻覺，是線索。』")
		else:
			lines.append("『保持清醒，保持呼吸。我們一步一步來。』")
		var pick := lines[rng.randi_range(0, lines.size()-1)] if not lines.is_empty() else "『我們繼續走吧。』"
		_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n%s" % pick)
		_wf_evelyn_talk_back()
	)
	_add_choice("先結束交談", _show_house_map)

func _wf_evelyn_talk_back() -> void:
	_clear_choices()
	if _wf_evelyn_is_companion():
		_add_choice("繼續與艾琳交談", _wf_evelyn_talk)
	_add_choice("返回地圖", _show_house_map)

func _wf_advance_day(reason: String = "時間流逝") -> void:
	_advance_game_time(720, reason)
	house_map_state["wf_full_moon_days_left"] = maxi(0, int(house_map_state.get("wf_full_moon_days_left", 5)) - 1)
	if int(house_map_state.get("wf_full_moon_days_left", 0)) <= 0 and not bool(house_map_state.get("wf_ritual_stopped", false)):
		_wf_trigger_bad_ending()

func _wf_trigger_bad_ending() -> void:
	_log("[b][color=#ff6b6b]滿月升起，廢棄氣象觀測站射出慘白光柱。[/color][/b] 你來得太晚了，蒼白之露與滿月共鳴，夜梟鎮的服藥者同時失去了自我。")
	_end_game(false, "滿月之夜，靜謐之家的儀式完成。夜梟鎮成為無名外神的活體傀儡劇場。[b]結局：永無止境的集體幻夢[/b]")

func _wf_trigger_hidden_bad_ending() -> void:
	_log("[b][color=#ff6b6b]你再也分不清夢境與現實。[/color][/b] 蒼白之露的低語吞沒了你的最後一絲清醒。")
	_end_game(false, "你在白淚的幻夢中沉沒，成為下一位眼球震顫、持續囈語的病患。[b]結局：迷失於白淚之中[/b]", "insane")

func _wf_drug_dream_check() -> void:
	house_map_state["wf_drug_use_count"] = int(house_map_state.get("wf_drug_use_count", 0)) + 1
	var uses := int(house_map_state.get("wf_drug_use_count", 0))
	var pow_val := int(investigator.get("attrs", {}).get("POW", 50))
	var bonus := 0
	if _wf_ina_available() and bool(house_map_state.get("wf_ina_trust", false)):
		bonus = 20
		_log("[color=#cdb4db]伊娜作為你的精神錨點，你在夢境邊緣感到一絲熟悉的牽引（POW 檢定獎勵）。[/color]")
	var roll := _roll_d100()
	var target := clampi(pow_val + bonus, 1, 99)
	var success := roll <= target
	if success:
		house_map_state["wf_dream_clue_observatory"] = true
		var san_loss := rng.randi_range(1, 4)
		if bonus > 0:
			san_loss = maxi(1, int(ceil(float(san_loss) / 2.0)))
		_lose_san(san_loss, "蒼白之露清醒夢")
		_log("[b]POW 檢定[/b]：擲出 %d / 目標 %d → [b]成功[/b]。你在清醒夢中看見廢棄氣象觀測站頂端的星象儀與靜謐之家儀式。" % [roll, target])
		investigator["wf_observatory_known"] = true
	else:
		var san_loss := rng.randi_range(1, 3) + rng.randi_range(1, 8)
		_lose_san(san_loss, "蒼白之露深層噩夢")
		_log("[b]POW 檢定[/b]：擲出 %d / 目標 %d → [b]失敗[/b]。你被無形存在標記，夢境低語纏上你，每次入睡都可能聽見馬庫斯的呼喚。" % [roll, target])
		investigator["wf_dream_marked"] = true
	if _check_end():
		return
	if uses >= 3 and not success and int(investigator.get("san", 0)) <= 0:
		_wf_trigger_hidden_bad_ending()

func _wf_try_make_antidote() -> void:
	if not _wf_has_sample():
		_log("[color=#f4a261]艾琳需要未經稀釋的「蒼白之露」原液樣本。[/color]")
		return
	if bool(house_map_state.get("wf_evelyn_dead", false)):
		_log("[color=#f4a261]艾琳已無法完成解毒劑。[/color]")
		return
	house_map_state["wf_antidote_ready"] = true
	investigator["wf_antidote_ready"] = true
	if _wf_ina_available():
		house_map_state["wf_ina_care_deadline"] = -1
		house_map_state["wf_ina_mind_tracked"] = false
		house_map_state["wf_ina_trust"] = true
		investigator["wf_ina_protected"] = true
	_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳·卡特[/b]\n「中和劑完成了。這不是能治癒一切的奇蹟，但至少能把他們從夢境邊緣拉回來。」")
	_log("[color=#90be6d]艾琳研製出蒼白之露中和劑，可以治療藥物中毒患者了。[/color]")

func _wf_final_ritual() -> void:
	if not bool(investigator.get("wf_observatory_known", false)) and not bool(house_map_state.get("wf_dream_clue_observatory", false)):
		_log("[color=#f4a261]你還不確定最終儀式的位置。線索指向郊區廢棄氣象觀測站，但你需要更明確的情報。[/color]")
		return
	if bool(house_map_state.get("wf_ritual_stopped", false)):
		_log("儀式已被阻止。")
		return
	_clear_choices()
	_log("[b]廢棄氣象觀測站 - 滿月儀式[/b]\n觀測站頂端的星象儀被塗滿非人幾何符號，靜謐之家信徒圍繞著馬庫斯·維爾。蒼白之露的甜膩藥氣在月光下飄散。")
	_add_choice("正面衝入儀式，對抗馬庫斯（STR/戰鬥）", func():
		var r := _check_with_companion("STR")
		if r.success:
			_start_combat("prophet_marcus", "你突破信徒包圍，直面先知馬庫斯·維爾！", true, false)
			combat_state["on_win"] = func():
				house_map_state["wf_marcus_defeated"] = true
				_wf_resolve_ending_after_ritual()
		else:
			_start_combat("cultist_zealot", "你衝入儀式，但被狂熱信徒攔下！", true, false)
			combat_state["on_win"] = func():
				_start_combat("prophet_marcus", "你擊退信徒後，馬庫斯·維爾親自從星象儀前走下，冷冷地看著你。", true, false)
				combat_state["on_win"] = func():
					house_map_state["wf_marcus_defeated"] = true
					_wf_resolve_ending_after_ritual()
	)
	_add_choice("用神祕學見聞破壞星象儀符文（神祕學見聞）", func():
		var r := _check_with_companion("神祕學見聞")
		if r.success:
			house_map_state["wf_ritual_stopped"] = true
			house_map_state["wf_marcus_defeated"] = true
			_log("[color=#90be6d]你辨認出符文的反向結構，星象儀崩裂，儀式失敗。[/color]")
			_wf_resolve_ending_after_ritual()
		else:
			_lose_san(1, "儀式反噬")
			if _check_end(): return
			_log("符文反噬，但你仍有機會。")
			_wf_final_ritual()
	)
	_add_choice("服用蒼白之露與夢境存在交易（POW/妥協）", func():
		_wf_drug_dream_check()
		if _check_end(): return
		house_map_state["wf_ritual_stopped"] = true
		investigator["wf_ambiguous_ending"] = true
		_change_skill_value("神祕學見聞", 5)
		_change_max_san(-rng.randi_range(1, 6))
		_end_game(true, "你在夢境邊緣與無名存在達成交易。靜謐之家消失，蒼白之露的秘密卻留在你手中。[b]結局：深淵的交易[/b]")
	)
	_add_choice("暫時撤退", _show_house_map)

func _wf_resolve_ending_after_ritual() -> void:
	house_map_state["wf_ritual_stopped"] = true
	investigator["whispers_fogport_drug_ritual_stopped_unlocked"] = true
	investigator["pow_growth_eligible"] = true
	_unlock_achievement("whispers_fogport_drug_ritual_stopped", "暗巷低語：阻止滿月儀式")
	var antidote := bool(house_map_state.get("wf_antidote_ready", false)) or bool(investigator.get("wf_antidote_ready", false))
	var ina_ok := _wf_ina_available() and not bool(house_map_state.get("wf_ina_dead", false))
	var evelyn_ok := not bool(house_map_state.get("wf_evelyn_dead", false))
	if antidote and ina_ok and evelyn_ok:
		_heal_san(rng.randi_range(1, 10), "黎明前的清醒劑")
		_end_game(true, "星象儀崩塌，刺鼻的藥氣散去。艾琳的中和劑救回服藥者，伊娜也在黎明前離開夜梟鎮。[b]結局：黎明前的清醒劑[/b]")
	else:
		_heal_san(rng.randi_range(1, 6), "殘缺的救贖")
		_end_game(true, "儀式被阻止，但代價沉重。沒有足夠的中和劑或關鍵之人已逝去，夜梟鎮只換來殘缺的救贖。[b]結局：殘缺的救贖[/b]")

func _change_skill_value(skill: String, delta: int) -> void:
	var _skills: Dictionary = investigator.get("skills", {})
	var oldv := int(_skills.get(skill, _skill_value(skill)))
	var newv := clampi(oldv + delta, 0, 99)
	_skills[skill] = newv
	investigator["skills"] = _skills
	_log("[color=#90be6d]%s %+d（%d -> %d）[/color]" % [skill, delta, oldv, newv])

func _change_max_san(delta: int) -> void:
	var oldm := int(investigator.get("max_san", 0))
	var newm := maxi(0, oldm + delta)
	investigator["max_san"] = newm
	investigator["san"] = mini(int(investigator.get("san", 0)), newm)
	_log("[color=#f4a261]SAN 上限 %+d（%d -> %d）[/color]" % [delta, oldm, newm])
func _whispers_fogport_drug_landmarks() -> Dictionary:
	return {
		"hospital_entrance": {
			"name":"醫院入口大廳", "floor":"夜梟鎮",
			"desc":"夜梟鎮立綜合醫院的入口大廳燈光冷白，掛號櫃檯、候診椅與公告欄構成疲憊而秩序井然的日常。消毒水味掩不住深夜帶來的寒意。",
			"lines": [{"text": "[b]醫院入口大廳[/b]\n冷白燈光照著掛號櫃檯與候診椅，消毒水味混著深夜的倦意。每個匆忙走過的人都像在躲避什麼問題。"}, {"text": "[b]醫院入口大廳[/b]\n公告欄貼滿過期通知與求助傳單。想找人打聽消息，這裡是最容易開口的地方。"}],
			"neighbors":["fogport_hospital"],
			"events":[
				{"id":"wf_he1","title":"櫃檯問訊","text":"掛號櫃檯後的護理師一邊整理病歷，一邊警惕地打量你。候診區的病患低聲咳嗽，氣氛壓抑。","options":[{"text":"詢問最近異常病患（話術）","check":"話術","result_text":"你試著打聽。","effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; _log("護理師壓低聲音：『最近半夜急診的病人都在說夢話，有人一直重複『滿月』和『白淚』。』")
										else: _log("護理師客氣地表示病患資料不能外洩。")}, {"text":"觀察候診區的病患（偵查）","check":"偵查","result_text":"你觀察候診區。","effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_med_clue"]=true; _log("你注意到其中一名病患眼神空洞、手指微顫，症狀與艾琳所提到的藥物中毒跡象相符。")
										else: _log("你沒有觀察到明確異常，只感到大廳的空氣異常沉重。")}, {"text":"離開櫃檯","result_text":"你離開櫃檯。","effect":func(): pass}]},
				{"id":"wf_he2","title":"公告欄與失物架","text":"入口大廳的公告欄貼著心理衛生講座、夜間巡邏通知與失物招領。角落一張被撕去一半的傳單露出奇怪的符號。","options":[{"text":"檢查被撕破的傳單（偵查）","check":"偵查","result_text":"你檢查傳單。","effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_cult_clue"]=true; _log("你拼出傳單殘頁上的字句：『靜謐之家——放下痛苦，擁抱清醒』。旁邊還有一個眼狀符號。")
										else: _log("傳單殘頁太破碎，你只看出像是某種集會廣告。")}, {"text":"翻看失物架與留言（幸運）","check":"幸運","result_text":"你翻看失物架。","effect":func():
										var r=_check_with_companion("幸運")
										if r.success:
											_heal_hp(1, "失物架繃帶")
											_log("[color=#90be6d]你在失物架後找到一包未開封的繃帶，順手整理傷口。[/color]（恢復 1 HP）")
										else: _log("失物架裡只有舊雨傘和空藥袋，沒有有用的東西。")}, {"text":"離開","result_text":"你離開公告欄。","effect":func(): pass}]}
			]
		},
		"combat_test_arena": {
			"name":"戰鬥測試場", "floor":"夜梟鎮",
			"desc":"一處臨時搭起的戰鬥測試場，地上畫著簡陋的標線，方便測試遭遇與戰鬥流程。",
			"lines": [{"text": "[b]戰鬥測試場[/b]\n臨時搭起的測試場安靜得不自然，地上畫著簡單標線。這裡適合反覆測試戰鬥流程與指令。"}],
			"needs_light": false,
			"neighbors":["fogport_hospital"],
			"events":[
				{"id":"cta_1","title":"戰鬥測試：狂熱信徒","text":"測試用假想敵從場邊衝出。","repeat_until":func(): return false,"options":[{"text":"遭遇測試（可嘗試突襲）","result_text":"你觀察場上的目標。","effect":func():
					_start_combat_encounter("cultist_zealot", "測試目標出現：狂熱信徒。", true, false, true, "")}, {"text":"正面開戰（已暴露/不可突襲）","result_text":"你直接衝上前。","effect":func():
					_start_combat_encounter("cultist_zealot", "你已暴露行蹤。", true, false, false, "你已經被目標看見")}, {"text":"離開","result_text":"你先離開測試場。","effect":func(): pass}]},
				{"id":"cta_2","title":"戰鬥測試：追蹤者","text":"另一個測試目標已就位。","repeat_until":func(): return false,"options":[{"text":"遭遇測試（可嘗試突襲）","result_text":"你觀察場上的目標。","effect":func():
					_start_combat_encounter("cultist_pursuer", "測試目標出現：追蹤者。", true, false, true, "")}, {"text":"離開","result_text":"你先離開測試場。","effect":func(): pass}]},
				{"id":"cta_3","title":"戰鬥測試：墓地食屍鬼","text":"測試場角落傳出低吼。","repeat_until":func(): return false,"options":[{"text":"遭遇測試（可嘗試突襲）","result_text":"你觀察場上的目標。","effect":func():
					_start_combat_encounter(["grave_ghoul", "grave_ghoul"], "測試場目標出現：墓地食屍鬼 x2。", true, false, true, "")}, {"text":"離開","result_text":"你先離開測試場。","effect":func(): pass}]},
				{"id":"cta_heal","title":"測試場補給：回復狀態","text":"你可以在這裡快速整理狀態，準備下一場測試。","repeat_until":func(): return false,"options":[{"text":"補滿 HP","result_text":"你整理呼吸並處理傷勢。","effect":func():
					var max_hp := int(investigator.get("max_hp", 1))
					investigator["hp"] = max_hp
					investigator["dying"] = false
					investigator["temp_hp_stabilized"] = false
					investigator["temp_hp"] = 0
					investigator["unconscious"] = false
					investigator["shock_unconscious"] = false
					investigator["major_wound"] = false
					_log("[color=#90be6d]測試場補給：HP 已補滿（%d/%d）。[/color]" % [int(investigator.get("hp",0)), max_hp])
					_update_status()}, {"text":"離開","result_text":"你先不補給。","effect":func(): pass}]}
			]
		},
		"fogport_hospital": {
			"name":"夜梟鎮立綜合醫院", "floor":"夜梟鎮",
			"desc":"診療室燈光昏黃，福馬林氣味濃重。艾琳·卡特醫師在這裡整理患者的檢驗資料。",
			"lines": [{"text": "[b]夜梟鎮立綜合醫院[/b]\n走廊安靜而緊繃，推車輪聲偶爾劃過地面。病房裡的異常病例與藥物傳聞，都讓這間醫院不像表面那麼平常。"}, {"text": "[b]夜梟鎮立綜合醫院[/b]\n消毒水味掩不住壓抑氣氛，值班人員說話都壓低聲音。想追查「蒼白之露」與伊娜的線索，這裡不能錯過。"}],
			"stairs_to":"city_morgue",
			"neighbors":["hospital_entrance", "silver_moon_bar", "evelyn_apartment", "combat_test_arena"],
			"events":[
				{"id":"wf_h2_make_antidote","category":"quest","title":"請艾琳製作中和劑","text":"艾琳檢視你帶回來的蒼白之露樣本，神情凝重。『如果成分沒錯，我可以調配中和劑。但這得現在就做。』","visible_if":func(): return _wf_has_sample() and not bool(house_map_state.get("wf_antidote_ready", false)) and not bool(house_map_state.get("wf_evelyn_dead", false)),"repeat_until":func(): return bool(house_map_state.get("wf_antidote_ready", false)) or bool(house_map_state.get("wf_evelyn_dead", false)),"options":[{"text":"把蒼白之露交給艾琳，請她製作中和劑","result_text":"你把樣本交給艾琳。","effect":func():
										if not _wf_has_sample():
											_log("[color=#f4a261]你還沒有蒼白之露樣本。[/color]")
										elif bool(house_map_state.get("wf_evelyn_dead", false)):
											_log("[color=#f4a261]艾琳已無法製作中和劑。[/color]")
										else:
											_wf_try_make_antidote()}, {"text":"詢問剩餘時間","result_text":"你詢問倒數。","effect":func(): _log("艾琳說：『滿月之前一定要完成，否則所有人藥者都會愈加瘋狂。』剩餘天數：%d" % int(house_map_state.get("wf_full_moon_days_left",5)))}, {"text":"先離開","result_text":"你先離開辦公室。","effect":func(): pass}]},
				{"id":"wf_h2_treat_ina","category":"quest","title":"為伊娜注射中和劑","text":"中和劑已經準備好。伊娜躺在病床上，呼吸急促。艾琳示意你現在就能進行注射。","visible_if":func(): return bool(house_map_state.get("wf_antidote_ready", false)) and bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false)) and not bool(house_map_state.get("wf_ina_antidote_injected", false)),"repeat_until":func(): return bool(house_map_state.get("wf_ina_antidote_injected", false)) or bool(house_map_state.get("wf_ina_dead", false)) or not bool(house_map_state.get("wf_ina_rescued", false)),"options":[{"text":"請艾琳為伊娜注射中和劑","result_text":"你請艾琳為伊娜注射中和劑。","effect":func():
										if not bool(house_map_state.get("wf_ina_rescued", false)) or bool(house_map_state.get("wf_ina_dead", false)):
											_log("伊娜不在這裡，或已無法接受治療。")
										elif not bool(house_map_state.get("wf_antidote_ready", false)):
											_log("[color=#f4a261]中和劑尚未準備好。[/color]")
										elif bool(house_map_state.get("wf_ina_antidote_injected", false)):
											_log("伊娜已經注射過中和劑。")
										else:
											house_map_state["wf_ina_safehouse"] = "evelyn" if str(house_map_state.get("wf_ina_safehouse","")) != "with_player" else "with_player"
											house_map_state["wf_ina_trust"] = true
											house_map_state["wf_ina_care_deadline"] = -1
											house_map_state["wf_ina_mind_tracked"] = false
											house_map_state["wf_ina_antidote_injected"] = true
											investigator["wf_ina_protected"] = true
											var steps: Array[Dictionary] = [
												{"portrait":"res://assets/portraits/ina_lane.jpg", "text":"[b]伊娜·萊恩[/b]\n中和劑注射後，她緊繃的呼吸終於放緩一點。"},
												{"portrait":"res://assets/portraits/evelyn_carter.jpg", "text":"[b]艾琳·卡特[/b]\n『好……症狀穩定了。』她收起針筒，抬眼看向你。"},
												{"portrait":"res://assets/portraits/evelyn_carter.jpg", "text":"[b]艾琳·卡特[/b]\n『這下子我在醫院的工作可以告一段落了。如果你打算繼續追查事件，我可以跟醫院請個假同你一起去。』"},
												{"portrait":"res://assets/portraits/evelyn_carter.jpg", "text":"[b]艾琳·卡特[/b]\n『這樣我就能直接到現場治療病患了，有什麼萬一的狀況時，或許也能救命。』"}
											]
											house_map_state["suppress_house_map_once"] = true
											_play_dialogue_steps(steps, 0, Callable(self, "_wf_ina_post_antidote_dialogue"))}, {"text":"先離開","result_text":"你先離開診療區。","effect":func(): pass}]},
				{"id":"wf_evelyn_talk","category":"chat","title":"與艾琳交談","text":"艾琳暫時放下手邊的病歷，抬頭看向你。診療室裡只有消毒水與紙張的氣味。","repeat_until":func(): return false,"visible_if":func(): return not bool(house_map_state.get("wf_evelyn_dead", false)) and str(companion.get("id", "")) != "evelyn_carter","options":[{"text":"詢問最近的異常病例","result_text":"你向艾琳詢問病例。","effect":func(): _wf_evelyn_hospital_chat("case")}, {"text":"聊聊伊娜的狀況","result_text":"你提起伊娜。","effect":func(): _wf_evelyn_hospital_chat("ina")}, {"text":"閒聊：夜梟鎮的近況","result_text":"你和艾琳閒聊。","effect":func(): _wf_evelyn_hospital_chat("town")}, {"text":"請艾琳協助治療（戰鬥受傷後限1次，90% / 1D3 HP）","result_text":"你請艾琳幫你處理傷勢。","effect":func(): _wf_evelyn_treat_player()}, {"text":"先離開","result_text":"你結束交談。","effect":func(): pass}]},
				{"id":"wf_h3","category":"quest","title":"伊娜的去向","text":"中和劑注射後，伊娜的呼吸總算平穩下來。她縮在病床邊，手指還在微微發抖，卻努力抬起頭看向你。\n\n「我記得……他們拖著我走的時候，一直說『滿月』、『觀測站』……還有我爸的名字。」她吞了口氣，聲音沙啞。「我不想再一個人等了。如果你要去追那些人，我可以帶路、也可以認出他們。」\n\n她看起來還很虛弱，但眼神裡已經有了想親自結束這場噩夢的決心。","visible_if":func(): return bool(house_map_state.get("wf_ina_antidote_injected", false)) and bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false)),"repeat_until":func(): return bool(house_map_state.get("wf_ina_dead", false)) or not bool(house_map_state.get("wf_ina_rescued", false)) or bool(house_map_state.get("wf_ina_as_companion", false)),"options":[{"text":"帶伊娜同行","result_text":"你點頭答應，讓伊娜跟在你身邊。","effect":func():
										if not _wf_ina_available():
											_log("[color=#f4a261]伊娜目前無法同行。[/color]")
										elif _has_companion_id("ina_lane"):
											_log("伊娜已經在隊伍中了。")
										elif not _has_companion_slot():
											_log("[color=#f4a261]隊伍已滿（最多 3 人）。可先到「隊伍編成」調整。[/color]")
										else:
											_wf_ina_join_companion()}, {"text":"先讓伊娜留在醫院休息","result_text":"你讓伊娜先留在醫院。","effect":func():
										if _has_companion_id("ina_lane"):
											_wf_ina_leave_companion("[color=#adb5bd]伊娜點頭：『好吧……我會在這裡休息。路上小心。』[/color]")
										else:
											_log("[color=#adb5bd]伊娜拉了拉毯子，低聲說：『那我先在這裡休息……你一定要回來。』[/color]")}, {"text":"先離開","result_text":"你先不更動安排。","effect":func(): pass}]},
				{"id":"wf_h4","category":"quest","title":"艾琳的提議","text":"中和劑完成後，艾琳摘下手套，疲憊卻堅定地看著你。\n\n「樣本已經證明了，蒼白之露不是普通藥物。」她把整理好的醫療包拉到身前，「我不能只待在診間等消息。伊娜的事、那些失蹤者、還有還在擴散的藥……我想親自跟你去，把源頭找出來。」\n\n她頓了頓，又補上一句：「我會處理傷口和中毒症狀。前面只會更危險，但我已經準備好了。」","visible_if":func(): return bool(house_map_state.get("wf_antidote_ready", false)) and not bool(house_map_state.get("wf_evelyn_dead", false)) and not _has_companion_id("evelyn_carter"),"repeat_until":func(): return bool(house_map_state.get("wf_evelyn_as_companion", false)) or bool(house_map_state.get("wf_evelyn_dead", false)),"options":[{"text":"邀請艾琳同行（醫師/支援）","result_text":"你邀請艾琳同行。","effect":func():
										if not _wf_evelyn_can_join():
											_log("[color=#f4a261]艾琳搖搖頭：『現在還不行，這裡還有一些病患需要處理，我暫時不能離開。』[/color]")
										elif _has_companion_id("evelyn_carter"):
											_log("艾琳已經在隊伍中了。")
										elif not _has_companion_slot():
											_log("[color=#f4a261]隊伍已滿（最多 3 人）。可先到「隊伍編成」調整。[/color]")
										else:
											_wf_evelyn_join_companion()}, {"text":"請艾琳先留在醫院","result_text":"你請艾琳先留在醫院。","effect":func():
										if _has_companion_id("evelyn_carter"):
											_wf_evelyn_leave_companion("[color=#adb5bd]艾琳點頭：『好，我先回醫院待命，有需要再來找我。』[/color]")
										else:
											_log("[color=#adb5bd]艾琳點頭：『好，我先在醫院待命。你有需要就回來找我。』[/color]")}, {"text":"先離開","result_text":"你先不更動安排。","effect":func(): pass}]},
			]
		},
		"city_morgue": {
			"name":"市立停屍間", "floor":"B1F",
			"desc":"冷藏櫃嗡嗡作響，死者檔案與屍檢報告可能藏著蒼白之露的痕跡。",
			"lines": [{"text": "[b]市立停屍間[/b]\n冷氣與福馬林味黏在牆上，金屬抽屜碰撞聲格外刺耳。能在這裡開口的人不多，但每句話都可能是關鍵。"}, {"text": "[b]市立停屍間[/b]\n白燈照得每道陰影都很硬。死亡紀錄與遺留物常比目擊者更誠實，前提是你敢仔細看。"}],
			"stairs_to":"fogport_hospital",
			"neighbors":[],
			"events":[
				{"id":"wf_m1","title":"屍檢紀錄","text":"停屍間紀錄寫著低體溫、眼球震顫與不明生物鹼。","options":[{"text":"查閱屍檢報告（醫學）", "check":"醫學", "result_text":"你查閱報告。", "effect":func():
										var r=_check_with_companion("醫學")
										if r.success: investigator["wf_med_clue"]=true; _log("屍檢顯示腦組織有異常液化跡象，與蒼白之露一致。")
										else: _log("你只確認症狀相似，缺乏明確結論。")}, {"text":"搜查置物櫃（偵查）", "check":"偵查", "result_text":"你搜查櫃子。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_rumor"]=true; _log("你在死者的遺物檔案裡找到一枚寫著『靜謐之友』的徽章。")
										else: _log("櫃子裡只有空白文件。")}, {"text":"離開", "result_text":"你離開停屍間。", "effect":func(): pass}]}
			]
		},
		"old_oak_pharmacy": {
			"name":"老橡樹藥局", "floor":"夜梟鎮",
			"desc":"這家藥局的玻璃櫃後有異常化學試劑採購單與桉樹油的刺鼻氣味。",
			"lines": [{"text": "[b]老橡樹藥局[/b]\n藥櫃與玻璃瓶整齊排列，空氣裡有草藥與酒精的味道。藥師的眼神很警覺，像早就習慣有人來打聽不該問的事。"}, {"text": "[b]老橡樹藥局[/b]\n收據本與藥品架後面藏著小鎮的日常，也藏著異常採購的痕跡。想找藥物線索，先從這裡試探。"}],
			"neighbors":["community_college", "convenience_store_24", "evelyn_apartment", "victim_family_home"],
			"events":[
				{"id":"wf_pharm1","title":"藥師的低聲提醒","text":"藥師一邊整理藥瓶，一邊用眼角觀察你。他似乎知道鎮上最近的異常，但不想公開多說。","options":[{"text":"低聲套話（話術）","check":"話術","result_text":"你試著從藥師口中套出消息。","effect":func():
					var r=_check_with_companion("話術")
					if r.success:
						investigator["wf_rumor"] = true
						_log("[color=#90be6d]藥師壓低聲音：『最近有人半夜來買大量消毒劑和繃帶，手上還帶著鐵鏽味……別在夜裡靠近暗巷卸貨場那一帶。』[/color]")
					else:
						_log("藥師只是推了推眼鏡，假裝沒聽懂你的意思。")}, {"text":"觀察他的反應（心理學）","check":"心理學","result_text":"你觀察藥師的神情。","effect":func():
					var r=_check_with_companion("心理學")
					if r.success:
						investigator["wf_rumor"] = true
						_log("[color=#90be6d]你察覺藥師在提到『診所』與『暗巷卸貨場』時明顯緊張。這條線索值得記住。[/color]")
					else:
						_log("藥師神情疲憊，你看不出更多破綻。")}, {"text":"看看貨架（交易）","result_text":"你轉向藥局貨架。","effect":func(): _show_shop("old_oak_pharmacy")}, {"text":"先離開","result_text":"你先離開櫃台。","effect":func(): pass}]},
				{"id":"wf_pharm2","title":"後架補貨聲","text":"藥局後架傳來玻璃碰撞聲。幾盒繃帶和消毒用品被匆忙塞在角落，像是有人急著補貨又急著離開。","options":[{"text":"幫忙整理並詢問（信用評級）","check":"信用評級","result_text":"你試著用體面的方式取得信任。","effect":func():
					var r=_check_with_companion("信用評級")
					if r.success and not bool(house_map_state.get("wf_pharm_bandage_taken", false)):
						if _add_inventory_item("bandage"):
							house_map_state["wf_pharm_bandage_taken"] = true
							_log("[color=#90be6d]藥師感謝你的幫忙，順手送你一捲繃帶。[/color]（獲得繃帶 x1）")
						else:
							_log("[color=#f4a261]藥師想送你一捲繃帶，但你的背包已滿。[/color]")
					elif r.success:
						_log("藥師點頭致謝，但後架已經沒有多餘的東西可送。")
					else:
						_log("藥師客氣地拒絕了你的幫忙。")}, {"text":"快速檢查藥品標籤（醫學）","check":"醫學","result_text":"你檢查藥品標籤。","effect":func():
					var r=_check_with_companion("醫學")
					if r.success:
						investigator["wf_pharmacy_clue"] = true
						_log("[color=#90be6d]你辨認出幾種外傷與鎮靜用途藥品的異常消耗，這與近期傷患突然增加的傳聞吻合。[/color]")
					else:
						_log("標籤太雜，你沒整理出有用的線索。")}, {"text":"購買藥品（交易）","result_text":"你準備購買藥品。","effect":func(): _show_shop("old_oak_pharmacy")}, {"text":"先離開","result_text":"你離開後架。","effect":func(): pass}]}
			]
		},
				"town_archive": {
			"name":"鎮立檔案館", "floor":"夜梟鎮",
			"desc":"鎮立檔案館堆滿舊鎮志、失蹤人口紀錄與泛黃報告。",
			"neighbors":["nightowl_herald", "community_library", "victim_family_home", "nightowl_black_market", "back_alley_clinic"],
			"events":[
				{"id":"wf_a1","title":"舊鎮志與失蹤紀錄","text":"檔案館裡有沼澤怪病、失蹤人口與舊觀測站的紀錄。","options":[{"text":"查閱舊鎮志（圖書館使用）", "check":"圖書館使用", "result_text":"你查閱鎮志。", "effect":func():
										var r=_check_with_companion("圖書館使用")
										if r.success: investigator["wf_observatory_known"]=true; house_map_state["wf_dream_clue_observatory"]=true; _log("你找到舊紀錄：滿月時觀測站會出現異常星象，曾有人在此集會。")
										else: _log("資料太多，你只找到零碎線索。")}, {"text":"找失蹤人口紀錄（偵查）", "check":"偵查", "result_text":"你翻找紀錄。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_victim_clue"]=true; _log("多名失蹤者曾參加靜謐之家的冥想講座。")
										else: _log("紀錄不完整。")}, {"text":"離開", "result_text":"你離開檔案館。", "effect":func(): pass}]}
			]
		},
				"health_annex": {
			"name":"衛生分署", "floor":"夜梟鎮",
			"desc":"衛生分署張貼著近期失蹤與精神異常通報。",
			"neighbors":["hospital_entrance", "fogport_hotel", "back_alley_clinic"],
			"events":[
				{"id":"wf_g6","title":"調查線索","text":"你搜尋此地的異常痕跡。","options":[{"text":"調查線索（偵查）", "check":"偵查", "result_text":"你進行調查線索。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_rumor"]=true; _log("你翻到幾份被亂塞的異常病例摘要，字跡匆忙，像是有人刻意把它們藏起來。")
										else: _log("線索有限。")}, {"text":"離開", "result_text":"你離開此地。", "effect":func(): pass}]}
			]
		},
		"back_alley_clinic": {
			"name":"後巷診所", "floor":"夜梟鎮",
			"desc":"無照診所藏在後巷，空氣中混著酒精與恐懼。有人私下提到「白淚」在這裡流通，若能說服診所裡的人，或許能取得蒼白之露樣本。",
			"lines": [{"text": "[b]後巷診所[/b]\n窄門後的診所燈光昏黃，藥味混著血腥與潮濕。這裡收治不想留紀錄的人，也更容易藏住秘密。"}, {"text": "[b]後巷診所[/b]\n候診椅上沒幾個人，卻有種隨時會有人衝進來的緊張感。問話要小心，這裡的人不喜歡被盯上。"}],
			"neighbors":["town_archive", "health_annex", "fogport_bookstore"],
			"events":[
				{"id":"wf_g7","title":"後巷黑市藥線","text":"診所候診的人神情閃爍，角落的藥櫃半掩著。你察覺這裡不只替人縫傷，也替某些人轉手來路不明的藥。","repeat_until":func(): return _wf_has_sample(),"options":[{"text":"用話術套出白淚來源並取得樣本（話術）", "check":"話術", "result_text":"你試著套話。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success:
											_wf_mark_sample()
											investigator["wf_rumor"]=true
											_log("[color=#90be6d]你成功說服診所中間人，取得一小瓶未稀釋的蒼白之露原液。[/color]")
										else:
											_log("對方警覺地閉嘴，只承認最近有人問過奇怪的藍色藥水。")}, {"text":"以心理學安撫並引導對方交出樣本（心理學）", "check":"心理學", "result_text":"你觀察對方情緒並引導對話。", "effect":func():
										var r=_check_with_companion("心理學")
										if r.success:
											_wf_mark_sample()
											investigator["wf_rumor"]=true
											_log("[color=#90be6d]你看出對方的恐懼與罪惡感，溫和地引導他交出一瓶蒼白之露原液，換取你的沉默。[/color]")
										else:
											_log("對方情緒崩得很緊，你沒能取得樣本，只聽到零碎的夢囈傳聞。")}, {"text":"離開", "result_text":"你離開此地。", "effect":func(): pass}]}
			]
		},
		"silver_moon_bar": {
			"name":"銀月爵士酒吧", "floor":"夜梟鎮",
			"desc":"爵士樂掩蓋低語交易，這裡是黑市藥物「白淚」的流言中心。",
			"lines": [{"text": "[b]銀月爵士酒吧[/b]\n爵士樂蓋住角落的低語，酒杯碰撞聲掩飾了緊張。這裡的人嘴鬆，但真假消息得自己分辨。"}, {"text": "[b]銀月爵士酒吧[/b]\n煙味、酒味與香水味混成一團。想打聽傳聞或找願意多說一句的人，吧台邊通常有機會。"}],
			"neighbors":["dock7_warehouse", "fogport_hospital", "bluecrow_pawnshop"],
			"events":[
				{"id":"wf_b1","title":"黑市流言","text":"爵士樂聲中，有人低聲提到「白淚」。","options":[{"text":"打聽白淚來源（話術）", "check":"話術", "result_text":"你打聽來源。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_cannery_clue"]=true; _log("酒客說貨從廢棄罐頭工廠流出。")
										else: _log("對方警覺地閉嘴。")}, {"text":"觀察藥癮者（偵查）", "check":"偵查", "result_text":"你觀察人群。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: _lose_san(1, "藥癮者囈語"); if _check_end(): return; _log("一名客人眼球震顫，低聲重複著觀測站與滿月。")
										else: _log("你沒有看到明顯異常。")}, {"text":"離開", "result_text":"你離開酒吧。", "effect":func(): pass}]}
			]
		},
		"bluecrow_pawnshop": {
			"name":"藍烏當鋪", "floor":"夜梟鎮",
			"desc":"當鋪老闆眼神閃爍，櫃檯下可能藏著來路不明的藥瓶與贓物。",
			"lines": [{"text": "[b]藍鴉當鋪[/b]\n當鋪裡堆滿來路不明的物件，鐵櫃與舊鐘發出細微聲響。老闆盯人的眼神像在估價，也像在估你的底。"}, {"text": "[b]藍鴉當鋪[/b]\n灰塵覆著的貨架之間，可能藏著急需用錢的人留下的東西。想換情報或撿便宜，這裡值得翻翻。"}],
			"neighbors":["convenience_store_24", "silver_moon_bar", "nightowl_police_station", "evelyn_apartment"],
			"events":[
				{"id":"wf_g9","title":"調查線索","text":"你搜尋此地的異常痕跡。","options":[{"text":"調查線索（偵查）", "check":"偵查", "result_text":"你進行調查線索。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_rumor"]=true; _log("你從當票盒底層摸到一張沾灰的收據，記著可疑的藥瓶與深夜交易時間。")
										else: _log("線索有限。")}, {"text":"離開", "result_text":"你離開此地。", "effect":func(): pass}]}
			]
		},
		"convenience_store_24": {
			"name":"24小時便利店", "floor":"夜梟鎮",
			"desc":"便利店日夜不休，凌晨的巷口常有可疑人影出沒。",
			"lines": [{"text": "[b]24h便利商店[/b]\n冷白日光燈嗡嗡作響，貨架整齊卻冷清。深夜來買東西的人不多，每個人都顯得心事重重。"}, {"text": "[b]24h便利商店[/b]\n收銀台後的店員對鎮上流言最敏感。買點東西順便閒聊，常能換到意外線索。"}],
			"neighbors":["old_oak_pharmacy", "bluecrow_pawnshop", "nightowl_black_market"],
			"events":[
				{"id":"wf_cs1","title":"便利店採買","text":"貨架與冰櫃前擺著日用品與簡單食品。店員抬眼看了你一下，又低頭繼續算帳。","options":[{"text":"買點東西（交易）","result_text":"你看看貨架。","effect":func(): _show_shop("convenience_store_24")}, {"text":"和店員閒聊（話術）","check":"話術","result_text":"你和店員閒聊。","effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; _log("店員隨口抱怨最近鎮上夜裡不太平，但也沒說出什麼關鍵線索。")
										else: _log("店員只敷衍地嗯了幾聲，沒多聊。")}, {"text":"離開","result_text":"你離開便利店。","effect":func(): pass}]}
			]
		},
		"nightowl_black_market": {
			"name":"黑市暗巷", "floor":"夜梟鎮",
			"desc":"便利商店後巷的鐵捲門半掩著，幾盞昏黃燈泡照著來路不明的貨箱與壓低聲音的交易者。",
			"lines": [
				{"text":"[b]黑市暗巷[/b]\n便利商店右側的窄巷堆滿貼著封條又被撕開的紙箱。空氣裡混著鐵鏽、煙味與潮濕霉味，路過的人都刻意不抬頭。"},
				{"text":"[b]黑市暗巷[/b]\n幾個戴帽子的掮客靠牆站著，眼神先掃過你的口袋才看你的臉。這裡能買到不好問來源的東西，也可能買到麻煩。"}
			],
			"neighbors":["convenience_store_24", "town_archive", "nightowl_herald", "lighthouse_watch"],
			"events":[
				{"id":"wf_bm1","title":"暗巷交易","text":"一名掮客把外套拉開一角，露出藏在內襯裡的工具與藥品。『別問哪來的，只問你缺不缺。』","options":[
					{"text":"看看貨（交易）","result_text":"你壓低聲音詢問價格。","effect":func(): _show_shop("nightowl_black_market")},
					{"text":"打聽最近的可疑買家（話術）","check":"話術","result_text":"你假裝熟門熟路地套話。","effect":func():
						var r=_check_with_companion("話術")
						if r.success:
							investigator["wf_rumor"] = true
							_log("[color=#90be6d]掮客瞥了你一眼：『最近有人用現金收化學品和繃帶，還要不留單據的貨。』[/color]")
						else:
							_log("掮客聳聳肩，把話題岔開。")},
					{"text":"離開","result_text":"你沒有久留。","effect":func(): pass}
				]},
				{"id":"wf_bm2","title":"角落的低語","text":"兩個交易者在巷尾爭執，提到『教團』、『貨』和『今晚別走大路』。","options":[
					{"text":"躲在陰影裡偷聽（潛行）","check":"潛行","result_text":"你靠近巷尾聽他們爭吵。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success:
							investigator["wf_rumor"] = true
							_log("[color=#90be6d]你聽到關鍵字：有人要在夜裡把『貨』送去安靜的地方，而且不准經過警局那條路。[/color]")
						else:
							_log("你踩到空罐子，兩人立刻警覺地散開。")},
					{"text":"直接逼問（威嚇）","check":"威嚇","result_text":"你上前逼問。","effect":func():
						var r=_check_with_companion("威嚇")
						if r.success:
							_log("[color=#90be6d]其中一人慌了神：『我只知道他們出手很闊，別再問了！』[/color]")
						else:
							_lose_hp(1, "黑市衝突", "physical", "body")
							_log("[color=#f4a261]對方反手推了你一把，你撞到牆角。[/color]")},
					{"text":"離開","result_text":"你決定不惹麻煩。","effect":func(): pass}
				]}
			]
		},

				"nightowl_herald": {
			"name":"夜梟先驅報", "floor":"夜梟鎮",
			"desc":"夜梟先驅報編輯室堆滿未刊稿與被警告撤下的調查。",
			"neighbors":["town_archive", "fogport_bookstore", "nightowl_black_market"],
			"events":[
				{"id":"wf_news","title":"被撤下的調查稿","text":"記者桌上有關於靜謐之家與白淚的未刊稿。","options":[{"text":"閱讀未刊稿（圖書館使用）", "check":"圖書館使用", "result_text":"你閱讀稿件。", "effect":func():
										var r=_check_with_companion("圖書館使用")
										if r.success: investigator["wf_cult_clue"]=true; investigator["wf_observatory_known"]=true; _log("稿件指出靜謐之家將在廢棄氣象觀測站舉行滿月儀式。")
										else: _log("稿件被撕掉關鍵段落。")}, {"text":"詢問記者（話術）", "check":"話術", "result_text":"你詢問記者。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; _log("記者警告你：『別碰白淚，那不是毒品，是門。』")
										else: _log("記者害怕地拒絕交談。")}, {"text":"離開", "result_text":"你離開報社。", "effect":func(): pass}]}
			]
		},
		"fogport_bookstore": {
			"name":"舊書店", "floor":"夜梟鎮",
			"desc":"舊書店藏有哲學、神祕學與馬庫斯·維爾的舊講義。",
			"lines": [{"text": "[b]夜梟舊書店[/b]\n舊紙與灰塵的味道充滿狹窄書架之間。冷門書籍、剪報與筆記，可能比街頭傳聞更接近真相。"}, {"text": "[b]夜梟舊書店[/b]\n店裡安靜得只剩翻頁聲。想查藥物、儀式或本地怪談，這裡適合慢慢挖。"}],
			"neighbors":["nightowl_herald", "back_alley_clinic", "fogport_hotel"],
			"events":[
				{"id":"wf_g13","title":"打聽傳聞","text":"你向附近的人打聽最近的怪事。","options":[{"text":"打聽傳聞（話術）", "check":"話術", "result_text":"你進行打聽傳聞。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; _log("有人提到白淚、夢囈與失蹤者。")
										else: _log("對方不願多說。")}, {"text":"離開", "result_text":"你離開此地。", "effect":func(): pass}]}
			]
		},
		"fogport_hotel": {
			"name":"夜梟旅館", "floor":"夜梟鎮",
			"desc":"旅館走廊安靜得不自然，住客名冊可能有教團活動線索。",
			"lines": [{"text": "[b]港霧旅館[/b]\n旅館大廳舊但還算乾淨，櫃檯後的鑰匙牆缺了幾格。來往旅客混雜，是藏身與交換消息的好地方。"}, {"text": "[b]港霧旅館[/b]\n走廊地毯吸走腳步聲，房門後卻不一定安靜。若要躲避追查或打聽住客，先觀察櫃檯動靜。"}],
			"neighbors":["fogport_bookstore", "health_annex"],
			"events":[
				{"id":"wf_g14","title":"安靜觀察","text":"你停下腳步觀察周遭。","options":[{"text":"安靜觀察（聆聽）", "check":"聆聽", "result_text":"你進行安靜觀察。", "effect":func():
										var r=_check_with_companion("聆聽")
										if r.success: investigator["wf_rumor"]=true; _log("你聽見旅店牆縫裡傳來壓低的呢喃與門把轉動聲，彷彿隔壁房客整夜未眠。")
										else: _log("只有風聲與遠處的車聲。")}, {"text":"離開", "result_text":"你離開此地。", "effect":func(): pass}]}
			]
		},
		"nightowl_police_station": {
			"name":"夜梟鎮警局", "floor":"夜梟鎮",
			"desc":"夜梟鎮警局的燈光在夜色裡顯得蒼白。前台值勤警員神色疲憊，牆上貼著過期通告與模糊的失蹤協尋。空氣裡有咖啡、紙張與潮濕制服的味道。",
			"lines": [{"text": "[b]夜梟鎮警局[/b]\n警局燈光蒼白，值勤人員神色疲憊。公告板上的失蹤與事故紀錄，暗示這座鎮最近並不平靜。"}, {"text": "[b]夜梟鎮警局[/b]\n咖啡味與紙張味混在一起，電話鈴偶爾突兀響起。想查拘留紀錄或打聽失蹤案，得看準時機開口。"}],
			"neighbors":["bluecrow_pawnshop", "fish_dock", "dock7_warehouse"],
			"events":[
				{"id":"wf_ps1","title":"拘留室的傳聞","text":"你來到夜梟鎮警局。若伊娜真的被警察帶走，這裡也許有紀錄或人知道她被關在哪裡。","visible_if":func(): return bool(house_map_state.get("wf_ina_lead_college", false)) and not bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false)),"repeat_until":func(): return bool(house_map_state.get("wf_ina_lead_fish_dock", false)) or bool(house_map_state.get("wf_ina_rescued", false)) or bool(house_map_state.get("wf_ina_dead", false)),"options":[{"text":"潛行到後方觀察拘留區（潛行）","check":"潛行","result_text":"你趁人不注意靠近後方走廊。","effect":func():
					if not bool(investigator.get("wf_quest_accepted", false)):
						_log("你目前沒有明確理由在警局裡冒險刺探。")
						return
					if not bool(house_map_state.get("wf_ina_lead_college", false)):
						_log("你還沒有伊娜可能被警察帶走的線索，貿然闖入只會打草驚蛇。先去社區大學打聽伊娜的下落。")
						return
					var r=_check_with_companion("潛行")
					if r.success:
						_wf_police_learn_ina_detained("你從拘留區值班表與低聲交談中確認：伊娜確實被關押在拘留室。")
					else:
						_log("[color=#f4a261]你被巡警喝止，只好裝作走錯路離開。[/color]")}, {"text":"向員警套話（話術）","check":"話術","result_text":"你試著套話。","effect":func():
					if not bool(investigator.get("wf_quest_accepted", false)):
						_log("你目前沒有明確理由向員警打聽這件事。")
						return
					if not bool(house_map_state.get("wf_ina_lead_college", false)):
						_log("你連伊娜被警察帶走的消息都還沒確認，話題很難切入。先去社區大學打聽。")
						return
					var r=_check_with_companion("話術")
					if r.success:
						_wf_police_learn_ina_detained("員警不耐煩地抱怨了幾句，你順勢套出伊娜昨晚確實被帶進拘留室。")
					else:
						_log("[color=#f4a261]員警盯著你看了幾秒，叫你別妨礙公務。[/color]")}, {"text":"先離開","result_text":"你先離開警局。","effect":func(): pass}]}
			]
		},
		"dock7_warehouse": {
			"name":"七號鐵門倉庫", "floor":"夜梟鎮",
			"desc":"七號鐵門倉庫堆滿封箱與生鏽鐵桶，潮濕空氣中混著化學刺鼻味。深夜常有不明貨車在後門進出。",
			"lines": [{"text": "[b]七號鐵門倉庫[/b]\n鐵門倉庫堆滿封箱與生鏽鐵桶，空氣裡有潮濕與化學刺鼻味。夜裡的貨物進出，顯然不是普通生意。"}, {"text": "[b]七號鐵門倉庫[/b]\n搬運痕跡與新鎖頭說明這裡還在使用。想找藥物來源或運輸線索，先查封箱與出入口。"}],
			"neighbors":["silver_moon_bar", "abandoned_cannery", "nightowl_police_station"],
			"events":[
				{"id":"wf_g16","title":"倉庫夜談","text":"倉庫外的搬運工聚在暗處抽菸，對最近的貨物與怪事似乎有所耳聞。","options":[{"text":"打聽可疑貨物（話術）","check":"話術","result_text":"你試著套話。","effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; investigator["wf_cannery_clue"]=true; _log("搬運工低聲說：『那些藍色小瓶都從廢棄罐頭工廠那邊送來，夜裡還有人聽到怪聲。』")
										else: _log("搬運工把菸掐熄，裝作沒聽見你的問題。")}, {"text":"搜查貨箱標記（偵查）","check":"偵查","result_text":"你檢查貨箱。","effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_cult_clue"]=true; _log("你在貨箱底部找到一個褪色的眼狀符號，與靜謐之家的標誌相似。")
										else: _log("貨箱上的標記大多被刮掉，看不出有用的資訊。")}, {"text":"離開","result_text":"你離開倉庫。","effect":func(): pass}]}
			]
		},
		"abandoned_cannery": {
			"name":"廢棄罐頭工廠", "floor":"夜梟鎮",
			"desc":"廢棄罐頭工廠鐵門緊閉，裡面可能是蒼白之露的秘密製藥廠。",
			"lines": [{"text": "[b]廢棄罐頭工廠[/b]\n廢棄廠房裡瀰漫鐵鏽與化學殘味，輸送帶與鍋爐像被改作他用。越往深處走，越不像普通廢墟。"}, {"text": "[b]廢棄罐頭工廠[/b]\n地面留有近期活動痕跡，不是無人空屋。若蒼白之露真在這裡流出，現場一定還有證據。"}],
			"neighbors":["dock7_warehouse", "swamp_fungi", "fish_dock"],
			"events":[
				{"id":"wf_c1","title":"秘密製藥廠","text":"罐頭工廠深處瀰漫化學藥味，工人進出時都刻意避開某條走道。守衛不多，但懂門道的人一眼就看得出——這裡很可能是蒼白之露的製造點。", "repeat_until":func(): return _wf_has_sample(),"options":[{"text":"潛入偷取原液（潛行）", "check":"潛行", "result_text":"你潛入工廠。", "effect":func():
										var r=_check_with_companion("潛行")
										if r.success: _wf_mark_sample(); house_map_state["wf_cannery_infiltrated"]=true; _log("[color=#90be6d]你在蒸餾台旁偷到一瓶尚未封裝的蒼白之露原液。[/color]")
										else: _lose_hp(1, "工廠守衛"); if _check_end(): return; _log("你驚動守衛，被迫撤退。")}, {"text":"偽裝成工作人員騙取原液（話術）", "check":"話術", "result_text":"你冒充工廠人員，試著騙取一份原液。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: _wf_mark_sample(); _log("[color=#90be6d]你裝作熟門熟路的工人，順勢向忙亂的作業員討要『補送樣品』，成功騙到一瓶蒼白之露原液。[/color]")
										else: _lose_san(1, "謊言被拆穿"); if _check_end(): return; _log("對方追問工號與交接流程，你的說法露出破綻，只能在被報警前匆忙離開。")}, {"text":"暫時離開", "result_text":"你暫時離開。", "effect":func(): _log("你記下工廠位置，準備再來。")}]}
			]
		},
		"lighthouse_watch": {
			"name":"廢棄鐘樓", "floor":"夜梟鎮",
			"desc":"廢棄鐘樓高聳在暗巷屋頂之上，破鐘繩在風中輕晃，塔內牆面寫滿褪色的塗鴉與警告。",
			"lines": [{"text": "[b]瞭望鐘樓[/b]\n鐘樓高處視野開闊，能俯瞰夜梟鎮街區與遠處動靜。風聲穿過破窗，讓每一次異常燈火都更顯眼。"}, {"text": "[b]瞭望鐘樓[/b]\n老舊樓梯吱嘎作響，塔頂空間狹窄。想觀察鎮上可疑動線，這裡比街道更清楚。"}],
			"neighbors":["customs_warehouse", "nightowl_black_market"],
			"events":[
				{"id":"wf_g19","title":"塔頂守望","text":"你爬上鐘樓，從破窗俯瞰夜梟鎮。夜色中有幾處燈火在不尋常的時間亮起。","options":[{"text":"觀察鎮區異常燈火（偵查）","check":"偵查","result_text":"你仔細觀察。","effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_rumor"]=true; investigator["wf_observatory_known"]=true; _log("你記下幾處深夜亮燈的地點，其中一處指向郊區觀測站方向。")
										else: _log("夜色太深，你只能看到模糊的燈影。")}, {"text":"聆聽風中的聲音（聆聽）","check":"聆聽","result_text":"你屏息聆聽。","effect":func():
										var r=_check_with_companion("聆聽")
										if r.success: investigator["wf_cult_clue"]=true; _log("風聲間夾著斷續的吟唱，像是從遠處巷道傳來的教團禱詞。")
										else: _log("只有風穿過鐘樓縫隙的嗚鳴。")}, {"text":"離開","result_text":"你離開鐘樓。","effect":func(): pass}]}
			]
		},
		"fish_dock": {
			"name":"暗巷卸貨場", "floor":"夜梟鎮",
			"desc":"暗巷卸貨場堆滿封箱與破舊棧板，潮濕霉味混著機油味。工人們低聲談論最近的怪貨與失蹤者。",
			"lines": [{"text": "[b]暗巷卸貨場[/b]\n卸貨場泥地混著積水與油污，封箱堆得凌亂。夜間搬運留下的痕跡，可能連到失蹤者的去向。"}, {"text": "[b]暗巷卸貨場[/b]\n這裡人來人往卻沒人多話，輪胎痕與拖行痕特別刺眼。想追車輛或貨物，只能從地面線索下手。"}],
			"neighbors":["suburb_forest", "abandoned_cannery", "shipyard_fp", "nightowl_police_station"],
			"events":[
				{"id":"wf_fd_ina1","title":"追蹤警車去向","text":"暗巷卸貨場的泥地與積水間殘留著輪胎痕。若伊娜被車帶到這裡，下一步去向可能還留有痕跡。","visible_if":func(): return bool(house_map_state.get("wf_ina_lead_fish_dock", false)) and not bool(house_map_state.get("wf_ina_lead_shipyard", false)) and not bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false)),"repeat_until":func(): return bool(house_map_state.get("wf_ina_lead_shipyard", false)) or bool(house_map_state.get("wf_ina_rescued", false)) or bool(house_map_state.get("wf_ina_dead", false)),"options":[{"text":"追蹤車輛痕跡（追蹤）","check":"追蹤","result_text":"你沿著輪胎痕追蹤。","effect":func():
					if not bool(house_map_state.get("wf_ina_lead_fish_dock", false)):
						_log("你沒有理由在這裡追蹤與伊娜有關的車輛。先確認她被帶離警局的去向。")
						return
					var r = _check_with_companion("追蹤")
					if r.success:
						house_map_state["wf_ina_lead_shipyard"] = true
						_log("[color=#90be6d]你順著泥地上的輪胎痕追到廢棄鐵工廠方向，確認警車最後停進了那裡。[/color]")
					else:
						_log("[color=#f4a261]痕跡在雨水與泥濘中斷了。你需要再試一次。[/color]")}, {"text":"詢問目擊者並觀察（偵查）","check":"偵查","result_text":"你四處打聽。","effect":func():
					if not bool(house_map_state.get("wf_ina_lead_fish_dock", false)):
						_log("你沒有理由在這裡追蹤與伊娜有關的車輛。先確認她被帶離警局的去向。")
						return
					var r = _check_with_companion("偵查")
					if r.success:
						house_map_state["wf_ina_lead_shipyard"] = true
						_log("[color=#90be6d]工人回想起一輛車開往廢棄鐵工廠，還聽見後面傳來撞擊聲。[/color]")
					else:
						_log("[color=#f4a261]沒人願意多說，你暫時沒拿到線索。[/color]")}, {"text":"先離開","result_text":"你先離開。","effect":func(): pass}]},
				{"id":"wf_g20","title":"暗巷貨運","text":"你在卸貨場邊觀察夜間搬運的工人，幾個封箱上有被塗掉的標記。","options":[{"text":"盤問工人（話術）","check":"話術","result_text":"你試著打聽。","effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; investigator["wf_cannery_clue"]=true; _log("工人壓低聲音：『那些藍色小瓶都是夜裡送來的，貨源跟廢棄罐頭工廠有關。』")
										else: _log("工人聳聳肩，說自己只管搬貨，不問內容。")}, {"text":"檢查封箱標記（偵查）","check":"偵查","result_text":"你檢查封箱。","effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_cult_clue"]=true; _log("你在封箱縫隙找到一張沾濕的紙條，上面畫著眼狀符號與「滿月」字樣。")
										else: _log("封箱標記被刮得很乾淨，你沒找到明確證據。")}, {"text":"離開","result_text":"你離開卸貨場。","effect":func(): pass}]}
			]
		},
		"shipyard_fp": {
			"name":"廢棄鐵工廠", "floor":"夜梟鎮",
			"desc":"廢棄鐵工廠迴盪著金屬敲擊聲，生鏽機械與焊接火花在暗處閃爍。這裡不只改裝機械，也可能藏著見不得光的貨。",
			"lines": [{"text": "[b]廢棄鐵工廠[/b]\n鐵工廠內堆著生鏽鋼材與報廢機械，金屬撞擊聲偶爾從深處傳來。陰影很多，適合藏人也適合埋伏。"}, {"text": "[b]廢棄鐵工廠[/b]\n地上有新鮮刮痕與油漬，表示最近有人進出。若要找被帶走的人，這裡的動靜得格外留意。"}],
			"neighbors":["abandoned_mine_fp", "customs_warehouse", "fish_dock"],
			"events":[
				{"id":"wf_sy_ina1","title":"鐵工廠內的呼救痕跡","text":"廢棄鐵工廠內機械的陰影層層疊疊，鐵鍊晃動的聲音掩過了微弱的呼吸。你看見伊娜被綁在堆高的鐵板後方，附近有教團看守者巡走的腳步聲。","visible_if":func(): return bool(house_map_state.get("wf_ina_lead_shipyard", false)) and not bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false)) and not bool(house_map_state.get("wf_ina_ignored", false)),"repeat_until":func(): return bool(house_map_state.get("wf_ina_rescued", false)) or bool(house_map_state.get("wf_ina_dead", false)) or bool(house_map_state.get("wf_ina_ignored", false)),"options":[{"text":"潛行進入（潛行）","check":"潛行","result_text":"你壓低身形，藉著鐵板陰影潛入。","effect":func():
					if not bool(house_map_state.get("wf_ina_lead_shipyard", false)):
						_log("你沒有證據顯示伊娜被帶到這裡。先追查車輛去向。")
						return
					var r = _check_with_companion("潛行")
					if r.success:
						_wf_complete_ina_rescue("你避開看守者的視線，解開繩索，扶著伊娜從鐵工廠側門脫身。")
					else:
						_log("[color=#f4a261]你踩到鬆動鐵片，驚動了看守者！[/color]")
						_start_combat("cultist_zealot", "靜謐之家追隨者從陰影中衝出，鐵鍊與低吼聲逼近。", true, false)
						combat_state["on_win"] = func():
							if not bool(house_map_state.get("wf_ina_rescued", false)):
								_wf_complete_ina_rescue("你擊退了追隨者，連忙解開伊娜的繩索。她看起來仍然是神智不清的狀態。")
							else:
								_show_house_map()}, {"text":"製造聲響引開敵人（DEX）","check":"DEX","result_text":"你撿起一塊廢鐵，準備把看守者引開。","effect":func():
					if not bool(house_map_state.get("wf_ina_lead_shipyard", false)):
						_log("你沒有證據顯示伊娜被帶到這裡。先追查車輛去向。")
						return
					var r = _check_with_companion("DEX")
					if r.success:
						_wf_complete_ina_rescue("你把廢鐵扔向遠處，趁看守者轉頭的空檔衝進去解開伊娜，帶她從另一側逃出鐵工廠。")
					else:
						_log("[color=#f4a261]你制造聲響時腳步一亂，反而被看守者堵住去路！[/color]")
						_start_combat("cultist_zealot", "靜謐之家追隨者被驚動後包抄過來，鐵鍊在暗處甩響。", true, false)
						combat_state["on_win"] = func():
							if not bool(house_map_state.get("wf_ina_rescued", false)):
								_wf_complete_ina_rescue("你擊退了追隨者，回頭解開伊娜的繩索。")
							else:
								_show_house_map()}, {"text":"破門而入（直接戰鬥）","result_text":"你不再掩飾，直接破門衝入鐵工廠。","effect":func():
					if not bool(house_map_state.get("wf_ina_lead_shipyard", false)):
						_log("你沒有線索證明伊娜被關在這裡。先蒐集更多線索。")
						return
					_log("[color=#f4a261]你踹開阻擋的門板，金屬撞擊聲驚動了整座鐵工廠！[/color]")
					_start_combat("cultist_zealot", "靜謐之家追隨者被巨響驚動，立刻從陰影中撲出攔截你。", true, false)
					combat_state["on_win"] = func():
						if not bool(house_map_state.get("wf_ina_rescued", false)):
							_wf_complete_ina_rescue("你擊退了追隨者，趁亂解開伊娜的束縛。她雖然虛弱，卻還能站起來。")
						else:
							_show_house_map()}, {"text":"先離開","result_text":"你先離開。","effect":func(): pass}]},
				{"id":"wf_g21","title":"工廠暗角","text":"你在鐵工廠深處發現一間被鐵鏈鎖住的儲藏間，門縫滲出化學氣味。","options":[{"text":"撬開觀察（力量）","check":"STR","result_text":"你試著撬開鐵鏈。","effect":func():
										var r=_check_with_companion("STR")
										if r.success: investigator["wf_cannery_clue"]=true; investigator["wf_rumor"]=true; _log("你撬開儲藏間，裡面有空的藍色玻璃瓶與化學原料桶，標籤指向廢棄罐頭工廠。")
										else: _lose_hp(1,"鐵鏈反彈"); if _check_end(): return; _log("鐵鏈反彈擦傷了你，但你仍記下儲藏間的位置。")}, {"text":"詢問工人（話術）","check":"話術","result_text":"你打聽消息。","effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; _log("工人說最近有人付高價要他們改裝密封容器，還叮囑別問裡面裝什麼。")
										else: _log("工人揮手叫你別妨礙工作。")}, {"text":"離開","result_text":"你離開鐵工廠。","effect":func(): pass}]}
			]
		},
		"customs_warehouse": {
			"name":"封條倉庫", "floor":"夜梟鎮",
			"desc":"封條倉庫堆滿查扣貨物與封存箱，鐵門上的封條層層疊疊。灰塵裡的腳印顯示最近有人在夜裡進出。",
			"lines": [{"text": "[b]海關倉庫[/b]\n海關倉庫外觀規整，門鎖與封條卻有被動過的痕跡。看似官方的地方，反而更適合藏見不得光的貨。"}, {"text": "[b]海關倉庫[/b]\n空氣中有紙箱灰塵與油墨味，堆疊貨物遮住視線。追查走私或藥物流向，這裡可能有帳目線索。"}],
			"neighbors":["sea_cliff_path", "lighthouse_watch", "harbor_office", "shipyard_fp"],
			"events":[
				{"id":"wf_g22","title":"封存貨箱","text":"倉庫深處的查扣貨箱被重新堆過，有些封條被撕開又貼回去。看守人員對你的出現明顯不自在。","options":[{"text":"盤問看守人員（話術）","check":"話術","result_text":"你試著套話。","effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; investigator["wf_cannery_clue"]=true; _log("看守人員吞吞吐吐地說：『最近有批『化學原料』的封條被人動過，夜裡還有人拿藍色小瓶當報酬。』")
										else: _log("看守人員板著臉說這裡是查扣區，無關人士不得逗留。")}, {"text":"檢查被動過的封條（偵查）","check":"偵查","result_text":"你檢查封條與貨箱。","effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_cult_clue"]=true; _log("你在撕開的封條背面發現淡淡的眼狀符號印記，像是有人用它當暗號。")
										else: _log("封條痕跡凌亂，你無法確認是誰動過貨箱。")}, {"text":"離開","result_text":"你離開封條倉庫。","effect":func(): pass}]}
			]
		},
		"harbor_office": {
			"name":"鎮務辦事處", "floor":"夜梟鎮",
			"desc":"鎮務辦事處堆著貨運登記簿、夜間通行許可與陳舊檔案。櫃檯後的職員神色疲憊，對外來者保持警惕。",
			"lines": [{"text": "[b]港務辦公室[/b]\n辦公室裡堆著舊檔案與排班表，牆角咖啡味久久不散。表面繁忙，實際上很多事都被草草帶過。"}, {"text": "[b]港務辦公室[/b]\n文件櫃與公佈欄看起來普通，卻可能藏著貨運與人員異動紀錄。想查線索，得耐心翻。"}],
			"neighbors":["quiet_house_center", "customs_warehouse"],
			"events":[
				{"id":"wf_g23","title":"夜間貨運紀錄","text":"你在櫃檯旁的公開欄位看到近期貨運與夜間通行紀錄，但關鍵頁面被墨水塗黑。","options":[{"text":"說服職員提供紀錄（話術）","check":"話術","result_text":"你試著說服職員。","effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; investigator["wf_cannery_clue"]=true; _log("職員小聲透露：『有幾批深夜貨運的目的地被塗掉了，但我記得都往廢棄罐頭工廠那邊去。』")
										else: _log("職員搖頭說紀錄屬於內部文件，不能隨便給外人看。")}, {"text":"偷聽職員間的對話（聆聽）","check":"聆聽","result_text":"你屏息聆聽。","effect":func():
										var r=_check_with_companion("聆聽")
										if r.success: investigator["wf_cult_clue"]=true; _log("你聽見兩名職員低聲抱怨：最近有人用教團名義施壓，要求刪改夜間通行紀錄。")
										else: _log("你只聽到紙張翻動與印章敲擊的聲音。")}, {"text":"離開","result_text":"你離開辦事處。","effect":func(): pass}]}
			]
		},
		"quiet_house_center": {
			"name":"靜謐之屋社區中心", "floor":"夜梟鎮",
			"desc":"「靜謐之家」社區中心掛著靜謐之家標誌，表面是冥想團體，內部氣氛異常平靜。空氣中瀰漫甜膩香氣，信徒手中常見藍色小瓶——那正是蒼白之露。",
			"lines": [{"text": "[b]靜謐之家社區中心[/b]\n社區中心門面整潔，笑容海報與標語貼得過於完美。越是溫和的氣氛，越讓人懷疑底下藏著什麼。"}, {"text": "[b]靜謐之家社區中心[/b]\n接待區安靜、乾淨、井然有序，卻少了真實生活的雜亂。想接近教團內部，這裡是最直接的入口。"}],
			"neighbors":[ "harbor_office"],
			"events":[
				{"id":"wf_q1","title":"靜謐之家冥想會","text":"靜謐之家在此舉辦冥想講座，空氣中瀰漫甜膩香氣。","options":[{"text":"偽裝信徒混入（話術）", "check":"話術", "result_text":"你試著混入。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: house_map_state["wf_quiet_house_infiltrated"]=true; investigator["wf_cult_clue"]=true; _log("你混入講座，聽到馬庫斯·維爾宣稱蒼白之露能打開內在之眼。")
										else: _log("信徒對你起疑，你只好離開。")}, {"text":"暗中觀察（偵查）", "check":"偵查", "result_text":"你暗中觀察。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_cult_clue"]=true; _log("你看到信徒分發藍色小瓶，並提到滿月觀測站。")
										else: _log("你沒看到關鍵細節。")}, {"text":"離開", "result_text":"你離開社區中心。", "effect":func(): pass}]},
				{"id":"wf_q2","title":"初階試藥儀式","text":"信徒遞給你一小瓶藍色液體，稱之為「看見真理的鑰匙」。空氣中的甜膩香氣讓人頭暈，你知道這就是蒼白之露。", "repeat_until":func(): return _wf_has_sample(),"options":[{"text":"用話術說服信徒交出樣本（話術）", "check":"話術", "result_text":"你試著說服對方。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: _wf_mark_sample(); investigator["wf_cult_clue"]=true; _log("[color=#90be6d]你編出一套『需要更純淨樣本帶回研究』的說法，信徒信以為真，交給你一瓶未稀釋的蒼白之露原液。[/color]")
										else: _log("信徒微笑搖頭，堅持要你先「親自體驗清醒」。")}, {"text":"以心理學引導信徒交出樣本（心理學）", "check":"心理學", "result_text":"你觀察並引導對方。", "effect":func():
										var r=_check_with_companion("心理學")
										if r.success: _wf_mark_sample(); investigator["wf_cult_clue"]=true; _log("[color=#90be6d]你看穿信徒對『被選中』的渴望，順勢引導他把你當成更高層的使者，成功取得一瓶蒼白之露原液。[/color]")
										else: _log("對方的狂熱壓過了你的引導，你沒能拿到樣本。")}, {"text":"偷走樣本（妙手）", "check":"妙手", "result_text":"你試著偷走樣本。", "effect":func():
										var r=_check_with_companion("妙手")
										if r.success: _wf_mark_sample(); _log("[color=#90be6d]你成功偷走一瓶蒼白之露原液。[/color]")
										else: _log("你差點被發現，只好空手離開。")}, {"text":"服用蒼白之露", "result_text":"你吞下白淚。", "effect":func(): _wf_drug_dream_check()}, {"text":"拒絕並離開", "result_text":"你拒絕服藥。", "effect":func(): _log("你拒絕了白淚，保持清醒。")}]}
			]
		},
		"community_college": {
			"name":"夜梟社區大學", "floor":"夜梟鎮",
			"desc":"夜梟社區大學校園空曠，藝術系公告欄貼著伊娜·萊恩的休學訊息。",
			"lines": [{"text": "[b]社區大學[/b]\n校園裡的日常還在繼續，但學生之間的低語透露不安。伊娜失蹤的消息，可能還留在同學與社團裡。"}, {"text": "[b]社區大學[/b]\n公告欄、教室與社團空間都有人來往。要打聽伊娜的下落，這裡比街頭謠言更可靠。"}],
			"neighbors":["old_oak_pharmacy", "student_dorm"],
			"events":[
				{"id":"wf_cc_ina1","title":"打聽伊娜的下落","text":"你拿著艾琳給的線索，在社區大學裡尋找認識伊娜·蕾恩的人。藝術系學生與社團成員之間似乎流傳著一些不安的傳聞。","visible_if":func(): return bool(investigator.get("wf_quest_accepted", false)) and not bool(house_map_state.get("wf_ina_rescued", false)) and not bool(house_map_state.get("wf_ina_dead", false)),"repeat_until":func(): return bool(house_map_state.get("wf_ina_lead_college", false)) or bool(house_map_state.get("wf_ina_rescued", false)) or bool(house_map_state.get("wf_ina_dead", false)),"options":[{"text":"詢問伊娜的同學（心理學）","check":"心理學","result_text":"你觀察伊娜同學的情緒與反應，試著找出誰在隱瞞。","effect":func():
					if not bool(investigator.get("wf_quest_accepted", false)):
						_log("你還沒從艾琳那裡得到明確委託，暫時不知道該從哪問起。")
						return
					var r=_check_with_companion("心理學")
					if r.success:
						house_map_state["wf_ina_lead_college"] = true
						house_map_state["wf_ina_rumor"] = true
						_log("[color=#90be6d]伊娜的同學避開你的視線後終於鬆口：「兩天前有人看到她在校門口被警察帶走。」[/color]")
					else:
						_log("同學們明顯很緊張，你沒抓到可追問的破綻。")}, {"text":"向社團朋友套話（話術）","check":"話術","result_text":"你用輕鬆的說法套問社團朋友最近的傳聞。","effect":func():
					if not bool(investigator.get("wf_quest_accepted", false)):
						_log("你還沒從艾琳那裡得到明確委託，暫時不知道該從哪問起。")
						return
					var r=_check_with_companion("話術")
					if r.success:
						house_map_state["wf_ina_lead_college"] = true
						house_map_state["wf_ina_rumor"] = true
						_log("[color=#90be6d]社團朋友壓低聲音：「前天晚上，幾個警察把伊娜帶走了。我們以為只是問話……」[/color]")
					else:
						_log("社團成員含糊帶過，你沒能套出有用情報。")}, {"text":"離開","result_text":"你先離開。","effect":func(): pass}]},
				{"id":"wf_cc1","title":"校園異常傳聞","text":"社區大學公告欄貼著心理諮商講座與失眠互助社的海報，角落卻有人塗寫著奇怪的滿月符號。","options":[{"text":"詢問學生近期異狀（話術）", "check":"話術", "result_text":"你詢問學生。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; _log("學生低聲說最近有人參加『靜謐之家』的聚會後，整個人變得異常平靜，卻常在夢中驚醒。")
										else: _log("學生含糊其辭，不願多談。")}, {"text":"查看公告欄與塗鴉（偵查）", "check":"偵查", "result_text":"你查看公告欄。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_cult_clue"]=true; _log("你辨認出塗鴉中的符號與靜謐之家傳單相似，旁邊寫著『滿月之前，門會開』。")
										else: _log("除了凌亂的塗鴉，你沒有找到明確線索。")}, {"text":"離開", "result_text":"你離開校園。", "effect":func(): pass}]}
			]
		},
		"evelyn_apartment": {
			"name":"艾琳的公寓", "floor":"夜梟鎮",
			"desc":"艾琳的公寓簡潔整齊，醫學筆記與未完成的分析散落桌上。",
			"lines": [{"text": "[b]艾琳公寓[/b]\n公寓簡潔克制，醫學書與筆記堆得整齊。生活痕跡裡看得出主人長期緊繃，卻仍勉強維持秩序。"}, {"text": "[b]艾琳公寓[/b]\n這裡不像危險現場，更像一個勉強喘息的地方。若艾琳願意多說，私下談話可能比醫院更坦白。"}],
			"neighbors":["fogport_hospital", "old_oak_pharmacy", "bluecrow_pawnshop"],
			"events":[
				{"id":"wf_ap_backup","category":"quest","title":"天花板暗格（艾琳遺物）","text":"你想起艾琳臨終前說過的話。公寓天花板有一塊看似平整、卻在邊角微微鬆動的板材。踮腳摸上去，果然有一處能掀起的暗格。","visible_if":func(): return bool(house_map_state.get("wf_evelyn_dead", false)) and bool(house_map_state.get("wf_evelyn_last_words_done", false)) and not bool(house_map_state.get("wf_evelyn_research_backup_found", false)),"repeat_until":func(): return bool(house_map_state.get("wf_evelyn_research_backup_found", false)),"options":[{"text":"取出暗格中的研究資料副本","result_text":"你掀開暗格，取出艾琳藏好的資料。","effect":func():
										if bool(house_map_state.get("wf_evelyn_research_backup_found", false)):
											_log("暗格裡已經空了。")
											return
										house_map_state["wf_evelyn_research_backup_found"] = true
										investigator["wf_evelyn_research_backup_found"] = true
										_grant_gear("evelyn_research_backup")
										_log_with_portrait("res://assets/portraits/evelyn_carter.jpg", "[b]艾琳的研究資料副本[/b]\n暗格裡放著一個用油布包好的硬殼資料夾，外面還壓著一張折起的手寫紙。你把油布解開，紙頁間夾著樣本編號、藥物反應紀錄與匆忙畫下的路線圖。")
										_log("[b]研究資料副本內容[/b]\n・蒼白之露觀察：艾琳記下了不同批次藥液的顏色、沉澱與氣味差異，推測它不是單純麻醉劑，而是會放大夢境暗示與依賴性的混合藥。\n・受害者症狀：失眠、夢遊、共同夢境、對『清醒』的執著、失蹤前後的記憶斷裂。\n・時間線：失蹤與聚會、送藥、深夜移動的時間高度重疊。\n・據點比對：舊碼頭倉庫、靜謐之家社區中心、廢棄罐頭廠與廢棄氣象觀測站被反覆圈註。")
										_log("[b]艾琳留下的最後一頁[/b]\n『如果你看到這份副本，代表我沒能親手把事情做完。別急著替我報仇，先把證據串起來。救得了的人就救，來不及的人就替他們把真相留下。——E.C.』")
										_log("[color=#90be6d]獲得關鍵物品：艾琳的研究資料副本。[/color]")
										_update_status()}, {"text":"先不動暗格","result_text":"你先記下位置，暫時沒有碰暗格。","effect":func(): pass}]},
				{"id":"wf_ap1","title":"艾琳的公寓","text":"公寓裡有醫學筆記與一張夜梟鎮地圖。這裡暫時還算安靜，能讓人喘口氣。","options":[{"text":"睡一覺（消耗8小時）", "result_text":"你在公寓裡睡了一覺。", "effect":func():
										_advance_game_time(480, "休息")
										var heal := rng.randi_range(1, 3)
										var php := int(investigator.get("hp", 0))
										var pmax := int(investigator.get("max_hp", php))
										investigator["hp"] = mini(pmax, php + heal)
										for c in companions:
											if c is Dictionary:
												var cd: Dictionary = c
												var chp := int(cd.get("hp", 0))
												var cmax := int(cd.get("max_hp", chp))
												if chp > 0 and chp < cmax:
													cd["hp"] = mini(cmax, chp + heal)
										_sync_primary_companion()
										_check_major_wound_recovery()
										_log("[color=#90be6d]睡了一覺，隊伍全體恢復 %d 點 HP（含調查員與同行隊友）。[/color]" % heal)
										_update_status()}, {"text":"稍作休息", "result_text":"你稍作休息。", "effect":func(): _heal_hp(1, "小憩")}, {"text":"離開", "result_text":"你離開公寓。", "effect":func(): pass}]}
			]
		},
		"victim_family_home": {
			"name":"受害者家屬住宅", "floor":"夜梟鎮",
			"desc":"受害者家屬住宅籠罩悲傷，家人描述患者醒後的空白與改變。",
			"lines": [{"text": "[b]受害者家宅[/b]\n屋內凌亂卻不髒，像是主人突然中斷了日常生活。家屬的沉默與恐懼，往往比警方紀錄更真實。"}, {"text": "[b]受害者家宅[/b]\n照片、藥罐與凌亂床鋪都還留著人的痕跡。追查失蹤與用藥經過時，這裡能拼出缺的一塊。"}],
			"neighbors":["old_oak_pharmacy", "town_archive", "student_dorm"],
			"events":[
				{"id":"wf_vf1","title":"家屬證詞","text":"受害者家屬描述親人醒後空白的眼神與加入靜謐之家的經過。","options":[{"text":"安撫家屬（心理學）", "check":"心理學", "result_text":"你安撫家屬。", "effect":func():
										var r=_check_with_companion("心理學")
										if r.success: investigator["wf_victim_clue"]=true; _heal_san(1, "安撫家屬"); _log("家屬感謝你，並說受害者曾去過靜謐之家。")
										else: _log("家屬情緒崩潰，無法多說。")}, {"text":"檢查房間（偵查）", "check":"偵查", "result_text":"你檢查房間。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_rumor"]=true; _log("你找到一張靜謐之家冥想講座傳單。")
										else: _log("房間沒有明顯線索。")}, {"text":"離開", "result_text":"你離開住宅。", "effect":func(): pass}]}
			]
		},
		"community_library": {
			"name":"社區圖書館", "floor":"夜梟鎮",
			"desc":"社區圖書館安靜肅穆，心理學與哲學書架被頻繁翻閱。",
			"lines": [{"text": "[b]社區圖書館[/b]\n圖書館安靜乾燥，翻頁聲和腳步聲都被放大。舊報紙、地方資料與借閱紀錄，可能藏著被忽略的線索。"}, {"text": "[b]社區圖書館[/b]\n這裡適合慢慢查，不適合急躁。若要確認傳聞、日期或人名，圖書館比酒吧可靠。"}],
			"neighbors":["student_dorm", "town_archive"],
			"events":[
				{"id":"wf_g28","title":"打聽傳聞","text":"你向附近的人打聽最近的怪事。","options":[{"text":"打聽傳聞（話術）", "check":"話術", "result_text":"你進行打聽傳聞。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; _log("有人提到白淚、夢囈與失蹤者。")
										else: _log("對方不願多說。")}, {"text":"離開", "result_text":"你離開此地。", "effect":func(): pass}]}
			]
		},
		"student_dorm": {
			"name":"學生宿舍", "floor":"夜梟鎮",
			"desc":"學生宿舍走廊昏暗，牆上有靜謐之家聚會傳單。",
			"lines": [{"text": "[b]學生宿舍[/b]\n宿舍走廊有泡麵味與潮濕洗衣味，門後傳來零碎談話。年輕人知道的八卦多，但不一定知道哪些重要。"}, {"text": "[b]學生宿舍[/b]\n房門、佈告欄與聊天聲拼出校園日常。要找伊娜的人際線索，這裡值得耐心問。"}],
			"neighbors":["community_college", "community_library", "victim_family_home"],
			"events":[
				{"id":"wf_g29","title":"安靜觀察","text":"你停下腳步觀察周遭。","options":[{"text":"安靜觀察（聆聽）", "check":"聆聽", "result_text":"你進行安靜觀察。", "effect":func():
										var r=_check_with_companion("聆聽")
										if r.success: investigator["wf_rumor"]=true; _log("你聽見宿舍走廊盡頭傳來壓抑的啜泣與夢囈，卻沒看到任何房門打開。")
										else: _log("只有風聲與遠處的車聲。")}, {"text":"離開", "result_text":"你離開此地。", "effect":func(): pass}]}
			]
		},
				"weather_observatory": {
			"name":"廢棄氣象觀測站", "floor":"夜梟鎮",
			"desc":"廢棄氣象觀測站聳立山丘，星象儀與非人符號指向滿月儀式。",
			"neighbors":["swamp_fungi"],
			"events":[
				{"id":"wf_o1","title":"滿月儀式","text":"廢棄氣象觀測站頂端星象儀嗡嗡作響，馬庫斯·維爾的聲音穿過夜色。", "repeat_until":func(): return bool(house_map_state.get('wf_ritual_stopped', false)),"options":[{"text":"阻止儀式", "result_text":"你踏入儀式現場。", "effect":func(): _wf_final_ritual()}, {"text":"先觀察", "result_text":"你先觀察。", "effect":func():
										var r=_check_with_companion("偵查")
										if r.success: investigator["wf_observatory_known"]=true; _log("你確認儀式核心是星象儀與蒼白之露共鳴。")
										else: _log("現場太亂，你看不清細節。")}, {"text":"撤退", "result_text":"你暫時撤退。", "effect":func(): _log("你記下觀測站的佈局。")}]}
			]
		},
				"abandoned_mine_fp": {
			"name":"廢棄礦道", "floor":"夜梟鎮",
			"desc":"廢棄礦道深處傳來回聲，像有人在黑暗中呼吸。",
			"neighbors":["shipyard_fp", "suburb_forest", "sea_cliff_path"],
			"events":[
				{"id":"wf_g37","title":"打聽傳聞","text":"你向附近的人打聽最近的怪事。","options":[{"text":"打聽傳聞（話術）", "check":"話術", "result_text":"你進行打聽傳聞。", "effect":func():
										var r=_check_with_companion("話術")
										if r.success: investigator["wf_rumor"]=true; _log("有人提到白淚、夢囈與失蹤者。")
										else: _log("對方不願多說。")}, {"text":"離開", "result_text":"你離開此地。", "effect":func(): pass}]}
			]
		},
	}

func _init_ancient_shrine_dream_map() -> void:
	house_map_state = {
		"floor": "幽林古社",
		"current": "mossy_steps",
		"triggered": {},
		"landmarks": _ancient_shrine_dream_landmarks(),
		"escaped": false,
		"needs_center": true,
		"dream_seal_active": true,
		"dream_seal_broken_by_ritual": false,
		"dream_seal_broken_by_spell": false,
		"dream_doremy_met": false
	}
	investigator["dream_found_barrier"] = true
	_log("[b][color=#d8c3a5]你在夢境中踏上佈滿青苔的歪斜石階。霧氣低垂，四周樹影扭曲，無形結界封鎖了去路。石階上方通往破敗鳥居與腐朽的古舊神社。尋找神社信物並交給本殿的哆來咪·蘇伊特，才能恢復結界離開夢境。[/color][/b]")

func _spawn_combat_test_companions() -> void:
	companions = []
	companion = {}
	companion_selected_index = 0
	var defs := [
		{
			"id":"test_ally_1", "name":"測試隊友A", "role":"近戰型", "portrait":"res://assets/portraits/default_male_silhouette.png", "gender":"male",
			"hp":12, "max_hp":12, "san":60, "max_san":60, "mp":10, "max_mp":10, "luck":50,
			"attrs":{"STR":70,"CON":60,"SIZ":65,"DEX":60,"APP":50,"INT":60,"POW":50,"EDU":50,"LUCK":50},
			"skills":{"格鬥(鬥毆)":60,"閃避":40,"急救":40,"偵查":40,"聆聽":40,"投擲":40}
		},
		{
			"id":"test_ally_2", "name":"測試隊友B", "role":"射擊型", "portrait":"res://assets/portraits/default_female_silhouette.png", "gender":"female",
			"hp":11, "max_hp":11, "san":55, "max_san":55, "mp":10, "max_mp":10, "luck":50,
			"attrs":{"STR":55,"CON":55,"SIZ":60,"DEX":70,"APP":50,"INT":65,"POW":50,"EDU":55,"LUCK":50},
			"skills":{"手槍":65,"格鬥(鬥毆)":40,"閃避":35,"急救":50,"偵查":55,"聆聽":45}
		},
		{
			"id":"test_ally_3", "name":"測試隊友C", "role":"支援型", "portrait":"res://assets/portraits/default_male_silhouette.png", "gender":"male",
			"hp":10, "max_hp":10, "san":70, "max_san":70, "mp":14, "max_mp":14, "luck":55,
			"attrs":{"STR":45,"CON":50,"SIZ":55,"DEX":55,"APP":60,"INT":75,"POW":70,"EDU":70,"LUCK":55},
			"skills":{"急救":70,"醫學":50,"心理學":50,"閃避":30,"格鬥(鬥毆)":30,"偵查":45,"聆聽":50,"神祕學見聞":40}
		}
	]
	for d in defs:
		_add_companion_member(d)
	_log("[color=#90be6d]測試隊友已加入：測試隊友A、測試隊友B、測試隊友C[/color]")

func _init_combat_test_range_map() -> void:
	house_map_state = {
		"floor": "測試場",
		"current": "test_entry",
		"triggered": {},
		"landmarks": _combat_test_range_landmarks(),
		"escaped": false,
		"needs_center": true
	}
	_log("[b][color=#f4a261]戰鬥測試場已準備完成。可在此重複戰鬥、免費拿取武器/道具、並進行恢復。[/color][/b]")

func _combat_test_range_landmarks() -> Dictionary:
	return {
		"test_weapon_shop": {
			"name":"武器商", "floor":"測試場",
			"desc":"免費武器補給站，各類武器任你拿取測試。",
			"lines":[{"text":"[b]武器商[/b]\n牆上掛滿各式武器，測試用補給完全免費。"}],
			"neighbors":["test_arena"],
			"events":[]
		},
		"test_arena": {
			"name":"戰鬥場", "floor":"測試場",
			"desc":"可重複進行戰鬥測試的場地。",
			"lines":[{"text":"[b]戰鬥場[/b]\n一片開闊的測試場地，隨時可以召喚敵人進行戰鬥。"}],
			"neighbors":["test_weapon_shop","test_item_shop","test_entry"],
			"events":[
				{"id":"test_arena_fight","title":"重複戰鬥測試","text":"你可以在此召喚敵人進行戰鬥測試（可重複）。","repeat_until":func(): return false,"options":[
					{"text":"戰鬥：1 名狂熱信徒","result_text":"你召喚了測試敵人。","effect":func():
						_start_combat(["cultist_zealot"], "測試戰鬥：1 名狂熱信徒出現。", true, false, true)},
					{"text":"戰鬥：2 名狂熱信徒","result_text":"你召喚了測試敵人。","effect":func():
						_start_combat(["cultist_zealot","cultist_zealot"], "測試戰鬥：2 名狂熱信徒出現。", true, false, true)},
					{"text":"戰鬥：1 名墓穴食屍鬼","result_text":"你召喚了測試敵人。","effect":func():
						_start_combat(["grave_ghoul"], "測試戰鬥：墓穴食屍鬼出現。", true, false, true)},
					{"text":"先離開","result_text":"你暫時離開戰鬥場。","effect":func(): pass}
				]}
			]
		},
		"test_item_shop": {
			"name":"道具商", "floor":"測試場",
			"desc":"免費道具補給站，各類道具任你拿取測試。",
			"lines":[{"text":"[b]道具商[/b]\n貨架上擺滿調查與生存用品，測試用補給完全免費。"}],
			"neighbors":["test_arena"],
			"events":[]
		},
		"test_entry": {
			"name":"入口/休息區", "floor":"測試場",
			"desc":"測試場入口，也是安全的恢復場所。",
			"lines":[{"text":"[b]入口/休息區[/b]\n這裡很安全，可以整理狀態、恢復體力後再去測試。"}],
			"neighbors":["test_arena"],
			"events":[
				{"id":"test_rest","title":"恢復場所","text":"你可以在這裡恢復 HP / SAN / MP（測試用，可重複）。","repeat_until":func(): return false,"options":[
					{"text":"完全恢復（HP/SAN/MP）","result_text":"你稍作休息，狀態完全恢復。","effect":func():
						_test_restore_party_full()},
					{"text":"只恢復 HP","result_text":"你處理傷勢。","effect":func():
						_test_restore_party_hp()},
					{"text":"先離開","result_text":"你準備繼續測試。","effect":func(): pass}
				]}
			]
		}
	}

func _test_restore_party_full() -> void:
	if not investigator.is_empty():
		investigator["hp"] = int(investigator.get("max_hp", investigator.get("hp", 1)))
		investigator["san"] = int(investigator.get("max_san", investigator.get("san", 0)))
		if investigator.has("max_mp"):
			investigator["mp"] = int(investigator.get("max_mp", investigator.get("mp", 0)))
		investigator["major_wound"] = false
		investigator["dying"] = false
		investigator["unconscious"] = false
	_log("[color=#90be6d]調查員狀態已完全恢復。[/color]")
	for i in range(companions.size()):
		var c = companions[i]
		if c is Dictionary:
			c["hp"] = int(c.get("max_hp", c.get("hp", 1)))
			c["san"] = int(c.get("max_san", c.get("san", 0)))
			if c.has("max_mp"):
				c["mp"] = int(c.get("max_mp", c.get("mp", 0)))
			c["major_wound"] = false
			c["dying"] = false
			c["unconscious"] = false
			companions[i] = c
	if companions.size() > 0:
		_log("[color=#90be6d]隊友狀態也已恢復。[/color]")
	_update_status()

func _test_restore_party_hp() -> void:
	if not investigator.is_empty():
		investigator["hp"] = int(investigator.get("max_hp", investigator.get("hp", 1)))
		investigator["major_wound"] = false
		investigator["dying"] = false
		investigator["unconscious"] = false
	for i in range(companions.size()):
		var c = companions[i]
		if c is Dictionary:
			c["hp"] = int(c.get("max_hp", c.get("hp", 1)))
			c["major_wound"] = false
			c["dying"] = false
			c["unconscious"] = false
			companions[i] = c
	_log("[color=#90be6d]HP 已恢復。[/color]")
	_update_status()


func _ancient_shrine_dream_landmarks() -> Dictionary:
	return {
		"torii_gate": {
			"name":"鳥居", "floor":"幽林古社",
			"desc":"斑駁褪色的破敗鳥居矗立在歪斜石階盡頭，彷彿界定著某種禁忌邊界。鳥居外的森林被無形結界封鎖。",
			"lines": [{"text": "[b]鳥居[/b]\n斑駁的鳥居立在歪斜石階盡頭，像一道被遺忘很久的邊界。柱上殘留模糊符痕，外側空氣帶著不自然的阻力。"}, {"text": "[b]鳥居[/b]\n風穿過林梢時，鳥居附近反而安靜得刺耳。若想離開這片夢境，得先弄清這道結界的來由。"}],
			"neighbors":["shrine_approach","mossy_steps"],
			"events":[
				{"id":"tg1","title":"結界觸感","repeat_until":"dream_found_barrier","text":"你伸手碰觸鳥居外的空氣，一層冰冷的阻力將你彈回。","options":[
					{"text":"感受結界（POW）","check":"POW","result_text":"你集中精神感受結界。","effect":func():
						investigator["dream_found_barrier"] = true
						var r=_check_with_companion("POW")
						if r.success: _heal_san(1, "心神安定"); _log("你感受到結界的紋理，雖然恐懼，但也掌握了它的存在。")
						else: _lose_san(1, "結界反衝"); if _check_end(): return},
					{"text":"觀察鳥居符痕（偵查）","check":"偵查","result_text":"你檢查鳥居上的痕跡。","effect":func():
						investigator["dream_found_barrier"] = true
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("notebook_pencil"); _log("你在鳥居柱上發現淡淡符痕，抄錄下來後可能有用。")
						else: _log("符痕太模糊，看不清楚。")},
					{"text":"後退觀望","result_text":"你暫時後退。","effect":func():
						investigator["dream_found_barrier"] = true
						_log("結界確實存在，你必須另找出路。")}
				]},
				{"id":"tg2","title":"霧中低語","text":"鳥居外的霧氣中傳來低語，像是有人在呼喚你的名字。","options":[
					{"text":"專注聆聽（聆聽）","check":"聆聽","result_text":"你屏息聆聽。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["dream_heard_whisper"]=true; _log("你聽見「神社……御札……」的零碎字句。")
						else: _lose_san(1, "霧中低語"); if _check_end(): return},
					{"text":"穩住心神（意志）","check":"POW","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你沒有被低語影響。")
						else: _lose_san(1, "低語侵擾"); if _check_end(): return},
					{"text":"轉身離開","result_text":"你不去理會。","effect":func(): _log("你把低語拋在腦後。")}
				]},
				{"id":"tg3","title":"石階下的供品","text":"鳥居旁的石縫裡塞著一個小布包，似乎是很久以前的供品。","options":[
					{"text":"取出布包（DEX）","check":"DEX","result_text":"你小心取出布包。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _grant_gear("lighter_matches"); _add_cash(rng.randi_range(5, 20), "供品布包中的零錢"); _log("布包裡有火柴與少量零錢。")
						else: _lose_hp(1, "石縫刮傷"); if _check_end(): return},
					{"text":"檢查布包（偵查）","check":"偵查","result_text":"你檢查布包。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("bandage"); _log("你找到一捲乾淨的繃帶。")
						else: _log("布包散開，裡面什麼也沒剩下。")},
					{"text":"不碰供品","result_text":"你沒有碰它。","effect":func(): _log("你選擇尊重這份供品。")}
				]},
				{"id":"tg_relic","title":"鳥居下的注連繩結","repeat_until":func(): return _has_item("shrine_relic_shimenawa"), "text":"鳥居橫樑下方，鬆脫的注連繩結垂落在陰影中。乾枯稻草編織的粗繩草屑脫落，中央夾著一塊佈滿青苔、表面風化的灰白石塊。","options":[
					{"text":"小心取下繩結（DEX）","check":"DEX","result_text":"你小心取下注連繩結。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_grant_gear("shrine_relic_shimenawa")
							_log("[color=#f4d35e]你取得信物：鬆脫的注連繩結（境界的標記）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("繩結卡在橫樑縫隙中，你沒能取下。")},
					{"text":"用力拉下（STR）","check":"STR","result_text":"你用力拉下繩結。","effect":func():
						var r=_check_with_companion("STR")
						if r.success:
							_grant_gear("shrine_relic_shimenawa")
							_log("[color=#f4d35e]你取得信物：鬆脫的注連繩結（境界的標記）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_lose_hp(1, "被落下的石塊擦傷")
							if _check_end(): return
							_log("石塊擦傷了你，繩結仍掛在橫樑下。")},
					{"text":"先不碰","result_text":"你先不碰。","effect":func(): _log("你記下注連繩結的位置。")}
				]}
			]
		},
		"mossy_steps": {
			"name":"苔蘚石階", "floor":"幽林古社",
			"desc":"長長的古老石階佈滿青苔，因地層下陷而歪斜不規則，每一步都像踩在潮濕的骨節上。",
			"lines": [{"text": "[b]苔蘚石階[/b]\n石階被青苔和落葉覆住，每一步都濕滑不穩。往上是古社，往下樹影更深，像是刻意把人困在這條路上。"}, {"text": "[b]苔蘚石階[/b]\n石縫間積著潮氣與泥土，腳印很快就會被抹平。這裡適合觀察來路，也得小心別踩空。"}],
			"neighbors":["torii_gate"],
			"events":[
				{"id":"ms1","title":"濕滑石階","text":"歪斜的石階又濕又滑，你差點失足。","options":[
					{"text":"穩住身體（DEX）","check":"DEX","result_text":"你試著穩住身體。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你穩住腳步，小心通過。")
						else: _lose_hp(1, "石階摔傷"); if _check_end(): return},
					{"text":"抓住旁邊樹根（STR）","check":"STR","result_text":"你抓住樹根。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _log("你借力穩住身體。")
						else: _lose_hp(1, "石階摔傷"); if _check_end(): return},
					{"text":"慢慢爬上去","result_text":"你放慢速度。","effect":func(): _advance_game_time(10, "小心通過石階"); _log("你花時間安全通過石階。")}
				]},
				{"id":"ms2","title":"石階裂縫","text":"石階裂縫中卡著一個生鏽的小盒子。","options":[
					{"text":"撬開裂縫（STR）","check":"STR","result_text":"你試著撬開裂縫。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _grant_gear("crowbar"); _log("你撬出盒子，裡面還有一根撬棍。")
						else: _log("裂縫太緊，你沒能打開。")},
					{"text":"仔細檢查（偵查）","check":"偵查","result_text":"你檢查盒子。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(10, 30), "石階裂縫中的舊錢幣"); _log("你從盒子縫隙取出幾枚舊錢幣。")
						else: _log("你什麼也沒拿到。")},
					{"text":"不理會","result_text":"你繼續前進。","effect":func(): _log("你沒有浪費時間。")}
				]},
				{"id":"ms3","title":"青苔下的腳印","text":"青苔下有一串不像人類的腳印，延伸向神社方向。","options":[
					{"text":"追蹤腳印（追蹤）","check":"追蹤","result_text":"你追蹤腳印。","effect":func():
						var r=_check_with_companion("追蹤")
						if r.success: investigator["dream_tracks"]=true; _log("腳印通往拜殿與古池之間，像是某種生物常走的路線。")
						else: _log("腳印在石階上斷了。")},
					{"text":"辨識腳印（自然學）","check":"自然學","result_text":"你辨識腳印。","effect":func():
						var r=_check_with_companion("自然學")
						if r.success: investigator["dream_clue_creature"]=true; _log("這不像普通動物，更像某種在濕地活動的異常生物。")
						else: _log("你無法辨識。")},
					{"text":"避開腳印","result_text":"你繞開腳印。","effect":func(): _log("你謹慎地避開那串腳印。")}
				]}
			]
		},
		"shrine_approach": {
			"name":"參道", "floor":"幽林古社",
			"desc":"通往神社的參道被枯葉與泥土覆蓋，兩側石燈籠傾倒破裂，空氣中有陳年腐朽的氣息。",
			"lines": [{"text": "[b]參道[/b]\n參道被枯葉與泥土掩住，兩側石燈籠傾斜破損。越往神社方向走，空氣越沉，像有人還在暗處注視。"}, {"text": "[b]參道[/b]\n砂石路面殘留零碎供品與腳印痕跡。這條路連著鳥居與拜殿，是追查古社動線的必經之處。"}],
			"neighbors":["saisen_box","fallen_shrine","torii_gate"],
			"events":[
				{"id":"sa1","title":"傾倒石燈籠","text":"一座石燈籠倒在路中，燈室裡似乎有東西。","options":[
					{"text":"搬開石燈籠（STR）","check":"STR","result_text":"你搬開石燈籠。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _grant_gear("flashlight"); _log("你在燈室裡找到一支還能用的手電筒。")
						else: _lose_hp(1, "搬動受傷"); if _check_end(): return},
					{"text":"伸手摸索（DEX）","check":"DEX","result_text":"你伸手摸索。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _grant_gear("antiseptic"); _log("你摸到一瓶消毒劑。")
						else: _log("裡面只有碎石。")},
					{"text":"繞過去","result_text":"你繞過石燈籠。","effect":func(): _log("你沒有碰那座石燈籠。")}
				]},
				{"id":"sa2","title":"腐朽氣息","text":"參道旁的樹叢傳來腐朽氣息，像是有東西死在裡面。","options":[
					{"text":"忍住惡臭調查（CON）","check":"CON","result_text":"你忍住惡臭調查。","effect":func():
						var r=_check_with_companion("CON")
						if r.success: _maybe_grant_random_gear(0.5); _log("你在樹叢裡找到一個被遺棄的背包，裡面還有可用物品。")
						else: _lose_hp(1, "噁心反胃"); if _check_end(): return},
					{"text":"從遠處觀察（偵查）","check":"偵查","result_text":"你從遠處觀察。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["dream_clue_creature"]=true; _log("你看到樹叢下有白色骨骸與黏液痕跡。")
						else: _log("霧氣太濃，看不清楚。")},
					{"text":"快步離開","result_text":"你快步離開。","effect":func(): _lose_san(0, ""); _log("你決定不靠近。")}
				]},
				{"id":"sa3","title":"路邊地藏","text":"一尊小地藏像歪斜地立在路邊，像前放著乾枯的供花。","options":[
					{"text":"整理地藏像（DEX）","check":"DEX","result_text":"你整理地藏像。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _heal_san(1, "心神安定"); _log("你把地藏像扶正，心裡稍微安定了一些。")
						else: _log("地藏像太重，你沒能扶正。")},
					{"text":"檢查供花下方（偵查）","check":"偵查","result_text":"你檢查供花下方。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("smelling_salts"); _log("你找到一小包嗅鹽，可能是前人留下的。")
						else: _log("只有枯花與泥土。")},
					{"text":"合掌致意","result_text":"你合掌致意。","effect":func(): _log("你默默致意後離開。")}
				]}
			]
		},
		"old_cherry_tree": {
			"name":"枯萎老樹", "floor":"幽林古社",
			"desc":"神社後方高處盤踞著一棵枯萎老樹，樹皮剝落、枝幹乾裂如黑骨，根部深深扎入潮濕土中，彷彿仍在吸取夢境中的殘念。",
			"lines": [{"text": "[b]老櫻樹[/b]\n枯老櫻樹在夜色中伸展扭曲枝幹，樹根與樹洞藏著被刻意留下的東西。風一吹，落葉聲像低低的耳語。"}, {"text": "[b]老櫻樹[/b]\n樹皮裂開處沾著泥與舊繩纖維，供奉台旁安靜得不自然。若要找信物或線索，樹洞與樹根附近值得細看。"}],
			"neighbors":["living_quarters","dark_forest_n"],
			"events":[
				{"id":"ct1","title":"乾裂樹影","text":"枯萎老樹的影子在地面緩慢扭動，乾裂枝條彷彿在無聲抓撓空氣。","options":[
					{"text":"穩住心神（POW）","check":"POW","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你看清那只是夢境扭曲造成的錯覺。")
						else: _lose_san(1, "扭曲樹影"); if _check_end(): return},
					{"text":"用光照射（偵查）","check":"偵查","result_text":"你用光照射樹影。","effect":func():
						if _has_light_source():
							var r=_check_with_companion("偵查")
							if r.success: investigator["dream_clue_tree"]=true; _log("光線下你看到樹根纏著褪色的舊御札碎片。")
							else: _log("樹影晃動，看不清細節。")
						else:
							_log("[color=#f4a261]你沒有照明物件，枯樹陰影更顯詭異。[/color]")},
					{"text":"退開","result_text":"你退開。","effect":func(): _log("你不想靠近那棵枯萎老樹。")}
				]},
				{"id":"ct2","title":"樹洞殘藏","text":"枯萎老樹的樹洞散發腐木與霉土味，黑暗中似乎藏著前人遺留的物品。","options":[
					{"text":"伸手摸索（DEX）","check":"DEX","result_text":"你伸手摸索。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _grant_gear("whiskey_flask"); _log("你摸到一個小酒壺，裡面還有酒。")
						else: _lose_hp(1, "樹洞刮傷"); if _check_end(): return},
					{"text":"先照明再看（偵查）","check":"偵查","result_text":"你照明查看。","effect":func():
						if not _has_light_source():
							_log("[color=#f4a261]你沒有照明物件，無法看清樹洞。[/color]")
							return
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("first_aid_kit"); _log("你在樹洞深處找到一個急救箱。")
						else: _log("樹洞裡只有腐木與乾枯落葉。")},
					{"text":"不伸手","result_text":"你不冒險。","effect":func(): _log("你決定不把手伸進去。")}
				]},
				{"id":"ct3","title":"枯根纏路","text":"乾枯樹根像黑色觸手般隆起，擋住通往周邊的小路。","options":[
					{"text":"跨越樹根（DEX）","check":"DEX","result_text":"你跨越樹根。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你靈巧地跨過枯根。")
						else: _lose_hp(1, "絆倒擦傷"); if _check_end(): return},
					{"text":"用力踩斷枯根（STR）","check":"STR","result_text":"你踩斷枯根。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _log("枯根斷裂，你開出一條路。")
						else: _lose_hp(1, "腳踝扭傷"); if _check_end(): return},
					{"text":"繞路","result_text":"你繞路。","effect":func(): _advance_game_time(10, "繞過枯根"); _log("你繞過枯萎老樹的樹根區域。")}
				]},
				{"id":"ct_relic","title":"樹洞中的陳舊御守","repeat_until":func(): return _has_item("shrine_relic_sakura_petal"), "text":"老櫻樹的樹洞深處，供奉台後方靜靜躺著一枚陳舊的御守。布面褪色、邊角磨損，繫繩也有些鬆開，卻仍被仔細收好，像是有人把重要的願望託付給了這裡。","options":[
					{"text":"小心拿起御守（DEX）","check":"DEX","result_text":"你小心拿起御守。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_grant_gear("shrine_relic_sakura_petal")
							_log("[color=#f4d35e]你獲得信物：陳舊的御守(願望的象徵)。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("御守差點從你指間滑落，你連忙穩住手，還需要更小心。")},
					{"text":"借助光源查看（調查）","check":"調查","result_text":"你照亮樹洞查看御守。","effect":func():
						if not _has_light_source():
							_log("[color=#f4a261]你沒有照明物件，無法在樹洞深處安全取物。[/color]")
							return
						var r=_check_with_companion("偵查")
						if r.success:
							_grant_gear("shrine_relic_sakura_petal")
							_log("[color=#f4d35e]你獲得信物：陳舊的御守(願望的象徵)。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("你看見了御守，但一時沒能穩妥地取下。")},
					{"text":"先不碰它","result_text":"你先不碰它。","effect":func(): _log("你暫時把御守留在原處。")}
				]}
			]
		},
		"purification_basin": {
			"name":"手水舍", "floor":"幽林古社",
			"desc":"手水舍的木棚歪斜，石盆中的水黑得像墨，水面偶爾泛起不該出現的漣漪。",
			"lines": [{"text": "[b]手水舍[/b]\n石造手水舍積著冷水，木柄勺子斜靠在邊緣。水面看似平靜，卻映出不該出現的影子。"}, {"text": "[b]手水舍[/b]\n這裡本該是淨身之處，如今只剩潮濕石味與不安。靠近前最好先觀察水面與周圍痕跡。"}],
			"neighbors":["haiden","saisen_box"],
			"events":[
				{"id":"pb1","title":"黑水漣漪","text":"石盆黑水無風自動，泛起一圈圈漣漪。","options":[
					{"text":"觀察水面（偵查）","check":"偵查","result_text":"你觀察水面。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _heal_san(1, "短暫安定"); _log("你看到水下倒影不是你，而是一座完整的神社；那景象詭異卻也讓你感到一絲熟悉的安定。")
						else: _lose_san(1, "詭異倒影"); if _check_end(): return},
					{"text":"後退（DEX）","check":"DEX","result_text":"你立刻後退。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你及時後退，黑水沒有濺到你。")
						else: _lose_hp(1, "黑水濺傷"); if _check_end(): return},
					{"text":"不靠近","result_text":"你不靠近。","effect":func(): _log("你避開手水舍。")}
				]},
				{"id":"pb2","title":"水勺下的紙片","text":"手水勺下壓著一片濕透的紙片。","options":[
					{"text":"取出紙片（DEX）","check":"DEX","result_text":"你取出紙片。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _add_cash(rng.randi_range(5, 15), "濕紙片中的零錢"); _log("紙片上殘留著神社祭祀的零碎字句，你記下重點，還找到一些零錢。")
						else: _log("紙片碎成爛泥。")},
					{"text":"小心烘乾觀察（偵查）","check":"偵查","result_text":"你小心觀察。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _heal_san(1, "理解祭祀字句"); _add_cash(rng.randi_range(5, 15), "繪馬架下的零錢"); _log("你辨認出紙片上的字句，心神稍定，還在架下找到一些零錢。")
						else: _log("字跡完全暈開。")},
					{"text":"丟回水中","result_text":"你把它丟回去。","effect":func(): _log("紙片沉入黑水。")}
				]},
				{"id":"pb3","title":"水盆底的硬物","text":"黑水中似乎有硬物撞到石盆。","options":[
					{"text":"撈起硬物（STR）","check":"STR","result_text":"你伸手撈起。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _grant_gear("rope_grappling_hook"); _log("你撈起一段帶鉤繩索，或許能派上用場。")
						else: _lose_san(1, "冰冷觸感"); if _check_end(): return},
					{"text":"用工具撈（偵查）","check":"偵查","result_text":"你用工具撈。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(10, 40), "手水盆中的舊硬幣"); _log("你撈起幾枚舊硬幣。")
						else: _log("什麼都沒撈到。")},
					{"text":"離開","result_text":"你離開手水舍。","effect":func(): _log("你不想碰黑水。")}
				]}
			]
		},
		"saisen_box": {
			"name":"賽錢箱前", "floor":"幽林古社",
			"desc":"拜殿門口的賽錢箱常年空蕩，木紋如乾枯血管般龜裂，彷彿一張無聲張開的漆黑巨口。",
			"lines": [{"text": "[b]賽錢箱[/b]\n賽錢箱木板開裂，邊角磨得發亮，像曾被人反覆摸索。箱內空蕩，卻不代表什麼都沒留下。"}, {"text": "[b]賽錢箱[/b]\n箱前地面有零散灰塵與細小刮痕。若有人慌忙藏過東西，這裡可能會有遺落的線索。"}],
			"neighbors":["purification_basin","honden","engawa","shrine_approach"],
			"events":[
				{"id":"sb1","title":"龜裂賽錢箱","text":"賽錢箱裂縫中透出微弱的冷風，像是在呼吸。","options":[
					{"text":"往裡看（偵查）","check":"偵查","result_text":"你往裂縫裡看。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: investigator["dream_clue_shrine"]=true; _log("你看到箱底刻著破舊的神社紋樣，似乎與本殿有關。")
						else: _lose_san(1, "箱中黑暗"); if _check_end(): return},
					{"text":"伸手探入（DEX）","check":"DEX","result_text":"你伸手探入。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _add_cash(rng.randi_range(20, 60), "賽錢箱中的舊供奉錢"); _log("你摸到一些舊供奉錢。")
						else: _lose_hp(1, "木刺割傷"); if _check_end(): return},
					{"text":"不碰","result_text":"你退後。","effect":func(): _log("那裂縫讓你很不安。")}
				]},
				{"id":"sb2","title":"箱旁舊鈴","text":"賽錢箱旁掛著一個生鏽的小鈴，輕輕一碰就發出沙啞聲響。","options":[
					{"text":"搖鈴（POW）","check":"POW","result_text":"你搖動小鈴。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _heal_san(1, "心神安定"); _log("鈴聲雖沙啞，但讓你心神稍定。")
						else: _lose_san(1, "鈴聲回響"); if _check_end(): return},
					{"text":"檢查鈴繩（偵查）","check":"偵查","result_text":"你檢查鈴繩。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(10, 25), "鈴繩旁的舊錢"); _log("繩子已經朽爛，但你在鈴座旁找到一些舊錢。")
						else: _log("繩子一碰就碎了。")},
					{"text":"安靜離開","result_text":"你沒有搖鈴。","effect":func(): _log("你不想驚動什麼。")}
				]},
				{"id":"sb3","title":"拜殿陰影","text":"拜殿深處的陰影裡堆滿來歷不明的舊物，彷彿有人剛整理過。","options":[
					{"text":"進入查看（偵查）","check":"偵查","result_text":"你進入查看。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _maybe_grant_random_gear(0.6); _log("你在舊物堆中找到一些還能用的物品。")
						else: _lose_san(1, "陰影中的舊物"); if _check_end(): return},
					{"text":"聆聽聲音（聆聽）","check":"聆聽","result_text":"你聆聽陰影中的聲音。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["dream_heard_whisper"]=true; _log("你聽見木板後方傳來微弱的咒文聲。")
						else: _log("只有風聲。")},
					{"text":"退回參道","result_text":"你退回參道。","effect":func(): _log("陰影太濃，你決定先觀望。")}
				]},
				{"id":"sb_relic","title":"賽錢箱底的木牌","repeat_until":func(): return _has_item("shrine_relic_ema"), "text":"你將手伸入賽錢箱底層，在灰塵與舊木屑間摸到一塊巴掌大的古老木牌。邊角磨損圓滑，表面乾裂細紋，上面刻著幾乎快要看不清的古老神紋。","options":[
					{"text":"小心取出木牌（DEX）","check":"DEX","result_text":"你小心取出木牌。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_grant_gear("shrine_relic_ema")
							_log("[color=#f4d35e]你取得信物：積灰的賽錢箱木牌（信仰的錨點）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("木牌卡在箱底縫隙裡，你沒能取出。")},
					{"text":"翻找箱底（偵查）","check":"偵查","result_text":"你翻找箱底。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_grant_gear("shrine_relic_ema")
							_log("[color=#f4d35e]你取得信物：積灰的賽錢箱木牌（信仰的錨點）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_lose_hp(1, "木刺割傷")
							if _check_end(): return
							_log("你被木刺割傷，木牌仍在箱底。")},
					{"text":"先不拿","result_text":"你先不拿。","effect":func(): _log("你記下木牌的位置。")}
				]}
			]
		},
		"haiden": {
			"name":"拜殿", "floor":"幽林古社",
			"desc":"拜殿深陷濃稠陰影，堆滿來歷不明、積滿厚塵的詭異舊物。木造結構以令人不安的扭曲比例與後方正殿相連。",
			"lines": [{"text": "[b]拜殿[/b]\n拜殿木樑低垂，繩鈴靜止不動，空氣裡混著木香與塵土味。祭壇方向傳來讓人不敢直視的壓迫感。"}, {"text": "[b]拜殿[/b]\n地板縫隙卡著舊紙屑與灰，供桌附近像被人匆忙整理過。想理解這座古社發生了什麼，得先從拜殿查起。"}],
			"neighbors":["dark_forest_w","sacred_pool","honden","purification_basin"],
			"events":[
				{"id":"hd1","title":"塵封舊物","text":"舊物堆中有破面具、斷繩與褪色繪馬，散發陳年腐朽氣息。","options":[
					{"text":"翻找舊物（偵查）","check":"偵查","result_text":"你翻找舊物。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _maybe_grant_random_gear(0.7); _log("你找到一些仍可使用的物品。")
						else: _lose_san(1, "詭異舊物"); if _check_end(): return},
					{"text":"檢查繪馬（神祕學見聞）","check":"神祕學見聞","result_text":"你檢查繪馬。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: _heal_san(1, "祈願安神"); _log("繪馬背後寫著祈求神社平安的願文，你讀後心神稍定。")
						else: _log("字跡模糊，無法辨認。")},
					{"text":"不碰舊物","result_text":"你不碰舊物。","effect":func(): _log("你保持距離。")}
				]},
				{"id":"hd2","title":"傾斜梁柱","text":"拜殿梁柱傾斜，木頭發出不祥的嘎吱聲。","options":[
					{"text":"小心支撐觀察（STR）","check":"STR","result_text":"你支撐附近的木板。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _add_cash(rng.randi_range(10, 25), "梁柱縫隙中的舊錢"); _log("你穩住木板，在縫隙中找到一些舊錢。")
						else: _lose_hp(1, "落木擦傷"); if _check_end(): return},
					{"text":"快速通過（DEX）","check":"DEX","result_text":"你快速通過。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你安全通過危險區域。")
						else: _lose_hp(1, "落木擦傷"); if _check_end(): return},
					{"text":"繞遠路","result_text":"你繞遠路。","effect":func(): _advance_game_time(10, "繞過傾斜梁柱"); _log("你繞過危險區域。")}
				]},
				{"id":"hd3","title":"供桌暗格","text":"供桌下方有一道細縫，像是暗格。","options":[
					{"text":"打開暗格（鎖匠）","check":"鎖匠","result_text":"你嘗試打開暗格。","effect":func():
						var r=_check_with_companion("鎖匠")
						if r.success: _heal_hp(2, "供桌暗格醫療用品"); _add_cash(rng.randi_range(15, 45), "供桌暗格中的舊錢"); _log("暗格裡有一些醫療用品和舊錢，你簡單處理了傷口。")
						else: _log("暗格機關卡住了。")},
					{"text":"用力撬開（STR）","check":"STR","result_text":"你用力撬開。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _heal_hp(1, "暗格消毒用品"); _log("你撬開暗格，找到一些消毒用品，順手處理了傷口。")
						else: _lose_hp(1, "手指挫傷"); if _check_end(): return},
					{"text":"不動暗格","result_text":"你沒有動它。","effect":func(): _log("你留下暗格。")}
				]},
				{"id":"hd_relic","title":"陰影角落的御幣","repeat_until":func(): return _has_item("shrine_relic_gohei"), "text":"拜殿前方堆滿雜物的陰影角落裡，你在厚厚灰塵下看見一支舊御幣。木柄受潮發黑、粗糙乾澀，紙垂邊緣泛黃捲曲，卻仍維持著完整形狀。","options":[
					{"text":"小心取出御幣（偵查）","check":"偵查","result_text":"你撥開雜物取出御幣。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_grant_gear("shrine_relic_gohei")
							_log("[color=#f4d35e]你取得信物：泛黃的舊御幣（祓除之杖）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("雜物滑落，你一時沒能拿到御幣。")},
					{"text":"直接伸手拿取（DEX）","check":"DEX","result_text":"你伸手拿取御幣。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_grant_gear("shrine_relic_gohei")
							_log("[color=#f4d35e]你取得信物：泛黃的舊御幣（祓除之杖）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_lose_hp(1, "被雜物割傷")
							if _check_end(): return
							_log("你被雜物邊緣割傷，御幣仍在陰影角落裡。")},
					{"text":"先不拿","result_text":"你暫時不碰。","effect":func(): _log("你記下御幣的位置，準備稍後再取。")}
				]}
			]
		},
		"engawa": {
			"name":"緣側", "floor":"幽林古社",
			"desc":"神社外圍的木走廊在夜風中發出低沉呻吟，木板幾近脆化，踩上去彷彿隨時會塌落。",
			"lines": [{"text": "[b]緣側[/b]\n緣側木板在腳下發出細微呻吟，外頭庭院被陰影吞沒。這裡能看見屋內動靜，也容易被屋內的東西看見。"}, {"text": "[b]緣側[/b]\n欄杆邊緣有磨損與泥痕，像有人常在此停留。沿著緣側能通往不同房間，適合先聽聲辨位。"}],
			"neighbors":["doma","saisen_box","fallen_shrine"],
			"events":[
				{"id":"eg1","title":"脆化木板","text":"你腳下的木板發出危險的裂聲。","options":[
					{"text":"輕步通過（DEX）","check":"DEX","result_text":"你輕步通過。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你安全通過緣側。")
						else: _lose_hp(1, "木板裂傷"); if _check_end(): return},
					{"text":"抓住欄杆（STR）","check":"STR","result_text":"你抓住欄杆。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _log("欄杆撐住了你。")
						else: _lose_hp(1, "跌倒擦傷"); if _check_end(): return},
					{"text":"貼牆慢行","result_text":"你貼牆慢行。","effect":func(): _advance_game_time(10, "小心通過緣側"); _log("你慢慢通過緣側。")}
				]},
				{"id":"eg2","title":"走廊風聲","text":"夜風穿過緣側縫隙，聽起來像有人在呻吟。","options":[
					{"text":"聆聽風聲（聆聽）","check":"聆聽","result_text":"你聆聽風聲。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["dream_heard_whisper"]=true; _log("你分辨出風聲中混著模糊的咒文音節。")
						else: _lose_san(1, "詭異呻吟"); if _check_end(): return},
					{"text":"穩住心神（POW）","check":"POW","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你不受風聲影響。")
						else: _lose_san(1, "呻吟侵擾"); if _check_end(): return},
					{"text":"塞住耳朵前進","result_text":"你塞住耳朵。","effect":func(): _log("你減少了風聲的影響。")}
				]},
				{"id":"eg3","title":"走廊角落箱子","text":"緣側角落有個小木箱，被舊布蓋著。","options":[
					{"text":"掀開舊布（偵查）","check":"偵查","result_text":"你掀開舊布。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("lantern"); _log("你找到一盞舊燈籠，仍可使用。")
						else: _log("箱子裡只有灰塵。")},
					{"text":"檢查箱子底部（DEX）","check":"DEX","result_text":"你檢查箱子底部。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _add_cash(rng.randi_range(10, 35), "緣側箱子中的零錢"); _log("你在箱底找到一些零錢。")
						else: _log("沒有其他東西。")},
					{"text":"不碰","result_text":"你不碰箱子。","effect":func(): _log("你離開角落。")}
				]}
			]
		},
		"doma": {
			"name":"土間", "floor":"幽林古社",
			"desc":"潮濕陰冷的土間地面滲著水氣，牆角堆著腐朽農具與破陶罐，通往起居室的門扉緊閉。",
			"lines": [{"text": "[b]土間[/b]\n陰暗的土間地面潮濕，牆角堆著舊器物與灰塵。從這裡能通往屋內各處，空氣中有淡淡的腐木味。"}, {"text": "[b]土間[/b]\n腳步聲在土間特別清楚，一不小心就會驚動什麼。進屋前先確認周圍聲響與可疑物品比較安全。"}],
			"neighbors":["honden","dark_forest_e","engawa","storehouse"],
			"events":[
				{"id":"dm1","title":"腐朽農具","text":"牆角農具鏽蝕嚴重，其中一把看起來還能用。","options":[
					{"text":"拿取農具（STR）","check":"STR","result_text":"你拔起農具。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _add_cash(rng.randi_range(10, 25), "農具堆中的舊錢"); _log("你找到一根堅固的鐵撬，但它太重不便攜帶；你在旁邊找到一些舊錢。")
						else: _lose_hp(1, "鏽鐵割傷"); if _check_end(): return},
					{"text":"檢查工具堆（偵查）","check":"偵查","result_text":"你檢查工具堆。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(8, 20), "工具堆中的零錢"); _log("繩索大多腐爛，但你在工具堆中找到一些零錢。")
						else: _log("大多數工具都爛了。")},
					{"text":"不碰","result_text":"你不碰農具。","effect":func(): _log("你避開鏽蝕農具。")}
				]},
				{"id":"dm2","title":"破陶罐","text":"破陶罐裡有乾燥草藥味，似乎有人曾在此調配東西。","options":[
					{"text":"辨識草藥（自然學）","check":"自然學","result_text":"你辨識草藥。","effect":func():
						var r=_check_with_companion("自然學")
						if r.success: _heal_hp(1, "草藥處理"); _log("你辨認出可用的草藥，簡單處理了傷口。")
						else: _log("你不敢亂用這些草藥。")},
					{"text":"翻找陶罐（偵查）","check":"偵查","result_text":"你翻找陶罐。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(5, 15), "陶罐中的零錢"); _log("你在陶罐裡找到一些零錢。")
						else: _log("只有碎陶片。")},
					{"text":"離開","result_text":"你離開。","effect":func(): _log("你不再翻找。")}
				]},
				{"id":"dm3","title":"緊閉門扉","text":"通往起居室的門扉緊閉，門縫透出陰冷氣息。","options":[
					{"text":"聆聽門後（聆聽）","check":"聆聽","result_text":"你聆聽門後。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: investigator["dream_heard_whisper"]=true; _log("門後傳來低語，像是在念誦咒文。")
						else: _lose_san(1, "門後低語"); if _check_end(): return},
					{"text":"檢查門鎖（鎖匠）","check":"鎖匠","result_text":"你檢查門鎖。","effect":func():
						var r=_check_with_companion("鎖匠")
						if r.success: _log("門鎖老舊但沒上鎖，只是卡住了。")
						else: _log("你看不出門鎖狀況。")},
					{"text":"先不進去","result_text":"你先不進去。","effect":func(): _log("你決定稍後再說。")}
				]},
				{"id":"dm_relic","title":"木架上的素燒酒盞","repeat_until":func(): return _has_item("shrine_relic_sake_cup"), "text":"土間廚房區域的木架上，一個樸素的紅陶小酒杯靜靜擺著。杯沿缺了一個小角，陶土表面佈滿歲月留下的細小裂紋與乾涸酒漬。","options":[
					{"text":"小心拿下酒盞（DEX）","check":"DEX","result_text":"你小心拿下酒盞。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_grant_gear("shrine_relic_sake_cup")
							_log("[color=#f4d35e]你取得信物：缺口的素燒酒盞（宴會的餘溫）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("酒盞滑了一下，你趕緊扶住，暫時沒能安全取下。")},
					{"text":"檢查木架後取下（偵查）","check":"偵查","result_text":"你檢查木架後取下酒盞。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_grant_gear("shrine_relic_sake_cup")
							_log("[color=#f4d35e]你取得信物：缺口的素燒酒盞（宴會的餘溫）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_lose_hp(1, "被木架碎片刮傷")
							if _check_end(): return
							_log("木架碎片刮傷了你，酒盞仍在架上。")},
					{"text":"先不拿","result_text":"你先不拿。","effect":func(): _log("你記下酒盞的位置。")}
				]}
			]
		},
		"storehouse": {
			"name":"倉庫", "floor":"幽林古社",
			"desc":"土間旁的舊倉庫門板半掩，裡頭堆著蒙塵木箱、破舊工具與散落的麻繩。潮濕空氣中混著木頭腐朽與鐵鏽的氣味。",
			"lines": [{"text": "[b]儲藏室[/b]\n狹小儲藏室堆滿蒙塵箱子、舊工具與破布。鐵味與霉味混在一起，像很久沒人正式整理過。"}, {"text": "[b]儲藏室[/b]\n箱縫與架子後方容易藏東西，也容易藏危險。翻找時得留意是否有被動過手腳的痕跡。"}],
			"neighbors":["living_quarters","doma"],
			"events":[
				{"id":"sh1","title":"蒙塵木箱","text":"倉庫角落堆著幾個蒙塵木箱，其中一個箱蓋半開，裡面似乎有可用物資。","options":[
					{"text":"撬開木箱（STR）","check":"STR","result_text":"你試著撬開木箱。","effect":func():
						var r=_check_with_companion("STR")
						if r.success:
							_add_cash(rng.randi_range(12, 30), "木箱中的舊錢")
							_log("你撬開木箱，找到一些舊錢和雜物。")
						else:
							_lose_hp(1, "木箱碎片割傷")
							if _check_end(): return
							_log("木箱碎裂，你被碎片割傷，但沒能拿到東西。")},
					{"text":"仔細翻找（偵查）","check":"偵查","result_text":"你仔細翻找木箱。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_add_cash(rng.randi_range(15, 35), "木箱底層的舊錢")
							_log("你在木箱底層找到一些舊錢和保存尚好的雜物。")
						else:
							_add_cash(rng.randi_range(10, 30), "倉庫木箱中的零錢")
							_log("你沒找到工具，但翻出一些零錢。")},
					{"text":"先不翻","result_text":"你先不翻動木箱。","effect":func(): _log("你決定先觀察倉庫其他地方。")}
				]},
				{"id":"sh2","title":"傾倒工具架","text":"牆邊的工具架傾倒在地，鏽蝕農具與木柄散落一片，下面似乎壓著什麼東西。","options":[
					{"text":"搬開工具架（STR）","check":"STR","result_text":"你搬開工具架。","effect":func():
						var r=_check_with_companion("STR")
						if r.success:
							_add_cash(rng.randi_range(12, 30), "工具架下的舊錢")
							_log("你搬開工具架，找到一個小錢袋。")
						else:
							_lose_hp(1, "搬動時拉傷")
							if _check_end(): return
							_log("工具架太重，你沒能搬動。")},
					{"text":"從縫隙伸手取物（DEX）","check":"DEX","result_text":"你從縫隙伸手取物。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_heal_hp(2, "縫隙中的急救物資")
							_log("你從縫隙中勾出一些急救物資，簡單處理了傷口。")
						else:
							_log("縫隙太窄，你什麼也拿不到。")},
					{"text":"離開工具架","result_text":"你離開工具架。","effect":func(): _log("你不想在倒塌工具架上冒險。")}
				]},
				{"id":"sh3","title":"舊麻袋堆","text":"倉庫深處堆著幾個舊麻袋，袋口鬆開，散出乾草與灰塵的氣味。","options":[
					{"text":"檢查麻袋內容（偵查）","check":"偵查","result_text":"你檢查麻袋內容。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_heal_hp(1, "麻袋中的藥布")
							_add_cash(rng.randi_range(15, 40), "倉庫麻袋中的舊錢")
							_log("你在麻袋裡找到一些藥布和舊錢，順手包紮了傷口。")
						else:
							_log("麻袋裡大多是腐爛乾草。")},
					{"text":"小心翻開麻袋（DEX）","check":"DEX","result_text":"你小心翻開麻袋。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_maybe_grant_random_gear(0.5)
							_log("你小心翻開麻袋，找到一些還能用的物資。")
						else:
							_lose_san(1, "麻袋中的腐臭驚嚇")
							if _check_end(): return
							_log("麻袋裡竄出的腐臭氣味讓你一陣反胃。")},
					{"text":"不碰麻袋","result_text":"你不碰麻袋。","effect":func(): _log("你離開麻袋堆。")}
				]}
			]
		},
		"living_quarters": {
			"name":"起居室", "floor":"幽林古社",
			"desc":"門扉後的起居室潮濕陰冷，榻榻米腐爛。空氣中彷彿藏著不可名狀的低語。",
			"lines": [{"text": "[b]居住區[/b]\n起居空間陰冷凌亂，榻榻米邊緣磨損，生活痕跡卻突然中斷。空氣裡殘留像是香灰與舊布的氣味。"}, {"text": "[b]居住區[/b]\n桌角與地面有翻找過的痕跡，像有人匆忙離開。這裡可能留下日常線索，也可能藏著不想被看到的東西。"}],
			"neighbors":["old_cherry_tree","honden","sacred_pool","storehouse"],
			"events":[
				{"id":"lq3","title":"角落藥箱","text":"角落有個破舊藥箱，裡面似乎還有東西。","options":[
					{"text":"檢查藥箱（偵查）","check":"偵查","result_text":"你檢查藥箱。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _heal_hp(2, "藥箱急救物資"); _log("你找到一些還能用的急救物資，簡單處理了傷口。")
						else: _heal_hp(1, "簡易包紮"); _log("你只找到一些簡易包紮用品。")},
					{"text":"小心取用（DEX）","check":"DEX","result_text":"你小心取用。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _heal_hp(1, "消毒處理"); _log("你找到一些消毒用品，順手處理了傷口。")
						else: _log("藥瓶破裂，內容物流失。")},
					{"text":"不碰","result_text":"你不碰藥箱。","effect":func(): _log("你離開藥箱。")}
				]},
				{"id":"lq_relic","title":"蒙塵銅鏡旁的蝴蝶結","repeat_until":func(): return _has_item("shrine_relic_ribbon"), "text":"起居室深處，一面蒙塵的舊銅鏡旁擺著一枚褪色蝴蝶結。紅白布料褪成暗紅與灰白，布面有些許蟲蛀小洞與抽絲，但摺痕依然整齊。","options":[
					{"text":"輕輕拿起蝴蝶結（DEX）","check":"DEX","result_text":"你輕輕拿起蝴蝶結。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_grant_gear("shrine_relic_ribbon")
							_log("[color=#f4d35e]你取得信物：褪色蝴蝶結（巫女的記憶）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("蝴蝶結布料太脆弱，你沒能順利拿起。")},
					{"text":"先清理灰塵再取（偵查）","check":"偵查","result_text":"你先清理灰塵再取。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_grant_gear("shrine_relic_ribbon")
							_log("[color=#f4d35e]你取得信物：褪色蝴蝶結（巫女的記憶）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_lose_san(1, "銅鏡中的殘影")
							if _check_end(): return
							_log("你在銅鏡中瞥見殘影，心神一晃，蝴蝶結仍在原處。")},
					{"text":"先不拿","result_text":"你先不拿。","effect":func(): _log("你記下蝴蝶結的位置。")}
				]}
			]
		},
		"honden": {
			"name":"本殿", "floor":"幽林古社",
			"desc":"本殿與拜殿以令人不安的扭曲比例相連，門內漆黑，空氣沉重得像有東西壓在胸口。神龕前殘留著儀式痕跡。",
			"lines": [{"text": "[b]本殿[/b]\n本殿前的空氣沉得發冷，繩結與符紙殘跡昭示著曾經的封印。門內深處像有什麼在等待被觸碰。"}, {"text": "[b]本殿[/b]\n供奉痕跡與破損符痕交錯在一起，顯示這裡是古社的核心。靠近前最好先確認線索是否齊全。"}],
			"neighbors":["haiden","doma","saisen_box","living_quarters"],
			"events":[
				{"id":"hn1","title":"神龕殘跡","text":"神龕前有燒過的符紙與乾涸蠟痕，像是有人在此進行儀式。","options":[
					{"text":"調查儀式痕跡（偵查）","check":"偵查","result_text":"你調查儀式痕跡。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(10, 25), "神龕供品殘留的零錢"); _log("你找到儀式殘頁，記載了神社曾用來守護邊界的儀式痕跡，旁邊還有一些零錢。")
						else: _log("痕跡太亂，你看不出完整儀式。")},
					{"text":"解讀符文（神祕學見聞）","check":"神祕學見聞","result_text":"你解讀符文。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: _heal_san(1, "心神安定"); _log("你理解了部分符文，心神反而穩定下來。")
						else: _lose_san(1, "符文衝擊"); if _check_end(): return},
					{"text":"後退","result_text":"你後退。","effect":func(): _log("你沒有靠近神龕。")}
				]},
				{"id":"hn3","title":"本殿深處回聲","text":"本殿深處傳來回聲，像有人在模仿你的呼吸。","options":[
					{"text":"穩住心神（POW）","check":"POW","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你沒有被回聲動搖。")
						else: _lose_san(1, "詭異回聲"); if _check_end(): return},
					{"text":"用光照向深處（偵查）","check":"偵查","result_text":"你照向深處。","effect":func():
						if not _has_light_source():
							_lose_san(1, "黑暗回聲")
							if _check_end(): return
							_log("[color=#f4a261]沒有照明，黑暗中的回聲更逼近你。[/color]")
							return
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(8, 20), "本殿角落的散錢"); _log("你只看到空蕩木牆，角落裡有一些散落的零錢。")
						else: _log("深處什麼也沒有。")},
					{"text":"離開本殿","result_text":"你離開本殿。","effect":func(): _log("你不想久留。")}
				]}
			]
		},
		"sacred_pool": {
			"name":"古池", "floor":"幽林古社",
			"desc":"神社後方的深邃古池表面死寂如黑曜石，霧氣瀰漫，深處卻似乎有未知之物正無聲窺視著水面。",
			"lines": [{"text": "[b]神池[/b]\n幽暗池水幾乎不動，水面倒映著扭曲樹影。池邊濕滑，水下隱約可見沉沒的輪廓。"}, {"text": "[b]神池[/b]\n池水冰冷，帶著泥土與鐵鏽般的氣味。若有東西被丟進水裡，可能還留在看不清的深處。"}],
			"neighbors":["living_quarters","haiden"],
			"events":[
				{"id":"sp1","title":"黑曜石水面","text":"池面如鏡，卻映不出天空，只映出一片漆黑。","options":[
					{"text":"凝視水面（POW）","check":"POW","result_text":"你凝視水面。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _heal_san(1, "洞見"); _log("你在倒影中看到鳥居與神社的輪廓，隱約感覺神社信物與這場夢境息息相關。")
						else: _lose_san(1, "池中倒影"); if _check_end(): return},
					{"text":"丟石試探（偵查）","check":"偵查","result_text":"你丟石試探。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _log("石頭沉入水中，沒有回聲，池深異常。")
						else: _lose_san(1, "水下異響"); if _check_end(): return},
					{"text":"遠離池邊","result_text":"你遠離池邊。","effect":func(): _log("你不信任那潭水。")}
				]},
				{"id":"sp2","title":"池邊遺物","text":"池邊泥土裡半埋著一個防水布包。","options":[
					{"text":"拉出布包（STR）","check":"STR","result_text":"你拉出布包。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _grant_gear("magnifying_glass"); _log("布包裡有一個放大鏡和一些筆記殘頁。")
						else: _lose_hp(1, "泥濘滑倒"); if _check_end(): return},
					{"text":"小心挖出（DEX）","check":"DEX","result_text":"你小心挖出。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _maybe_grant_random_gear(0.5); _add_cash(rng.randi_range(10, 30), "池邊布包中的現金"); _log("你挖出布包，裡面有物品和現金。")
						else: _log("布包滑入池中。")},
					{"text":"不碰","result_text":"你不碰布包。","effect":func(): _log("你離開池邊。")}
				]},
				{"id":"sp3","title":"水下窺視","text":"你感覺水下有視線盯著你，池面浮起細小氣泡。","options":[
					{"text":"對視（POW）","check":"POW","result_text":"你對視水下。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _heal_san(1, "心神安定"); _log("你撐住了那道視線，反而感到一絲清明。")
						else: _lose_san(rng.randi_range(1,2), "水下窺視"); if _check_end(): return},
					{"text":"迅速後退（DEX）","check":"DEX","result_text":"你迅速後退。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你及時後退，水面恢復平靜。")
						else: _lose_san(1, "驚慌後退"); if _check_end(): return},
					{"text":"轉身離開","result_text":"你轉身離開。","effect":func(): _log("你不想知道水下是什麼。")}
				]},
				{"id":"sp_relic","title":"古池底的陰陽玉","repeat_until":func(): return _has_item("shrine_relic_yin_yang_orb"), "text":"古池死寂的黑水深處，隱約透出一抹黯淡的紅白光澤。那是一枚失去光澤的陰陽玉，覆蓋著水垢與泥沙，表面還有一道細微裂痕。","options":[
					{"text":"潛入取回（DEX）","check":"DEX","result_text":"你伸手潛入池中取回陰陽玉。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success:
							_grant_gear("shrine_relic_yin_yang_orb")
							_lose_san(1, "古池深處的窺視")
							if _check_end(): return
							_log("[color=#f4d35e]你取得信物：失去光澤的陰陽玉（鎮社之寶）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_lose_hp(1, "池水冰冷侵蝕")
							_lose_san(1, "古池深處的觸感")
							if _check_end(): return
							_log("你碰到了陰陽玉，但池水冰冷刺骨，你被迫縮手。")},
					{"text":"用工具勾取（偵查）","check":"偵查","result_text":"你嘗試用工具勾取陰陽玉。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_grant_gear("shrine_relic_yin_yang_orb")
							_log("[color=#f4d35e]你取得信物：失去光澤的陰陽玉（鎮社之寶）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("池底泥沙翻攪，陰陽玉又滑回更深處。")},
					{"text":"先不取","result_text":"你先不取。","effect":func(): _log("你記下陰陽玉的位置。")}
				]}
			]
		},
		"dark_forest_n": {
			"name":"幽林北徑", "floor":"幽林古社",
			"desc":"神社北側的密林終年不見天日，霧氣瀰漫，樹幹像畸形觸手般交纏。",
			"lines": [{"text": "[b]北側暗林[/b]\n北側林木密得幾乎不透光，枝葉交疊成牆。每走幾步，腳下落葉聲都像被放大。"}, {"text": "[b]北側暗林[/b]\n風從樹縫穿過，帶來潮濕泥土味。這裡視線差，適合躲藏，也容易迷失方向。"}],
			"neighbors":["old_cherry_tree"],
			"events":[
				{"id":"dn2","title":"樹根陷阱","text":"地面被枯葉覆蓋，下面似乎有坑洞。","options":[
					{"text":"小心跨過（DEX）","check":"DEX","result_text":"你小心跨過。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你安全跨過坑洞。")
						else: _lose_hp(1, "跌入坑洞"); if _check_end(): return},
					{"text":"用樹枝探路（偵查）","check":"偵查","result_text":"你用樹枝探路。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(12, 30), "坑洞旁遺落的零錢"); _log("你探到坑洞旁有一個小布包，裡面有些零錢。")
						else: _log("你探到坑洞，但沒發現其他東西。")},
					{"text":"繞開","result_text":"你繞開。","effect":func(): _log("你繞過枯葉區。")}
				]},
				{"id":"dn3","title":"霧中影子","text":"霧中有個人影一閃而過，似乎穿著神社巫女的衣服。","options":[
					{"text":"追上去（DEX）","check":"DEX","result_text":"你追上去。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _heal_san(1, "心神安定"); _log("你追到一棵樹前，人影消失，但你感到一絲安慰。")
						else: _lose_san(1, "追逐幻影"); if _check_end(): return},
					{"text":"出聲詢問（交涉：話術/心理學/外貌/信用評級）","check":"話術","result_text":"你出聲詢問。","effect":func():
						var r=_best_social_check_with_companion()
						if r.success: investigator["dream_heard_whisper"]=true; _log("霧中傳來微弱回應：「……御札……本殿……」")
						else: _log("沒有回應。")},
					{"text":"不追","result_text":"你不追。","effect":func(): _log("你不相信霧中的影子。")}
				]},
				{"id":"dn_relic","title":"雷擊枯樹下的神主牌","repeat_until":func(): return _has_item("shrine_relic_spirit_tablet"), "text":"幽邃密林深處，一棵曾遭雷擊的枯樹根部半埋著一塊無名的焦黑神主牌。表面留有燒灼痕跡與天然木紋，沉甸甸地散發淡淡焦木香。","options":[
					{"text":"挖出神主牌（STR）","check":"STR","result_text":"你挖出神主牌。","effect":func():
						var r=_check_with_companion("STR")
						if r.success:
							_grant_gear("shrine_relic_spirit_tablet")
							_log("[color=#f4d35e]你取得信物：無名的焦黑神主牌（遺忘的信仰）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_lose_hp(1, "枯根刮傷")
							if _check_end(): return
							_log("枯根卡住神主牌，你沒能取出。")},
					{"text":"小心清理後取出（偵查）","check":"偵查","result_text":"你清理後取出神主牌。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success:
							_grant_gear("shrine_relic_spirit_tablet")
							_log("[color=#f4d35e]你取得信物：無名的焦黑神主牌（遺忘的信仰）。[/color] %s" % _ancient_shrine_relic_progress_text())
						else:
							_log("泥土與枯根纏得太緊，你暫時取不出來。")},
					{"text":"先不拿","result_text":"你先不拿。","effect":func(): _log("你記下神主牌的位置。")}
				]}
			]
		},
		"dark_forest_e": {
			"name":"幽林東徑", "floor":"幽林古社",
			"desc":"東側密林潮濕陰暗，樹枝低垂，霧氣中偶爾傳來木板斷裂般的聲響。",
			"lines": [{"text": "[b]東側暗林[/b]\n東側樹林陰暗潮濕，地面有斷枝與被踩過的痕跡。遠處偶爾傳來不明聲響，讓人難以判斷距離。"}, {"text": "[b]東側暗林[/b]\n林間空氣悶重，腐葉下可能藏著小路或遺落物。前進時要留意腳邊與樹後。"}],
			"neighbors":["doma"],
			"events":[
				{"id":"de1","title":"低垂枝條","text":"濕滑枝條纏住你的肩膀，像是不想讓你離開。","options":[
					{"text":"掙脫枝條（STR）","check":"STR","result_text":"你掙脫枝條。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _log("你掙脫了枝條。")
						else: _lose_hp(1, "枝條刮傷"); if _check_end(): return},
					{"text":"小心解開（DEX）","check":"DEX","result_text":"你小心解開。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _add_cash(rng.randi_range(10, 25), "纏繞枝條下的零錢"); _log("你解開枝條，順手撿到一些散落的零錢。")
						else: _lose_hp(1, "枝條刮傷"); if _check_end(): return},
					{"text":"後退繞路","result_text":"你後退繞路。","effect":func(): _advance_game_time(10, "繞路"); _log("你繞開了枝條。")}
				]},
				{"id":"de2","title":"樹下石堆","text":"樹下有一堆被刻上符號的石頭。","options":[
					{"text":"檢查符號（神祕學見聞）","check":"神祕學見聞","result_text":"你檢查符號。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: _log("符號是封印的一部分，證明神社曾被用來鎮壓某物。")
						else: _lose_san(1, "符號衝擊"); if _check_end(): return},
					{"text":"翻動石堆（偵查）","check":"偵查","result_text":"你翻動石堆。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(15, 35), "石堆下的舊硬幣"); _log("你在石堆下找到幾枚舊硬幣。")
						else: _log("石堆下只有泥土。")},
					{"text":"不碰","result_text":"你不碰石堆。","effect":func(): _log("你離開石堆。")}
				]},
				{"id":"de3","title":"遠處鈴聲","text":"密林深處傳來鈴聲，忽近忽遠。","options":[
					{"text":"追蹤聲音（聆聽）","check":"聆聽","result_text":"你追蹤聲音。","effect":func():
						var r=_check_with_companion("聆聽")
						if r.success: _heal_san(1, "心神安定"); _log("你聽出鈴聲來自神社方向，心裡稍微安定。")
						else: _lose_san(1, "迷惑鈴聲"); if _check_end(): return},
					{"text":"穩住心神（POW）","check":"POW","result_text":"你穩住心神。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _log("你不被鈴聲迷惑。")
						else: _lose_san(1, "鈴聲侵擾"); if _check_end(): return},
					{"text":"捂住耳朵","result_text":"你捂住耳朵。","effect":func(): _log("鈴聲變得模糊。")}
				]}
			]
		},
		"dark_forest_w": {
			"name":"幽林西徑", "floor":"幽林古社",
			"desc":"西側密林更為陰暗，地面濕軟，遠處傳來不明生物的拖行聲。",
			"lines": [{"text": "[b]西側暗林[/b]\n西側林地更荒僻，地勢起伏，枝幹像要攔住去路。安靜得過頭，反而讓人不敢放鬆。"}, {"text": "[b]西側暗林[/b]\n泥地上偶有不清楚的痕跡，被落葉半掩。若要繞路或找失落物，這裡得慢慢搜。"}],
			"neighbors":["haiden"],
			"events":[
				{"id":"dw1","title":"拖行聲","text":"濕軟地面傳來拖行聲，像是有東西在霧中移動。","options":[
					{"text":"躲藏（潛行）","check":"潛行","result_text":"你躲進樹後。","effect":func():
						var r=_check_with_companion("潛行")
						if r.success: _log("你屏息躲過，那聲音漸漸遠去。")
						else: _lose_san(1, "被異物掠過"); if _check_end(): return},
					{"text":"準備防身（DEX）","check":"DEX","result_text":"你準備防身。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _log("你擺好姿勢，但聲音最終沒有靠近。")
						else: _lose_hp(1, "慌亂擦傷"); if _check_end(): return},
					{"text":"退回樹下","result_text":"你退回樹下。","effect":func(): _log("你回到枯櫻樹附近。")}
				]},
				{"id":"dw2","title":"濕地遺包","text":"濕軟泥地裡有個半陷的遺包。","options":[
					{"text":"拉起遺包（STR）","check":"STR","result_text":"你拉起遺包。","effect":func():
						var r=_check_with_companion("STR")
						if r.success: _maybe_grant_random_gear(0.6); _log("你拉起遺包，裡面有可用物品。")
						else: _log("遺包陷得太深，拉不起來。")},
					{"text":"檢查周圍（偵查）","check":"偵查","result_text":"你檢查周圍。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _add_cash(rng.randi_range(10, 25), "遺包旁的零錢"); _log("你在遺包旁找到一些零錢。")
						else: _log("周圍只有泥濘。")},
					{"text":"不碰","result_text":"你不碰遺包。","effect":func(): _log("你不想陷進泥裡。")}
				]},
				{"id":"dw3","title":"霧中結界邊緣","text":"你走到森林邊緣，再次感受到那股無形阻力。","options":[
					{"text":"觸摸結界（POW）","check":"POW","result_text":"你觸摸結界。","effect":func():
						investigator["dream_found_barrier"] = true
						var r=_check_with_companion("POW")
						if r.success: _log("你確認結界包圍整座森林，必須從內部破除。")
						else: _lose_san(1, "結界反衝"); if _check_end(): return},
					{"text":"尋找裂縫（偵查）","check":"偵查","result_text":"你尋找裂縫。","effect":func():
						investigator["dream_found_barrier"] = true
						var r=_check_with_companion("偵查")
						if r.success: _log("沒有裂縫，但你發現結界能量流向鳥居方向。")
						else: _log("你找不到任何裂縫。")},
					{"text":"放棄離開","result_text":"你放棄離開。","effect":func(): investigator["dream_found_barrier"] = true; _log("你接受暫時無法離開的事實。")}
				]}
			]
		},
		"fallen_shrine": {
			"name":"崩塌小祠", "floor":"幽林古社",
			"desc":"森林邊緣有一座崩塌的小祠，屋頂塌陷，供台碎裂，周圍散落著破舊御札。",
			"lines": [{"text": "[b]倒塌小社[/b]\n小社屋頂塌陷，石台傾斜，破舊注連繩垂在一旁。這裡像被遺棄已久，卻仍殘留祭祀的氣息。"}, {"text": "[b]倒塌小社[/b]\n碎石與木片散落四周，縫隙裡可能卡著被遺忘的物件。靠近前先看清腳下，別驚動藏在廢墟裡的東西。"}],
			"neighbors":["engawa","shrine_approach"],
			"events":[
				{"id":"fs1","title":"破舊御札","text":"小祠周圍散落許多破舊御札，有些字跡仍可辨認。","options":[
					{"text":"收集御札（偵查）","check":"偵查","result_text":"你收集御札。","effect":func():
						var r=_check_with_companion("偵查")
						if r.success: _heal_san(1, "整理御札"); _log("你整理出幾張可辨認的御札片段，從中辨認出神社祭祀的線索，心神稍微安定。")
						else: _log("御札大多腐爛，無法辨認。")},
					{"text":"解讀御札（神祕學見聞）","check":"神祕學見聞","result_text":"你解讀御札。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: _heal_san(1, "理解御札"); _log("你解讀出御札是用來守護神社邊界的祈願片段。")
						else: _lose_san(1, "御札殘念"); if _check_end(): return},
					{"text":"不碰御札","result_text":"你不碰御札。","effect":func(): _log("你不敢碰那些御札。")}
				]},
				{"id":"fs2","title":"供台暗處","text":"崩塌供台下有暗處，似乎藏著小盒。","options":[
					{"text":"伸手取盒（DEX）","check":"DEX","result_text":"你伸手取盒。","effect":func():
						var r=_check_with_companion("DEX")
						if r.success: _add_cash(rng.randi_range(20, 40), "小祠供台下的零錢"); _log("你取出小盒，裡面有一些零錢和舊幣。")
						else: _lose_hp(1, "木刺割傷"); if _check_end(): return},
					{"text":"先照明（偵查）","check":"偵查","result_text":"你先照明查看。","effect":func():
						if not _has_light_source():
							_log("[color=#f4a261]沒有照明，你看不清暗處。[/color]")
							return
						var r=_check_with_companion("偵查")
						if r.success: _grant_gear("adrenaline"); _log("你在暗處找到一支腎上腺素針劑。")
						else: _log("暗處只有碎木。")},
					{"text":"離開","result_text":"你離開小祠。","effect":func(): _log("你沒有再翻找。")}
				]},
				{"id":"fs3","title":"祠前祈禱痕跡","text":"小祠前地面有跪拜痕跡，泥土中埋著一枚護身符。","options":[
					{"text":"拾起護身符（POW）","check":"POW","result_text":"你拾起護身符。","effect":func():
						var r=_check_with_companion("POW")
						if r.success: _heal_san(1, "心神安定"); _log("護身符讓你感到一絲安定，你也察覺它曾用於神社的守護儀式。")
						else: _lose_san(1, "護身符殘念"); if _check_end(): return},
					{"text":"檢查護身符（神祕學見聞）","check":"神祕學見聞","result_text":"你檢查護身符。","effect":func():
						var r=_check_with_companion("神祕學見聞")
						if r.success: _add_cash(rng.randi_range(8, 20), "護身符旁的舊錢"); _log("護身符背面刻著古老祈文，你還在旁邊找到一些零錢。")
						else: _log("你看不懂符文。")},
					{"text":"不拿","result_text":"你沒有拿護身符。","effect":func(): _log("你把護身符留在原地。")}
				]}
			]
		}
	}

func _get_monster(monster_id: String) -> Dictionary:
	for m in MONSTER_DATABASE:
		if str(m.get("id","")) == monster_id:
			return m
	return {}

func _event_ghoul_encounter() -> void:
	var m := _get_monster("grave_ghoul")
	var mname := str(m.get("name", "未知生物"))
	_log("[b]墓穴遭遇：%s[/b]\n%s\n\n你在潮濕走廊盡頭聽見抓刮聲，一個蒼白身影從陰影中抬起頭。" % [mname, str(m.get("desc",""))])
	# SAN loss on sight (simplified 0/1d6)
	var san_roll := _roll_d100()
	var san_loss := 0 if san_roll <= int(investigator.get("san", 50)) else rng.randi_range(1, 6)
	if san_loss > 0:
		_lose_san(san_loss, "直視%s的駭人姿態" % mname)
	else:
		_log("你強迫自己冷靜，成功穩住心神（SAN 未損失）。")
	if _check_end():
		return
	_clear_choices()
	_add_choice("準備迎戰", func():
		_start_combat("grave_ghoul", "%s發出低吼，向你逼近！" % mname, true, true)
	)
	_add_choice("嘗試先發制人（潛行）", func():
		var r := _check_with_companion("潛行")
		if r.success:
			_log("你搶得先機，對%s造成突襲傷害！" % mname)
			_start_combat("grave_ghoul", "突襲成功，你率先出手！", true, true, false)
			combat_state["hp"] = maxi(1, int(combat_state.get("hp",0)) - rng.randi_range(2,5))
			_combat_sync_top_level_to_enemy()
			_log("[color=#90be6d]突襲傷害已計入，%s 剩餘 HP %d/%d。[/color]" % [mname, int(combat_state.get("hp",0)), int(combat_state.get("max_hp",0))])
			_combat_round()
		else:
			_log("你試圖偷襲，但被%s察覺！" % mname)
			_start_combat("grave_ghoul", "%s被激怒，率先撲來！" % mname, true, true)
	)
	_add_choice("嘗試躲過牠離開（DEX）", func():
		var r := _check_with_companion("DEX")
		if r.success:
			_log("你趁%s尚未完全鎖定你時，迅速撤離走廊。" % mname)
			_next_event()
		else:
			_log("你轉身逃跑，但%s擋住了去路！" % mname)
			_start_combat("grave_ghoul", "%s攔截了你的退路！" % mname, true, true)
	)

func _event_escape() -> void:
	_log("[b]後門出口[/b]\n你找到通往屋外的後門。暴雨與濃霧就在門外，但門鎖與門栓卡住了。")
	_clear_choices()
	var has_key := bool(investigator.get("has_key", false))
	var knows_backdoor := bool(investigator.get("knows_backdoor", false))
	_add_choice("用鑰匙開鎖" + ("（已取得）" if has_key else "（未取得）"), func():
		if not has_key:
			_log("你沒有鑰匙，只能嘗試其他方法。")
			_event_escape() # show again
			return
		_log("鑰匙轉動，門鎖發出喀嚓聲。你推開後門。")
		_end_game(true, "你衝入雨霧之中，舊屋的低語被風雨吞沒。你活著離開了。[b]結局：安全逃離[/b]")
	, not has_key)
	_add_choice("用力量破門（STR）", func():
		var bonus := 10 if knows_backdoor else 0
		var r := _check("STR", bonus)
		if r.success:
			_end_game(true, "你用盡全力撞開後門，跌入泥濘的院子。你成功逃離了舊屋。[b]結局：安全逃離[/b]")
		else:
			_lose_hp(2, "你撞門失敗，肩膀受傷")
			if _check_end(): return
			_log("門還沒開，你必須再試一次。")
			_event_escape()
	)
	_add_choice("冷靜檢查門栓機關（偵查/急救思路改為偵查）", func():
		var r := _check("偵查")
		if r.success:
			_end_game(true, "你找到卡住的門栓並解除它。門緩緩打開，你安全逃離。[b]結局：安全逃離[/b]")
		else:
			_lose_san(1, "身後傳來腳步聲，你感到時間不多了")
			if _check_end(): return
			_event_escape()
	)

func _end_game(win: bool, text: String, fate: String = "") -> void:
	escaped = win
	_clear_choices()
	_log(text)
	if win:
		_clear_unused_scenario_key_items()
		_enter_interlude()
		return
	phase = Phase.END
	if fate == "dead":
		_record_investigator_fate("dead", text)
		_unlock_achievement("first_character_death", "角色死亡")
		_log("[color=#f4a261]角色資料已移入墓地（僅供瀏覽）。[/color]")
	elif fate == "insane":
		_record_investigator_fate("insane", text)
		_log("[color=#f4a261]角色資料已移入精神療養院（僅供瀏覽）。[/color]")
	else:
		# 其他失敗結局：保留原測試模式行為（不刪除角色檔）
		# _delete_current_investigator_save()
		_log("[color=#f4a261]（測試模式）本次結局不刪除角色檔。[/color]")
	_update_status()
	_show_title()
