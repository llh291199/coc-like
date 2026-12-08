# 暗巷低語：求真者之藥（whispers_fogport_drug）任務線設計文件

> **專案路徑**：`D:\godot test\克蘇魯測試`  
> **主要程式**：`scripts/main.gd`（劇本實作與事件邏輯）  
> **既有敘事草案**：`docs/whispers_fogport_drug_narrative_draft.md`（本文件為任務線/流程設計補充與盤點）  
> **本文件定位**：以「可執行的任務線結構」整理主線/支線階段、觸發、旗標/道具、分支與缺口；不直接修改 `main.gd`。

---

## 1. 總覽（與現行實作對齊）

### 1.1 基本資料
- **劇本 ID**：`whispers_fogport_drug`
- **地圖名稱（house map title）**：夜梟鎮（`_house_map_title()`）
- **逃離/收束據點（`_house_map_escape_landmark()`）**：`fogport_hospital`（到達醫院可觸發結束/收束流程，見 `_house_try_escape` 相關行為；WF 分支於滿月/儀式狀態有額外處理）
- **開場場景初始化**：`_init_whispers_fogport_drug_map()`（40 個地標、滿月 5 天、伊娜 48 小時照護計時等）
- **委託人**：艾琳·卡特（Dr. Evelyn Carter），`fogport_hospital`（`wf_h1`）

### 1.2 核心目標（主線）
1. 接受委託（`wf_quest_accepted`），調查「蒼白之露／白淚」與求真者。
2. 取得蒼白之露原液樣本（`wf_sample_obtained` / `investigator.wf_has_pale_dew_sample`，由 `_wf_mark_sample()` 設定）。
3. 交付樣本給艾琳研製中和劑（`wf_antidote_ready`，`_wf_try_make_antidote()`；需有樣本且艾琳未標記死亡）。
4. 救出伊娜·萊恩並處理其安置／同行／照護（`wf_ina_rescued`、`wf_ina_care_deadline`、`wf_ina_as_companion`、`wf_ina_safehouse` 等）。
5. 在滿月儀式前到達 `weather_observatory`（廢棄氣象觀測站）完成終局（`wf_o1` → `_wf_final_ritual()`），避免壞結局與隱藏壞結局。
6. 以成就 `whispers_fogport_drug_ritual_stopped`（「黎明前的阻止」）與 POW 成長資格（`pow_growth_eligible`）收束。

### 1.3 時間／風險系統（現行）
- **滿月倒數**：初始化 `wf_full_moon_deadline = game_minutes + 5*1440`，`wf_full_moon_days_left` 約由剩餘分鐘換算（`_advance_game_time` 內更新）。倒數歸零且未阻止儀式時觸發壞結局 `_wf_trigger_bad_ending()`（「永無止境的集體幻夢」類型文字）。
- **伊娜 48 小時照護風險**：`wf_i1` 救出後設定 `wf_ina_care_deadline = game_minutes + 48*60`。若於期限前未透過醫院流程（注射中和劑 / 安置艾琳處 / 帶同行且進入受保護狀態等）妥善處理，達限時會觸發：`wf_ina_mind_tracked=true`、`wf_ina_dead=true`、移除同行、記錄與 SAN 損失並可能導致結束（見 `_advance_game_time` 內 WF 段落）。
- **蒼白之露服用（夢境檢定）**：`_wf_drug_dream_check()` 增加 `wf_drug_use_count`；成功可得 `wf_dream_clue_observatory`、`wf_observatory_known` 並減少 SAN（有伊娜在隊且信任時獎勵）；失敗會 `wf_dream_marked` 並較大 SAN 損失。若 SAN 歸零且（`wf_drug_use_count>=3` 或 `wf_dream_marked`）在 `_check_end()` 可能導向隱藏壞結局 `_wf_trigger_hidden_bad_ending()`。
- **手動推日**：`_wf_advance_day(reason)` 會 `+720` 分鐘並扣 1 天；程式內**未發現對 `_wf_advance_day` 的呼叫**（以目前 `main.gd` 搜尋結果為準），屬「已實作但尚未掛入主要流程」或保留功能（需以實際遊戲流程確認）。

