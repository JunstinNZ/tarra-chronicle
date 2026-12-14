"""Versioned offline translations for the camp/economy UI."""
from pathlib import Path
import json
import re

ROOT = Path(__file__).resolve().parents[2]
# Columns: Korean, Traditional Chinese, Spanish, Brazilian Portuguese.
ROWS = {
"Summoning stops at %d living enemies, including bosses.": ["보스를 포함해 살아 있는 적이 %d마리이면 추가 소환하지 않습니다.", "包含首領在內，存活敵人達到 %d 名時停止召喚。", "La invocación se detiene al haber %d enemigos vivos, incluidos los jefes.", "As invocações param ao atingir %d inimigos vivos, incluindo chefes."],
"Gold : %d": ["골드 : %d", "金幣 : %d", "Oro : %d", "Ouro : %d"],
"Stage %d · Wave %d": ["%d스테이지 · %d웨이브", "第 %d 關 · 第 %d 波", "Etapa %d · Oleada %d", "Fase %d · Onda %d"],
"Stage %d cleared!": ["%d스테이지를 클리어했습니다!", "第 %d 關通關！", "¡Etapa %d superada!", "Fase %d concluída!"],
"Enemy rewards: +%d G": ["몬스터 처치: +%d G", "擊敗敵人：+%d G", "Enemigos: +%d G", "Inimigos: +%d G"],
"Wave rewards: +%d G": ["웨이브 완료: +%d G", "完成波次：+%d G", "Oleadas: +%d G", "Ondas: +%d G"],
"Clear reward: +%d G": ["스테이지 클리어: +%d G", "關卡通關：+%d G", "Etapa: +%d G", "Conclusão: +%d G"],
"First-clear bonus: +%d G": ["첫 클리어 보너스: +%d G", "首次通關獎勵：+%d G", "Primera victoria: +%d G", "Primeira vitória: +%d G"],
"Gold earned this run: +%d G": ["이번 출격 획득: +%d G", "本次獲得：+%d G", "Oro ganado: +%d G", "Ouro recebido: +%d G"],
"Gold owned: %d G": ["현재 보유 골드: %d G", "目前金幣：%d G", "Oro actual: %d G", "Ouro atual: %d G"],
"Go to Camp": ["거점으로 이동", "前往營地", "Ir al campamento", "Ir ao acampamento"],
" (width: %d tiles)": [" (폭 %d칸)", "（寬 %d 格）", " (ancho: %d casillas)", " (largura: %d casas)"],
"Radiant Blessing": ["빛의 축복", "光之祝福", "Bendición radiante", "Bênção radiante"],
"Inferno Cross": ["화염 십자", "烈焰十字", "Cruz infernal", "Cruz de chamas"],
"Tidal Cross": ["해일 십자", "潮汐十字", "Cruz de mareas", "Cruz das marés"],
"Buy with Gold": ["골드 구입", "金幣購買", "Usar oro", "Usar ouro"],
"When this Cleric is an Attacker or Linker in a pincer, restores allies one cell up/down/left/right from the Cleric using MATK x1.0. No self-heal, revival or enemy damage. Uses no skill slot; link healing keeps its separate area.": [
"성직자가 협공의 공격자 또는 링커로 참여하면, 성직자 자신 기준 상하좌우 1칸의 아군을 마법공격력 ×1로 즉시 회복합니다. 자신은 회복하지 않으며 부활하거나 적에게 피해를 주지 않습니다. 스킬 슬롯을 사용하지 않고, 링크 회복은 별도의 범위를 유지합니다.",
"牧師作為夾擊的攻擊者或連結者參戰時，以魔法攻擊力 ×1.0 恢復自身上下左右各一格的友軍。不治療自己、不復活，也不傷害敵人。不占技能欄；連結治療維持各自的範圍。",
"Si el Clérigo participa en una pinza como atacante o enlazador, cura con MATK x1,0 a los aliados situados a una casilla arriba, abajo, izquierda o derecha de sí mismo. No se cura, no revive ni daña enemigos. No ocupa una ranura; la curación de enlace conserva su propia área.",
"Quando o Clérigo participa de uma pinça como atacante ou vinculador, cura com MATK x1,0 os aliados a uma casa acima, abaixo, à esquerda ou à direita de si. Não cura a si mesmo, não revive nem causa dano aos inimigos. Não usa espaço de habilidade; a cura de elo mantém sua própria área."],
"When two allies enclose a continuous row or column of enemies, each Attacker hits every enemy between them once. Empty cells and obstacles prevent forming that pincer. %s Linkers do not use damaging basics; Clerics instead heal around themselves. Uses no link skill slot.": [
"아군 두 명이 가로 또는 세로로 연속된 적의 양끝을 막으면, 각 공격자가 그 사이의 적 모두에게 한 번씩 기본공격을 합니다. 빈칸이나 장애물이 끼어 있으면 협공이 성립하지 않습니다. %s 링커는 피해를 주는 기본공격을 하지 않고, 성직자는 자신 주변을 회복합니다. 링크 스킬 슬롯을 사용하지 않습니다.",
"兩名友軍包夾連續一排或一列敵人時，每位攻擊者對中間所有敵人各攻擊一次。空格與障礙物會阻止夾擊成立。%s 連結者不使用傷害型基本攻擊；牧師改為治療自身周圍。不占連結技能欄。",
"Si dos aliados encierran una fila o columna continua de enemigos, cada atacante golpea una vez a todos los enemigos entre ambos. Los huecos y obstáculos impiden formar la pinza. %s Los enlazadores no hacen ataques básicos de daño; los Clérigos curan a su alrededor. No ocupa una ranura de enlace.",
"Quando dois aliados cercam uma fila ou coluna contínua de inimigos, cada atacante atinge uma vez todos os inimigos entre eles. Casas vazias e obstáculos impedem a pinça. %s Vinculadores não usam ataques básicos de dano; Clérigos curam ao redor de si. Não usa espaço de elo."],
"Pincer basics hit every enclosed enemy. Sword, Axe and Bow use ATK against DEF; Mage uses MATK against MDEF. A Cleric participating as Attacker or Linker heals allies one cell around himself instead, without self-healing or enemy damage. Enemies retain their own independent attack patterns.": [
"협공 기본공격은 두 공격자 사이의 적 모두를 타격합니다. 검·도끼·활은 물리공격과 물리방어, 법사는 마법공격과 마법방어로 피해를 계산합니다. 성직자는 공격자나 링커로 참여할 때 자신 기준 상하좌우 1칸의 아군을 회복하며, 자신을 회복하거나 적에게 피해를 주지 않습니다. 적은 각자 고유 패턴에 따라 단독 행동합니다.",
"夾擊基本攻擊會擊中兩名攻擊者之間的所有敵人。劍、斧、弓以物理攻擊對物理防禦計算；法師以魔法攻擊對魔法防禦計算。牧師作為攻擊者或連結者參戰時，改為治療自身上下左右各一格的友軍，不治療自己或傷害敵人。敵人維持各自的獨立攻擊模式。",
"Los ataques básicos de pinza golpean a todos los enemigos encerrados. Espada, Hacha y Arco usan ATK contra DEF; Mago usa MATK contra MDEF. El Clérigo que participa como atacante o enlazador cura aliados a una casilla en las cuatro direcciones desde sí mismo, sin curarse ni dañar enemigos. Los enemigos mantienen sus patrones independientes.",
"Os ataques básicos de pinça atingem todos os inimigos cercados. Espada, Machado e Arco usam ATK contra DEF; Mago usa MATK contra MDEF. O Clérigo que participa como atacante ou vinculador cura aliados a uma casa nas quatro direções a partir de si, sem curar a si mesmo nem causar dano aos inimigos. Os inimigos mantêm seus padrões independentes."],
"Learned link skills activate cumulatively with 1 / 2 / 3 Linkers on the same Attacker side. Learn additional skills at camp. Link 2 boosts its caster for that pincer; Cleric Link 2 converts link healing into three recovery ticks. Cleric basic recovery remains immediate. Mage Link 3 deals elemental magic damage along a full cross centered on the linked Attacker.": [
"같은 공격자 측 링커가 1·2·3명일 때 배운 링크 스킬이 누적 발동합니다. 추가 스킬은 야영지에서 배웁니다. 링크 2는 해당 협공 동안 사용자 자신을 강화하며, 성직자의 링크 2는 링크 회복을 3회 지속 회복으로 바꿉니다. 성직자의 기본 회복은 즉시 적용됩니다. 법사의 링크 3은 공격자 중심 상하좌우 끝까지 속성 마법 피해를 줍니다.",
"同一攻擊者側有 1、2、3 名連結者時，已學技能累積發動。額外技能在營地學習。連結 2 強化本次夾擊中的施術者；牧師連結 2 將連結治療轉為三次持續恢復。牧師基本治療仍立即生效。法師連結 3 以攻擊者為中心，對上下左右整條線造成屬性魔法傷害。",
"Las habilidades aprendidas se activan acumulativamente con 1, 2 o 3 enlazadores del mismo atacante. Aprende más en el campamento. Enlace 2 mejora a su usuario durante esa pinza; el del Clérigo convierte la curación de enlace en tres pulsos. Su curación básica sigue siendo inmediata. Enlace 3 del Mago causa daño mágico elemental en una cruz completa desde el atacante.",
"Habilidades aprendidas são ativadas cumulativamente com 1, 2 ou 3 vinculadores do mesmo atacante. Aprenda outras no acampamento. Elo 2 fortalece seu usuário nessa pinça; o do Clérigo converte a cura de elo em três pulsos. Sua cura básica continua imediata. Elo 3 do Mago causa dano mágico elemental numa cruz completa a partir do atacante."],
"Cleric": ["성직자", "牧師", "Clérigo", "Clérigo"],
"Shop": ["상점", "商店", "Tienda", "Loja"],
"Travelers’ Camp": ["여행자의 야영지", "旅人的營地", "Campamento de viajeros", "Acampamento dos viajantes"],
"Next Journey": ["다음 여정", "下一段旅程", "Próxima aventura", "Próxima jornada"],
"Expedition Party": ["원정대", "遠征隊", "Expedición", "Expedição"],
"Experience Training": ["경험치 훈련", "經驗訓練", "Entrenamiento", "Treinamento"],
"Skill Fragments": ["스킬 조각", "技能碎片", "Fragmentos de habilidad", "Fragmentos de habilidade"],
"Detailed Stats": ["상세 능력치", "詳細能力", "Estadísticas", "Atributos detalhados"],
"Depart for Next Stage": ["다음 스테이지 출발", "前往下一關", "Partir a la batalla", "Partir para a batalha"],
"Return to Camp": ["야영지로 돌아가기", "返回營地", "Volver al campamento", "Voltar ao acampamento"],
"Loading camp": ["야영지 준비 중", "正在準備營地", "Preparando el campamento", "Preparando o acampamento"],
"Entering camp": ["야영지로 이동 중", "正在進入營地", "Entrando al campamento", "Entrando no acampamento"],
"Replay Stage %d": ["스테이지 %d 다시 도전", "再次挑戰關卡 %d", "Repetir etapa %d", "Rejogar fase %d"],
"Begin Prologue": ["프롤로그 시작", "開始序章", "Iniciar prólogo", "Iniciar prólogo"],
"Train the selected ally": ["선택한 동료를 성장시킵니다", "培育選中的同伴", "Mejora al aliado seleccionado", "Fortaleça o aliado selecionado"],
"Learn Link Skills 2 and 3": ["링크 스킬 2·3을 배웁니다", "學習連結技能 2、3", "Aprende enlaces 2 y 3", "Aprenda elos 2 e 3"],
"From %d G": ["%d G부터", "%d G 起", "Desde %d G", "A partir de %d G"],
"Gain %d EXP for %d G.": ["%d 경험치를 %d G에 구매합니다.", "獲得 %d 經驗值，花費 %d G。", "Obtén %d EXP por %d G.", "Receba %d EXP por %d G."],
"Buy for %d G": ["%d G에 구매", "花費 %d G 購買", "Comprar por %d G", "Comprar por %d G"],
"Collect %d fragments to learn a link skill. Link 1 is available from the start.": ["조각 %d개를 모으면 해당 링크 스킬을 배웁니다. 링크 1은 처음부터 사용할 수 있습니다.", "集滿 %d 個碎片即可學會對應的連結技能。連結 1 一開始即可使用。", "Reúne %d fragmentos para aprender una habilidad de enlace. El enlace 1 está disponible desde el inicio.", "Junte %d fragmentos para aprender uma habilidade de elo. O elo 1 está disponível desde o início."],
"Learned": ["습득 완료", "已學會", "Aprendida", "Aprendida"],
"Not learned": ["미습득", "尚未學會", "Sin aprender", "Não aprendida"],
"Purchase complete.": ["구매했습니다.", "購買完成。", "Compra completada.", "Compra concluída."],
"Purchase failed. Check your gold and try again.": ["구매하지 못했습니다. 골드를 확인하고 다시 시도해 주세요.", "購買失敗，請確認金幣後再試一次。", "No se pudo comprar. Revisa tu oro e inténtalo de nuevo.", "Não foi possível comprar. Confira seu ouro e tente novamente."],
"Could not save. Please try again.": ["저장하지 못했습니다. 다시 시도해 주세요.", "無法儲存，請再試一次。", "No se pudo guardar. Inténtalo de nuevo.", "Não foi possível salvar. Tente novamente."],
"Earn gold in battle. Train your allies here before the next journey.": ["전투에서 골드를 모아 동료를 강화하고 다음 여정을 준비하세요.", "在戰鬥中獲得金幣，在此培育同伴，準備下一段旅程。", "Gana oro en batalla y prepara aquí a tus aliados para la próxima aventura.", "Ganhe ouro em batalha e prepare seus aliados aqui para a próxima jornada."],
"Start a new journey? This replaces saved levels, gold, skills and stage progress.": ["새 여정을 시작할까요? 저장된 레벨, 골드, 습득 스킬과 스테이지 진행 상황이 초기화됩니다.", "開始新旅程嗎？已儲存的等級、金幣、已學技能與關卡進度都將重設。", "¿Iniciar una nueva aventura? Se reiniciarán niveles, oro, habilidades aprendidas y progreso.", "Iniciar uma nova jornada? Níveis, ouro, habilidades aprendidas e progresso serão reiniciados."],
}
TOKENS = re.compile(r"%%|%(?:\d+)?(?:\.\d+)?[sdif]")
for column, locale in enumerate(["ko", "zh_TW", "es", "pt_BR"]):
    lines = ['msgid ""', 'msgstr ""', f'"Language: {locale}\\n"', '"Content-Type: text/plain; charset=UTF-8\\n"', '']
    for key, values in ROWS.items():
        assert TOKENS.findall(key) == TOKENS.findall(values[column])
        lines += ['msgid '+json.dumps(key,ensure_ascii=False), 'msgstr '+json.dumps(values[column],ensure_ascii=False), '']
    (ROOT/f'assets/localization/camp_{locale}.po').write_text('\n'.join(lines),encoding='utf-8')