### 1.4 約束（設計文件遵循）
- 克蘇魯調查、陰鬱濃霧、心理恐怖語氣。
- 檢定選項顯示屬性／技能（以事件 `check` 欄位與 UI 文案為準）。
- 關鍵進度事件可重複取得（`repeat_until`）。
- 同劇本不重複輔助道具（除非明確要求）；關鍵進度物品／旗標不在此限。
- 成就／POW 條件僅屬於本劇本，不可混用其他劇本。

---

## 2. 任務線主階段（主線）

> 下列「地標 ID／事件 ID／函式」皆對應 `scripts/main.gd` 內 `_whispers_fogport_drug_landmarks()` 與相關 `_wf_*`。

### 階段 A：序章委託（開場 → 接受任務）
- **目標**：到達 `fogport_hospital`，完成 `wf_h1`，取得線索與 `wf_quest_accepted`。
- **觸發條件**：劇本開始後進入地圖（`_init_whispers_fogport_drug_map()` 設定起點 `current="fogport_hospital"`）。
- **關鍵地點**：`fogport_hospital`（霧港綜合醫院）
- **關鍵 NPC**：艾琳·卡特
- **關鍵事件**：
  - `wf_h1`（艾琳的委託），三個選項（均會設定 `investigator.wf_quest_accepted = true`）：
    1. 接受委託並詢問細節（**check: 話術**）→ 成功可得 `investigator.wf_evelyn_clue = true`（並有艾琳台詞）
    2. 檢視檢驗報告（**check: 醫學**）→ 成功可得 `investigator.wf_med_clue = true`
    3. 承諾保護艾琳 → 設定 `investigator.wf_promise_evelyn = true`
- **所需旗標／道具**：無強制道具；產出線索旗標（非關鍵進度必需但影響敘事/後續查找）。
- **失敗／超時**：無直接失敗結局；時間仍受滿月倒數影響。
- **實作狀態**：**已實作**

補充：開場敘事在 `_next_event()` 內有 WF 專屬開場文字（已實作）。

---

### 階段 B：線索蒐集（擴散調查）
- **目標**：建立對「蒼白之露／求真者／觀測站儀式」的情報網，為取得樣本與定位 `weather_observatory` 做準備。
- **觸發條件**：已在地圖探索（建議先完成 `wf_h1`）。
- **關鍵地點（高價值）**：
  - `nightowl_herald`：`wf_news`（圖書館使用可得 `wf_cult_clue`、`wf_observatory_known`；話術可得 `wf_rumor`）
  - `town_archive`：`wf_a1`（圖書館使用可得 `wf_observatory_known`、`house_map_state.wf_dream_clue_observatory=true`；偵查可得 `wf_victim_clue`）
  - `old_oak_pharmacy`：`wf_p1`（偵查可得 `wf_cannery_clue`；話術可得 `wf_rumor`）
  - `silver_moon_bar`：`wf_b1`（話術可得 `wf_cannery_clue`；偵查失敗可能 SAN -1 並出現觀測站／滿月相關囈語敘事）
  - `quiet_house_center`：`wf_q1`（話術成功可 `wf_quiet_house_infiltrated=true`、`wf_cult_clue`；偵查成功可得 `wf_cult_clue`）
  - `swamp_fungi`：`wf_sw1`（自然學可得 `wf_swamp_clue`；偵查可得 `wf_cannery_clue`，失敗可能 HP -1）
  - `abandoned_cannery` 附近線索可由 `wf_cannery_clue` 間接指向（多處事件會設定該旗標）
- **關鍵 NPC／勢力線索**：馬庫斯·維爾（講義/傳單/儀式線索）、求真者成員、記者、藥師、酒客等（多為敘事事件）。
- **所需旗標**：`wf_cult_clue`、`wf_cannery_clue`、`wf_observatory_known`、`wf_dream_clue_observatory`、`wf_rumor`、`wf_victim_clue`、`wf_swamp_clue`、`wf_quiet_house_infiltrated`（皆為情報/狀態標記；**非**直接通關必需，但強烈影響體驗與部分路徑敘事）。
- **失敗／超時**：無單一硬失敗；但時間流逝推進滿月倒數。
- **實作狀態**：**已實作（多數為 `wf_g*` 一般調查/打聽事件 + 幾個關鍵節點）**。  
  **建議新增（文件層面標註）**：可於 `nightowl_herald`/`victim_family_home` 等處增加更明確的「觀測站已知」覆蓋檢查與 `repeat_until` 保護（避免玩家錯過關鍵敘事），目前 `wf_news`/`wf_a1` 已可設 `wf_observatory_known`。

---

### 階段 C：樣本取得（核心物資）
- **目標**：取得蒼白之露原液樣本，觸發 `_wf_mark_sample()`。
- **主要取得路徑**：
  1. `abandoned_cannery` 事件 `wf_c1`（秘密製藥廠），`repeat_until: _wf_has_sample()`  
     - 選項：潛入偷取原液（**check: 潛行**，成功標記樣本並 `wf_cannery_infiltrated=true`；失敗 HP -1）；強行突破（**check: STR**，成功標記樣本；失敗進戰鬥 `cultist_zealot`，勝利後仍需自行推進取得樣本流程——以程式：成功 STR 分支直接 `_wf_mark_sample()`；失敗走戰鬥分支，戰鬥勝利 `on_win` 僅 `_show_house_map()`，**不自動給樣本**，需再回到 `wf_c1` 再次嘗試）  
     - **實作狀態**：**部分實作/需注意**：STR 失敗進戰鬥勝利後不會自動取得樣本，玩家必須再次互動（符合 `repeat_until` 但體驗略繞）。
  2. `quiet_house_center` 事件 `wf_q2`（初階試藥儀式），`repeat_until: _wf_has_sample()`  
     - 選項：偷走樣本（**check: 妙手**，成功 `_wf_mark_sample()`）；服用蒼白之露（觸發 `_wf_drug_dream_check()`，**可能有風險**）；拒絕離開。  
     - **實作狀態**：**已實作**。
  3. `convenience_store_24` 事件 `wf_i1`（雨巷逃亡者）：救出伊娜時**同時** `_wf_mark_sample()`（玩家在此事件中可取得樣本）。`repeat_until: wf_ina_rescued`。  
     - **實作狀態**：**已實作**（與伊娜支線耦合）。
- **關鍵旗標**：`wf_sample_obtained`（house_map_state）、`investigator.wf_has_pale_dew_sample`。  
- **失敗／超時**：可重試（`repeat_until`）；服用路徑有 SAN/夢境標記風險。
- **實作狀態**：**已實作**（多來源）。

---

### 階段 D：伊娜支線（救援 → 信任 → 去留 → 照護風險 → 結局影響）
- **目標**：救出伊娜，管理 48 小時照護窗口，決定同行或安置，影響終局條件與敘事。
- **觸發/關鍵節點**：
  1. **救援**：`convenience_store_24` → `wf_i1`（`repeat_until: wf_ina_rescued`）
     - DEX 成功：`wf_ina_rescued=true`, `wf_ina_met=true`, `wf_ina_rumor=true`, `wf_ina_care_deadline = game_minutes + 48*60`, `_wf_mark_sample()`，並提示 48 小時內需注射中和劑或妥善安置。
     - STR 成功：同上（含標記樣本）。
     - DEX/STR 失敗分支：有 HP 損失或進戰鬥 `cultist_zealot`，勝利後若尚未救出則補上救出與樣本與 deadline（見程式 `on_win`）。
     - 不介入：不救出，伊娜命運不明（不設定 `wf_ina_rescued`，可再回來但事件設計上 `repeat_until` 依賴救出旗標為 true 時停止重複顯示救援完成語境；實際行為以程式為準：`repeat_until` 為 `wf_ina_rescued==true` 則停止重複該事件呈現救援成功內容——**已實作**）。
  2. **醫院後續**：`fogport_hospital` → `wf_h3`（伊娜的去向），`repeat_until: wf_ina_dead == true`（也就是伊娜死亡後該事件不再以該邏輯重複；存活期間可多次互動處理去留）
     - 選項：
       - 帶伊娜同行（作為隊友）→ `_wf_ina_join_companion()`（需 `wf_ina_available()`；若已有其他隊友會提示暫不同行）
       - 安置伊娜在艾琳處（安全照護）→ `_wf_ina_set_safehouse("evelyn", ...)`，清除 48h 風險（`wf_ina_care_deadline=-1`、`wf_ina_mind_tracked=false`、`wf_ina_trust=true`）
       - 為伊娜注射中和劑（需 `wf_antidote_ready`）→ 若無中和劑提示尚未完成；完成後設定安置/信任相關欄位並標記 `investigator.wf_ina_protected=true`（程式中有此賦值）
       - 詢問伊娜下落線索 → `investigator.wf_ina_rumor=true`
  3. **同行行為**：
     - 隊伍中為伊娜（`_wf_ina_is_companion()`）時：地圖可出現「和伊娜交談」選項（`_wf_ina_talk`），並在移動到部分地標時觸發低語 `_wf_ina_maybe_chatter(target_id)`（有去重 key：`landmark_id|progress_key`）。
     - 安置後（`wf_ina_safehouse` 非空且不同行）不再作為隊友，48h 風險在安置/保護流程中被清除（見 `_wf_ina_set_safehouse` 與中和劑分支）。
  4. **48 小時照護風險**：
     - 由 `_advance_game_time` 在 WF 劇本且 PLAY 階段檢查：若 `wf_ina_care_deadline >= 0` 且時間到達、伊娜已救出且未死且未 `wf_ina_mind_tracked`，則標記 `wf_ina_mind_tracked=true`, `wf_ina_dead=true`, `investigator.wf_ina_dead=true`，移除隊友，記錄文字與 SAN 損失（`1~4`），可能觸發 ` _check_end()`。
     - **已實作**。**建議新增**：在醫院/敘事中更明確提示剩餘時間（目前有一次性提示「48 小時內…」）。
  5. **結局影響**：
     - 終局判定 `_wf_resolve_ending_after_ritual()`：`ina_ok = _wf_ina_available() and not wf_ina_dead`；`evelyn_ok = not wf_evelyn_dead`。三者（中和劑、伊娜存活可用、艾琳存活）皆滿足 → 「黎明前的清醒劑」好結局；否則 → 「殘缺的救贖」。
     - **備註**：程式中存在 `wf_evelyn_dead` 與相關檢查，但**目前未發現任何程式碼會將其設為 true**（為潛在擴充點或遺留欄位）。
- **關鍵旗標**：`wf_ina_rescued`, `wf_ina_met`, `wf_ina_trust`, `wf_ina_as_companion`, `wf_ina_safehouse`, `wf_ina_care_deadline`, `wf_ina_mind_tracked`, `wf_ina_dead`, `wf_ina_chatter_seen`, `wf_ina_rumor`, `investigator.wf_ina_protected`。
- **實作狀態**：**已實作（核心流程）**；**部分/建議**：48 小時倒數可視化、更多伊娜對話觸發點、與「帶伊娜到特定地點」的事件互動擴充。

---

### 階段 E：中和劑製作
- **目標**：將樣本交給艾琳，取得 `wf_antidote_ready`。
- **觸發條件**：擁有樣本（`_wf_has_sample()`），在 `fogport_hospital` 進行 `wf_h2`（交付蒼白之露樣本），`repeat_until: wf_antidote_ready == true`。
- **流程**：
  - 若無樣本：提示需要原液樣本。
  - 若 `wf_evelyn_dead == true`：提示無法製作（目前無設定來源，屬防禦性分支）。
  - 成功：`wf_antidote_ready=true`、`investigator.wf_antidote_ready=true`；若伊娜在隊且可用，清除 48h 風險並標記信任/保護相關（見 `_wf_try_make_antidote()`）。
- **關鍵 NPC**：艾琳·卡特（`wf_h2` 對話由程式內 `_log_with_portrait` 呈現）。
- **實作狀態**：**已實作**。

---

### 階段 F：滿月儀式與終局分支（`weather_observatory`）
- **目標**：在滿月期限前抵達 `weather_observatory`，完成 `wf_o1` 並進入 `_wf_final_ritual()`，達成阻止儀式。
- **觸發/前置**：
  - `wf_o1`（滿月儀式），`repeat_until: wf_ritual_stopped == true`。選項：進入儀式現場（觸發 `_wf_final_ritual()`）；觀察儀式（偵查可能設 `wf_observatory_known=true`）；暫時離開。
  - `_wf_final_ritual()` 前置：需 `wf_observatory_known` 或 `wf_dream_clue_observatory` 為真，否則提示線索不足。若已 `wf_ritual_stopped` 則直接返回。
- **終局選項（現行）**：
  1. **正面衝入（STR/戰鬥）**：`_check_with_companion("STR")`；成功先戰鬥 `prophet_marcus`（勝利後設 `wf_marcus_defeated=true` → `_wf_resolve_ending_after_ritual()`）。失敗則先戰鬥 `cultist_zealot`，勝利後再戰鬥 `prophet_marcus`，勝利後同上。
  2. **用神祕學見聞破壞星象儀符文（check: 神祕學見聞）**：成功設 `wf_ritual_stopped=true`、`wf_marcus_defeated=true`，`_log` 後 `_wf_resolve_ending_after_ritual()`。失敗 `-1 SAN`（`儀式反噬`），若未死亡則可再次嘗試（呼叫 `_wf_final_ritual()`）。
  3. **服用蒼白之露與夢境存在交易（POW/妥協）**：呼叫 `_wf_drug_dream_check()`（可能導致 SAN 歸零觸發隱藏壞結局）；之後設 `wf_ritual_stopped=true`、`investigator.wf_ambiguous_ending=true`，`神祕學見聞 +5`、`SAN 上限 -1~6`，以「深淵的交易」結局結束（`_end_game(true, ...)`，文字見程式）。
  4. 暫時撤退 → 返回地圖。
- **結局解析（`_wf_resolve_ending_after_ritual()`）**：
  - 設定：`wf_ritual_stopped=true`、`investigator.whispers_fogport_drug_ritual_stopped_unlocked=true`、`pow_growth_eligible=true`、解鎖成就 `whispers_fogport_drug_ritual_stopped`（「暗巷低語：阻止滿月儀式」顯示名）。
  - 若 `antidote_ready` 且 `ina_ok`（伊娜可用且未死）且 `evelyn_ok`（`wf_evelyn_dead` 非 true）：**黎明前的清醒劑**（勝利結局，+1~10 SAN）。
  - 否則：**殘缺的救贖**（勝利結局，+1~6 SAN）。
- **其他結局觸發**：
  - **永無止境的集體幻夢（壞結局）**：滿月 deadline 到達且未阻止 → `_wf_trigger_bad_ending()`（在 `_advance_game_time` 與時間推進邏輯中觸發）。
  - **迷失於藍淚之中（隱藏壞結局）**：`_wf_trigger_hidden_bad_ending()` 於 `_wf_drug_dream_check()` 中當使用次數>=3 且該次失敗且 SAN<=0；或 `_check_end()` 在 WF 下若 SAN<=0 且（`wf_drug_use_count>=3` 或 `wf_dream_marked`）時觸發。
  - **深淵的交易**：終局選項 3 直接結束（勝利旗標 true，但為妥協/代價路線）。
- **實作狀態**：**已實作**（核心分支完整）；**建議新增**：可選擇「讓伊娜呼喊信徒」「用話術/心理學干擾」等輔助行動（需檢定顯示與平衡），文件僅建議。

---

## 3. 伊娜支線完整流程（整理）
1. **相遇（wf_i1）**：`convenience_store_24` 救援成功 → `wf_ina_rescued`, `wf_ina_met`, 樣本入手（同事件），開啟 48h 計時 `wf_ina_care_deadline`。  
2. **信任與狀態**：`wf_ina_trust` 多在安置/注射中和劑/同行建立時設為 true；同行時可 `wf_ina_talk` 深入對話。  
3. **去留選擇（wf_h3）**：  
   - 同行（隊友）→ `wf_ina_as_companion=true`, `wf_ina_safehouse="with_player"`, deadline 清除。  
   - 安置於艾琳處 → `wf_ina_safehouse="evelyn"`, 不同行, deadline 清除。  
   - 注射中和劑（需抗體）→ 設安置狀態並 `wf_ina_protected=true`, deadline 清除（視程式分支）。  
4. **48 小時風險**：時間到期未妥善處理 → 伊娜死亡/心靈被奪取路徑（`wf_ina_dead`），隊友移除，SAN 損失。  
5. **夢境/敘事錨點**：同行時在特定地標有 `wf_ina_maybe_chatter`（進度分層：quest_accepted / sample_obtained / antidote_ready / after_ritual）。`wf_ina_talk` 提供教團背景、樣本/抗體提醒、當前狀態與地點建議。  
6. **結局影響**：終局需 `ina_ok` 才能達成「黎明前的清醒劑」；否則為「殘缺的救贖」。  
7. **隱藏風險**：多次服用蒼白之露且失敗/低 SAN 可疊加至隱藏壞結局（與伊娜是否同行有 POW 獎勵差異，但風險仍存在）。

---

## 4. 艾琳、馬庫斯、教團的互動節點（摘要）
- **艾琳·卡特（fogport_hospital）**：`wf_h1` 委託；`wf_h2` 交付樣本製作中和劑；`wf_h3` 處理伊娜去留（安置/注射建議）；終局成功路線中提供中和劑與救援支撐（影響結局好壞）。  
- **馬庫斯·維爾（prophet_marcus）**：`weather_observatory` 終局戰鬥或交易路線的核心對手；`wf_o1`/`_wf_final_ritual()` 中出現；`wf_news`、`wf_q1`、書店線索等有間接提及。  
- **教團／信徒**：`quiet_house_center`（`wf_q1`/`wf_q2`）、`abandoned_cannery`（守衛/狂熱信徒戰鬥）、`silver_moon_bar`、`nightowl_herald`、`town_archive` 等出現線索與對抗（`cultist_zealot` 戰鬥節點）。  
- **關鍵互動**：伊娜為前教團成員，提供暗號/據點敘事（`wf_ina_talk`、chatter）；服用藍淚可觸發夢境線索指向觀測站（`_wf_drug_dream_check()`）。

---

## 5. 關鍵事件 `repeat_until`、檢定顯示、同劇本不重複輔助道具、劇本專屬成就/POW 檢查清單

### 5.1 `repeat_until`（現行）
- `wf_i1`（便利店救援）：`repeat_until` 依 `wf_ina_rescued == true` 停止重複（程式判定）。
- `wf_c1`（罐頭工廠取樣）：`repeat_until` 依 `_wf_has_sample()` 停止。
- `wf_q2`（靜謐之屋試藥）：`repeat_until` 依 `_wf_has_sample()` 停止。
- `wf_h2`（交付樣本）：`repeat_until` 依 `wf_antidote_ready == true` 停止。
- `wf_h3`（伊娜去向）：`repeat_until` 依 `wf_ina_dead == true`（伊娜死亡後該事件不再以死亡情境重複顯示；存活期間可互動）。
- `wf_o1`（滿月儀式地點事件）：`repeat_until` 依 `wf_ritual_stopped == true` 停止。
- 其他 `wf_g*` 多為一次性或敘事事件（以各自 `effect`/旗標為準），**無明確 `repeat_until` 欄位**（依程式結構判斷）。

**建議新增（標註）**：對所有「關鍵進度線索」事件（如可揭示 `wf_observatory_known` 的多個來源）評估是否需 `repeat_until` 防止重複刷字但允許再次確認；目前 `wf_news`/`wf_a1` 無顯式 `repeat_until`，屬**部分實作/建議補強**。

### 5.2 檢定顯示（要求：檢定選項顯示屬性／技能）
- 現行事件選項多以 `check` 欄位標示（如 `話術`、`醫學`、`偵查`、`潛行`、`STR`、`妙手`、`圖書館使用`、`心理學`、`自然學`、`神祕學見聞` 等），UI 依此顯示檢定資訊。**已符合**設計意圖。
- 終局 `_wf_final_ritual()` 中：
  - 「正面衝入…（STR/戰鬥）」以 `STR` 檢定起手（程式 `_check_with_companion("STR")`）。
  - 「用神祕學見聞破壞…」以 `神祕學見聞` 檢定。
  - 「服用蒼白之露與夢境存在交易（POW/妥協）」走夢境檢定流程（`_wf_drug_dream_check()` 內 POW 檢定）。**建議**：在選項文字中明確標示「（POW 檢定風險）」以利玩家判斷（目前文字為「POW/妥協」，**建議補強顯示**）。

### 5.3 同劇本不重複輔助道具（要求）
- 現行程式中 **WF 事件未見大量發放通用輔助道具**（多為旗標、SAN/HP 微調、線索敘事）。`_grant_gear` 等在其他劇本有使用，WF 內未發現關鍵重複輔助道具發放邏輯。  
- **原則**：若未來新增獎勵，優先給一次性線索、敘事解鎖或小幅 SAN/HP（有上限/脈絡），避免重複發放同一輔助道具；關鍵進度（樣本、旗標、中和劑狀態）不受此限。**目前：無明顯違規，維持原則即可。**

### 5.4 劇本專屬成就／POW 檢查清單（僅本劇本）
- **成就**：`whispers_fogport_drug_ritual_stopped`（「黎明前的阻止」／顯示名「暗巷低語：阻止滿月儀式」），於 `_wf_resolve_ending_after_ritual()` 解鎖並設定 `investigator.whispers_fogport_drug_ritual_stopped_unlocked = true`、`pow_growth_eligible = true`。  
- **幕間（Interlude）POW 成長**：`_show_interlude_menu()` 在 `selected_scenario_id == "whispers_fogport_drug"` 時，依上述旗標/成就判定資格，顯示「暗巷低語劇本特殊成就」說明。**已實作，僅此劇本分支**。  
- **檢查清單**：
  - [ ] 終局是否經 `_wf_resolve_ending_after_ritual()`（僅阻止儀式後的勝利路線會走到）才能解鎖成就（目前是）。  
  - [ ] 妥協結局（「深淵的交易」）是否解鎖成就？**程式：否**（該路線直接 `_end_game`，未呼叫 `_wf_resolve_ending_after_ritual()`），因此不算「阻止儀式成功」成就。**設計上需注意此點**（文件標註）。  
  - [ ] 壞結局/隱藏壞結局不解鎖成就。  
  - [ ] POW 成長資格僅由本劇本成就/旗標觸發，不使用其他劇本條件。**已符合**。

---

## 6. 明確標註「已實作 / 部分實作 / 建議新增」與對應 landmark_id / event id / function

### 6.1 已實作
- 劇本註冊與進入：`_scenario_list()` 含 `whispers_fogport_drug`；地圖標題/逃離點 `_house_map_title()`、`_house_map_escape_landmark()`（逃離為 `fogport_hospital`）；`_init_whispers_fogport_drug_map()`。
- 核心函式：`_wf_has_sample`, `_wf_mark_sample`, `_wf_ina_*`（available/is_companion/make/join/set_safehouse/remove/chatter/talk/talk_back）, `_wf_advance_day`（定義但未被呼叫）, `_wf_trigger_bad_ending`, `_wf_trigger_hidden_bad_ending`, `_wf_drug_dream_check`, `_wf_try_make_antidote`, `_wf_final_ritual`, `_wf_resolve_ending_after_ritual`。
- 時間/風險整合：`_advance_game_time` 內滿月倒數與 48h 伊娜風險；`_check_end` 內 WF 隱藏壞結局條件。
- 關鍵事件（含 repeat_until）：`wf_h1,wf_h2,wf_h3`（`fogport_hospital`）、`wf_i1`（`convenience_store_24`）、`wf_c1`（`abandoned_cannery`）、`wf_q1,wf_q2`（`quiet_house_center`）、`wf_o1`（`weather_observatory`）。
- 其他情報事件：`wf_m1, wf_p1, wf_a1, wf_news, wf_b1, wf_cc1, wf_vf1, wf_ap1, wf_sw1` 及多個 `wf_g*`（大多給 `wf_rumor`/線索旗標）。
- 成就與幕間 POW：`whispers_fogport_drug_ritual_stopped` 註冊、解鎖與幕間顯示邏輯。
- 隊友交談按鈕：地圖 UI 在 WF 且伊娜同行時可「和伊娜交談」。

### 6.2 部分實作
- `wf_c1`（`abandoned_cannery`）：STR 失敗進戰鬥後勝利 **不自動給樣本**，需再次互動（體驗可優化，但邏輯上 `repeat_until` 仍成立）。
- `wf_i1` 救援時同時給樣本（設計上可接受但與「樣本取得階段」耦合，文件需說明）。
- 伊娜 48 小時提示僅在救援與部分流程出現，**無持續倒數 UI 提示**（僅時間到才觸發）。
- `wf_evelyn_dead` 旗標存在且影響結局判定，但**無任何程式路徑設定為 true**（可能為未完成內容或預留）。
- `_wf_advance_day` 已定義但**未被呼叫**（滿月主要靠真實時間流逝 `game_minutes` 推進）。
- `wf_ina_rescue_minute` 在 init 有初始化但**未在救援時寫入**（可能未使用）。

### 6.3 建議新增（可整合建議，具體對應）
- **終局選項補強顯示**：`_wf_final_ritual()` 選項 3 建議在文字中明確標示「（POW 檢定風險）」；選項 1/2 已有 STR/神祕學見聞標示（檢查：`_wf_final_ritual` 內 ` _add_choice` 文案）。
- **伊娜照護倒數提示**：在醫院或地圖提示中顯示 `wf_ina_care_deadline` 剩餘時間（例如 `wf_h3` 互動或地圖狀態區），對應變數 `house_map_state.wf_ina_care_deadline`、`game_minutes`。
- **關鍵線索事件的 `repeat_until`**：為 `wf_news`（`nightowl_herald`）、`wf_a1`（`town_archive`）等可重複確認但不重複給關鍵旗標的情境增加 `repeat_until`（例如直到 `wf_observatory_known` 或特定旗標），避免重複刷敘事同時保留可查證性（對應事件 id：`wf_news`, `wf_a1`）。
- **STR 失敗後戰鬥勝利自動給樣本（可選）**：在 `wf_c1` 的 STR 失敗分支 `on_win` 中，若尚未取得樣本可自動 `_wf_mark_sample()`（降低繞路挫折），對應 `wf_c1`。
- **妥協結局成就說明**：在敘事/成就描述上明確「妥協結局不計入『黎明前的阻止』成就」（目前程式已如此，建議文件與遊戲內文字一致），對應 `_wf_resolve_ending_after_ritual()` 與成就定義。
- **艾琳死亡路線（若設計需要）**：若要有「艾琳死亡」分支，需在劇情中設定 `wf_evelyn_dead=true` 並設計對應事件（目前僅有旗標與結局判定分支），對應 `wf_h*`/新事件。
- **手動推日入口（可選）**：若希望玩家可主動消耗時間換資訊，將 `_wf_advance_day()` 掛到 UI（例如醫院休息/特定行動），並注意滿月倒數與 48h 風險同步（已由 `_advance_game_time` 處理）。對應函式 `_wf_advance_day`。

---

## 7. 附錄：快速索引（關鍵 ID）

### 7.1 事件 ID（節選）
- `wf_h1, wf_h2, wf_h3`（fogport_hospital）
- `wf_i1`（convenience_store_24）
- `wf_c1`（abandoned_cannery）
- `wf_q1, wf_q2`（quiet_house_center）
- `wf_o1`（weather_observatory）
- 情報/支線：`wf_m1, wf_p1, wf_a1, wf_news, wf_b1, wf_cc1, wf_vf1, wf_ap1, wf_sw1` 及 `wf_g3,g5,g6,g7,g9,g11,g13,g14,g15,g16,g18,g19,g20,g21,g22,g23,g28,g29,g30,g31,g33,g34,g36,g37,g38,g39`

### 7.2 關鍵旗標／狀態（節選）
- 進度：`wf_quest_accepted`, `wf_sample_obtained`, `investigator.wf_has_pale_dew_sample`, `wf_antidote_ready`
- 伊娜：`wf_ina_rescued/met/trust/as_companion/safehouse/care_deadline/mind_tracked/dead`, `investigator.wf_ina_protected`
- 線索：`wf_observatory_known`, `wf_dream_clue_observatory`, `wf_cult_clue`, `wf_cannery_clue`, `wf_victim_clue`, `wf_rumor`, `wf_swamp_clue`, `wf_quiet_house_infiltrated`, `wf_cannery_infiltrated`, `wf_ina_rumor`
- 風險/結局：`wf_drug_use_count`, `wf_dream_marked`, `wf_ritual_stopped`, `wf_marcus_defeated`, `wf_full_moon_deadline/days_left`, `investigator.wf_ambiguous_ending`, `investigator.pow_growth_eligible`, `investigator.whispers_fogport_drug_ritual_stopped_unlocked`

### 7.3 關鍵函式
- 初始化/樣本：`_init_whispers_fogport_drug_map`, `_wf_has_sample`, `_wf_mark_sample`
- 伊娜：`_wf_make_ina_companion_data`, `_wf_ina_join_companion`, `_wf_ina_set_safehouse`, `_wf_ina_remove_companion_if_needed`, `_wf_ina_maybe_chatter`, `_wf_ina_talk`, `_wf_ina_talk_back`
- 時間/結局：`_wf_advance_day`, `_wf_trigger_bad_ending`, `_wf_trigger_hidden_bad_ending`, `_wf_drug_dream_check`, `_wf_try_make_antidote`, `_wf_final_ritual`, `_wf_resolve_ending_after_ritual`

---

*文件生成：依 `scripts/main.gd` 與 `docs/whispers_fogport_drug_narrative_draft.md` 交叉整理；如程式後續更新，請同步校正本文件。*