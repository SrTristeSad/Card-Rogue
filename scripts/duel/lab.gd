extends Control
const DuelEngine = preload("res://scripts/duel/engine.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const FusionFX = preload("res://scripts/duel/fusion_fx.gd")
const CombatMotion = preload("res://scripts/duel/combat_motion.gd")
const Presentation = preload("res://scripts/duel/visual_presentation.gd")
const BossVisual = preload("res://scripts/duel/boss_visual.gd")
const DuelAudio = preload("res://scripts/duel/duel_audio.gd")
const DuelMusic = preload("res://scripts/duel/duel_music.gd")
const Tutorial = preload("res://scripts/duel/tutorial.gd")
const DeckAnalysis = preload("res://scripts/duel/deck_analysis.gd")
const Training = preload("res://scripts/duel/training.gd")
const DuelHistory = preload("res://scripts/duel/duel_history.gd")
const DuelResult = preload("res://scripts/duel/duel_result.gd")
const Grimoire = preload("res://scripts/duel/grimoire.gd")
const AttributePreview = preload("res://scripts/duel/attribute_preview.gd")
const CardVisual = preload("res://scripts/duel/card_visual.gd")
const AI = preload("res://scripts/duel/ai.gd")
const Champions = preload("res://scripts/duel/champions.gd")
const Missions = preload("res://scripts/duel/missions.gd")
const Tower = preload("res://scripts/duel/tower.gd")
const Campaign = preload("res://scripts/duel/campaign.gd")
const Actor = preload("res://scripts/actor.gd")
const ARENAS = [preload("res://assets/arenas/crypt.svg"),preload("res://assets/arenas/forge.svg"),preload("res://assets/arenas/sanctum.svg"),preload("res://assets/arenas/bronze_gate.svg"),preload("res://assets/arenas/empty_throne.svg"),preload("res://assets/arenas/mirror_city.svg"),preload("res://assets/arenas/ash_monastery.svg"),preload("res://assets/arenas/mountain_core.svg"),preload("res://assets/arenas/void_prison.svg"),preload("res://assets/arenas/crown_seal.svg")]
const PORTRAITS = {"attack":"portrait_strike","combo":"portrait_combo","shield":"portrait_guard","counter":"portrait_heavy","heal":"portrait_heal","cancel":"portrait_quick","energy":"portrait_draw","drain_energy":"portrait_draw","draw":"portrait_draw","focus":"portrait_fortify","cleanse":"portrait_heal","dispel":"portrait_quick","weaken":"portrait_guard","regen":"portrait_heal","sacrifice":"portrait_heal"}
var anim_state: Array[String] = ["idle","idle"]
var playback_busy: bool = false
var animate_motion: bool = true
var arena_actors: Array[AnimatedSprite2D] = []
var arena_bars: Array[ProgressBar] = []
var arena_hp_texts: Array[Label] = []
var arena_turn_label: Label
var boss_power_label: Label
var boss_power_marker: ColorRect
var boss_power_shown: bool = false
var energy_bars: Array[ProgressBar] = []
var hand_summary: Label
var energy_labels: Array[Label] = []
var status_labels: Array[Label] = []
var arena_layer: Control
var combat_caption: Label
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_cursor: int = 0
var sound_cache: Dictionary = {}
var ambience_player: AudioStreamPlayer
var ambience_volume: int = 0
var ambience_id: String = ""
var music_player: AudioStreamPlayer
var music_volume: int = 25
var music_id: String = ""
var music_requested: String = ""
var music_build_id: String = ""
var music_thread: Thread
var music_cache: Dictionary = {}
var sfx_volume: int = 65
var tower_number: int = 0
var tower_floor: int = 0
var tower_route: Array = []
var tower_level: int = 1
var campaign_index: int = 0
var campaign_replay: bool = false
var training_active: bool = false
var training_from_draft: bool = false
var training_story_step: int = -1
var training_slot: int = -1
var training_identity: String = ""
var training_deck: Array = []
var training_opponent: String = "mage"
var training_style: String = "balanced"
var training_recipe_index: int = 0
var training_seed: int = 0
var story_transition: String = ""
# Transient navigation only, never serialized in the champion profile.
var preparation_context: Dictionary = {}
var screen_mode: String = "selection"
var challenge_active: bool = false
var challenge_valid: bool = false
var reward_messages: Array[String] = []
var rival_name: String = ""
var rival_style: String = "balanced"
var rival_hint: String = ""
var unlocked_reward: bool = false
var profile = Champions.new()
var selected_slot: int = -1
# Navegacao local do hub, sem gravar no perfil nem trocar o campeao de um duelo.
var hub_slot: int = -1
var selected_identity: String = ""
var duel_id: String = ""
var result_saved: bool = false
var result_receipt: Dictionary = {}
var earned_xp: int = 0
var earned_gold: int = 0
var attribute_slot: int = -1
var attribute_key: String = ""
var attribute_identity: String = ""
var editor_slot: int = -1
var editor_identity: String = ""
var draft_deck: Array = []
var grimoire_origin: String = "selection"
var grimoire_tab: String = "cards"
var grimoire_filters: Dictionary = {}
var grimoire_page: int = 0
var grimoire_all_recipes: Array = []
var grimoire_search: LineEdit
var shop_filter: String = "all"
var deck_filter: String = "all"
var shop_page: int = 0
var deck_page: int = 0
const PAGE_SIZE = 6
const CLASS_HINTS = {"warrior":"Golpes fisicos e bloqueios","mage":"Ataques magicos e barreiras","renegade":"Cura e contra-ataques","hunter":"Emboscadas e esquivas","samurai":"Combos e contra-ataques"}
const RARITY_COLORS = {"common":"a4aebb","uncommon":"78b99b","rare":"7ca9e5","epic":"b391e0","legendary":"e9c16e"}
var game = DuelEngine.new()
var root: VBoxContainer
var layout_margin: MarginContainer
const HAND_CARD_SIZE = Vector2(140,176)
const HAND_CARD_GAP = 6
var screen_scroll: ScrollContainer
var card_preview: Control
var hand_scroll: ScrollContainer
var tutorial_enabled: bool = true
var tutorial_progress: Dictionary = {}
var tutorial_hint: Dictionary = {}
var tutorial_button: Button
var preview_index: int = -1
var preview_id: String = ""
var preview_partner: int = -1
var preview_partner_id: String = ""
var seal_first: int = -1
var seal_second: int = -1
var seal_first_id: String = ""
var seal_second_id: String = ""
var seal_first_label: Label
var seal_second_label: Label
var fusion_summary: Label
var fusion_confirm: Button
var fusion_choices: Dictionary = {}
var fusion_material_label: Label
var fusion_material_art: TextureRect
var fusion_result_label: Label
var fusion_cost_label: Label
var fusion_result_kind: Label
var deck_recipes_open: bool = false
var deck_analysis_open: bool = false
var deck_search: String = ""
var deck_sort: String = "catalog"
var deck_search_field: LineEdit
var deck_opening_key: String = ""
var deck_opening_cache: Dictionary = {}
var saved_opening_key: String = ""
var saved_opening_cache: Dictionary = {}
var hand_position: int = 0
var preview_buttons: Array[Button] = []
var abandon_dialog: ConfirmationDialog
var vfx_cache: Dictionary = {}
var champion: String = "warrior"
var rival: String = "mage"
var status: String = ""
var event_cursor: int = 0
var history_filter: String = "all"
var history_page: int = 0
var history_body: VBoxContainer

func _ready() -> void:
 var config = ConfigFile.new()
 if config.load("user://settings.cfg")==OK:
  var stored_motion: Variant = config.get_value("video","card_motion",true)
  if stored_motion is bool:
   animate_motion = stored_motion
  var stored: Variant = config.get_value("audio","effects",65)
  if stored is int:
   sfx_volume = clampi(stored,0,100)
  var stored_ambience: Variant = config.get_value("audio","ambience",0)
  if stored_ambience is int:
   ambience_volume = clampi(stored_ambience,0,100)
  var stored_music: Variant = config.get_value("audio","music",25)
  if stored_music is int:
   music_volume = clampi(stored_music,0,100)
  var stored_tutorial: Variant = config.get_value("game","tutorial",true)
  if stored_tutorial is bool:
   tutorial_enabled = stored_tutorial
 for i in range(4):
  var voice = AudioStreamPlayer.new()
  voice.name = "SfxVoice%d" % i
  add_child(voice)
  sfx_players.append(voice)
 ambience_player = AudioStreamPlayer.new()
 ambience_player.name = "ArenaAmbience"
 add_child(ambience_player)
 music_player = AudioStreamPlayer.new()
 music_player.name = "DuelMusic"
 add_child(music_player)
 var shade = ColorRect.new()
 shade.color = Color("151b27")
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(shade)
 var margin = MarginContainer.new()
 layout_margin = margin
 margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for edge in ["left","right","top","bottom"]:
  margin.add_theme_constant_override("margin_"+edge,24)
 add_child(margin)
 var scroll = ScrollContainer.new()
 screen_scroll = scroll
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 margin.add_child(scroll)
 root = VBoxContainer.new()
 root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 root.size_flags_vertical = Control.SIZE_EXPAND_FILL
 root.add_theme_constant_override("separation",9)
 scroll.add_child(root)
 profile.load_profile()
 show_selection()

func clear(combat: bool = false) -> void:
 if not combat:
  sync_ambience("")
  sync_music("")
 hand_scroll = null
 screen_mode = "combat" if combat else "menu"
 close_preview()
 screen_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
 # Permite recuperar os controles em telas pequenas ou fontes maiores.
 screen_scroll.scroll_vertical = 0
 root.add_theme_constant_override("separation",3 if combat else 9)
 for edge in ["top","bottom"]:
  layout_margin.add_theme_constant_override("margin_"+edge,8 if combat else 24)
 for child in root.get_children():
  root.remove_child(child)
  child.queue_free()

func line(parent: Node, value: String, size_value: int = 20) -> Label:
 var label = Label.new()
 label.text = value
 label.add_theme_font_size_override("font_size",size_value)
 label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 parent.add_child(label)
 return label

# Rotulos de uma linha nunca devem quebrar letra por letra em um HBox.
# Colunas flexiveis truncam somente quando necessario; o texto completo fica na dica.
func inline_line(parent: Node,value: String,size_value: int = 18,flexible: bool = false) -> Label:
 var label: Label = line(parent,value,size_value)
 label.autowrap_mode = TextServer.AUTOWRAP_OFF
 if flexible:
  label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  label.clip_text = true
  label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
  label.tooltip_text = value
 return label

func action(parent: Node, value: String, callback: Callable, disabled: bool = false) -> Button:
 var b = Button.new()
 b.text = value
 b.custom_minimum_size = Vector2(0,44)
 b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 b.add_theme_font_size_override("font_size",18)
 b.disabled = disabled
 b.pressed.connect(callback)
 parent.add_child(b)
 return b

func show_selection() -> void:
 preparation_context.clear()
 training_story_step = -1
 clear()
 screen_mode = "selection"
 training_active = false
 training_from_draft = false
 training_slot = -1
 training_identity = ""
 training_deck.clear()
 tower_number = 0
 tower_route.clear()
 challenge_active = false
 challenge_valid = false
 campaign_replay = false
 story_transition = ""
 var completed: int = int(profile.data.campaign_step)
 add_campaign_hub(completed)
 var toolbar = HBoxContainer.new()
 toolbar.name = "HubServices"
 toolbar.add_theme_constant_override("separation",8)
 root.add_child(toolbar)
 action(toolbar,"Loja de cartas",show_shop,not profile.readable)
 action(toolbar,"Grimório",open_grimoire.bind("selection","all"))
 action(toolbar,"Campeoes",show_champion_shop,not profile.readable)
 action(toolbar,"Missoes (%d)" % Missions.ready_count(profile.data),show_missions,not profile.readable)
 if not profile.error_message.is_empty():
  line(root,profile.error_message)
 if hub_slot<0 or hub_slot>=profile.data.slots.size():
  hub_slot = 0
  for slot in range(profile.data.slots.size()):
   if not profile.data.slots[slot].is_empty():
    hub_slot = slot
    break
 add_hub_roster(completed)
 var footer = HBoxContainer.new()
 root.add_child(footer)
 action(footer,"Creditos",show_asset_credits)
 action(footer,"Como jogar",show_new_guide)
 action(footer,"Configuracoes",show_new_settings)
 action(footer,"Sair",leave)

# Os dois espacos continuam acessiveis. A selecao so muda a apresentacao.
func switch_hub_slot(slot: int) -> void:
 if screen_mode!="selection" or slot<0 or slot>=profile.data.slots.size():
  return
 hub_slot = slot
 show_selection()

func add_hub_roster(completed: int) -> void:
 var layout = HBoxContainer.new()
 layout.name = "HubRoster"
 layout.add_theme_constant_override("separation",12)
 root.add_child(layout)
 var roster: VBoxContainer = menu_panel(layout,Color("647a91"))
 var roster_panel: Control = roster.get_parent() as Control
 roster_panel.custom_minimum_size.x = 238
 roster_panel.size_flags_stretch_ratio = 0.45
 line(roster,"SEUS CAMPEÕES",20).modulate = Color("d5b575")
 for slot in range(profile.data.slots.size()):
  var member: Dictionary = profile.data.slots[slot]
  var caption: String = "%d | Espaço vazio" % (slot+1)
  if not member.is_empty():
   caption = "%d | %s • Nv. %d" % [slot+1,Champions.CLASS_NAMES[member["class"]],Champions.level_for(int(member.xp))]
  var button: Button = action(roster,caption,switch_hub_slot.bind(slot),slot==hub_slot)
  button.name = "HubSlot%d" % slot
  button.clip_text = true
  button.tooltip_text = caption
  button.add_theme_font_size_override("font_size",17)
  button.add_theme_stylebox_override("normal",card_style(Color("263344"),Color("647a91")))
  button.add_theme_stylebox_override("hover",card_style(Color("34465a"),Color("d5b575")))
  button.add_theme_stylebox_override("disabled",card_style(Color("493d2a"),Color("e4c17b")))
  button.add_theme_color_override("font_disabled_color",Color("fff1d3"))
 line(roster,"Escolha um campeão para preparar o próximo duelo.",15).modulate = Color("aab8c9")
 var body: VBoxContainer = menu_panel(layout,Color("b69a65"))
 body.name = "HubChampionCard"
 var body_panel: Control = body.get_parent() as Control
 body_panel.size_flags_stretch_ratio = 1.55
 var entry: Dictionary = profile.data.slots[hub_slot]
 if entry.is_empty():
  line(body,"ESPAÇO %d | Vazio" % (hub_slot+1),26).modulate = Color("e4c17b")
  line(body,"Crie um campeão para desenvolver sua própria estratégia.",18)
  var create: Button = action(body,"Criar campeão",show_create.bind(hub_slot),not profile.readable)
  create.name = "HubCreate%d" % hub_slot
  return
 var id: String = str(entry["class"])
 var lv: int = Champions.level_for(int(entry.xp))
 var columns = HBoxContainer.new()
 columns.add_theme_constant_override("separation",12)
 body.add_child(columns)
 var portrait = VBoxContainer.new()
 portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 portrait.size_flags_stretch_ratio = 0.75
 portrait.custom_minimum_size.x = 190
 columns.add_child(portrait)
 add_champion_preview(portrait,id,178)
 var info = VBoxContainer.new()
 info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 info.size_flags_stretch_ratio = 1.25
 info.add_theme_constant_override("separation",4)
 columns.add_child(info)
 var hero_name: Label = inline_line(info,"%s | Nível %d/%d" % [Champions.CLASS_NAMES[id],lv,Champions.MAX_LEVEL],24,true)
 hero_name.name = "HubChampionName"
 hero_name.modulate = Color("e4c17b")
 line(info,CLASS_HINTS[id],17)
 var stats: Dictionary = Champions.bonuses(entry.attributes)
 var resources: Label = inline_line(info,"%d HP máximos" % (int(Champions.BASE_HP[id])+int(stats.hp)),18,true)
 resources.name = "HubChampionResources"
 resources.modulate = Color("a7e3d3")
 var progress: Dictionary = DuelResult.level_progress(int(entry.xp))
 var xp = ProgressBar.new()
 xp.name = "HubChampionXP"
 xp.max_value = float(progress.needed)
 xp.value = float(progress.current)
 xp.custom_minimum_size.y = 14
 xp.show_percentage = false
 info.add_child(xp)
 var points: int = Champions.available(entry)
 var xp_label: Label = line(info,"%d XP | %d pontos livres | %s" % [entry.xp,points,"Nível máximo" if bool(progress.maxed) else "%d XP até o próximo nível" % int(progress.remaining)],16)
 xp_label.name = "HubChampionPoints"
 if points>0:
  xp_label.modulate = Color("a8e5ad")
 var legal: bool = Catalog.valid_deck(entry.deck,id,profile.data.collection)
 var deck_label: Label = line(info,"Baralho: %d/20 cartas | %s" % [entry.deck.size(),"Pronto" if legal else "Revisão necessária"],16)
 deck_label.name = "HubDeckStatus"
 deck_label.modulate = Color("a7e3d3") if legal else Color("e6b88a")
 var primary = HBoxContainer.new()
 body.add_child(primary)
 var campaign_button: Button = action(primary,"Rejogar campanha" if completed==Campaign.TOTAL else "Continuar história" if completed>0 else "Iniciar campanha",start_campaign.bind(hub_slot),not profile.readable)
 campaign_button.name = "HubCampaign%d" % hub_slot
 campaign_button.add_theme_stylebox_override("normal",card_style(Color("57482d"),Color("e4c17b")))
 campaign_button.add_theme_stylebox_override("hover",card_style(Color("6c5834"),Color("f7d99c")))
 campaign_button.add_theme_color_override("font_color",Color("fff1d3"))
 if completed==Campaign.TOTAL and Campaign.next_challenge(profile.data.challenges)>0:
  action(primary,"Desafio extra",start_challenge.bind(hub_slot),not profile.readable)
 var controls = HBoxContainer.new()
 body.add_child(controls)
 action(controls,"Evoluir (%d)" % points,show_attributes.bind(hub_slot),not profile.readable)
 action(controls,"Baralho",open_deck_editor.bind(hub_slot),not profile.readable)
 action(controls,"Treinamento",open_training.bind(hub_slot,false),not profile.readable or not legal)
 var remove: Button = action(body,"Apagar campeão",confirm_delete.bind(hub_slot),not profile.readable)
 remove.name = "HubDelete"
 remove.add_theme_color_override("font_color",Color("c59b9b"))
 remove.add_theme_font_size_override("font_size",14)

# Hub apenas mostra o checkpoint confirmado. Nenhum dado narrativo futuro.
func add_campaign_hub(completed: int) -> void:
 var banner: VBoxContainer = menu_panel(root,Color("b69a65"))
 banner.name = "CampaignHub"
 var heading = HBoxContainer.new()
 banner.add_child(heading)
 var title: Label = inline_line(heading,"CARD ROGUE | CAMPANHA",26,true)
 title.modulate = Color("e4c17b")
 var gold: Label = inline_line(heading,"%d OURO" % int(profile.data.gold),19)
 gold.name = "HubGold"
 gold.modulate = Color("e4c17b")
 var current = HBoxContainer.new()
 banner.add_child(current)
 var chapter_title: String = "História concluída" if completed>=Campaign.TOTAL else "Capítulo %d | %s" % [Campaign.chapter(completed),Campaign.CHAPTERS[Campaign.chapter(completed)-1]]
 var chapter: Label = inline_line(current,chapter_title,19,true)
 chapter.name = "HubChapter"
 var track_label: Label = inline_line(current,"%d/%d duelos" % [completed,Campaign.TOTAL],17)
 track_label.name = "HubProgressText"
 var track = ProgressBar.new()
 track.name = "HubProgress"
 track.max_value = float(Campaign.TOTAL)
 track.value = float(completed)
 track.custom_minimum_size.y = 14
 track.show_percentage = false
 var track_style = StyleBoxFlat.new()
 track_style.bg_color = Color("19212b")
 track_style.set_corner_radius_all(4)
 track.add_theme_stylebox_override("background",track_style)
 var fill = StyleBoxFlat.new()
 fill.bg_color = Color("c6a86f")
 fill.set_corner_radius_all(4)
 track.add_theme_stylebox_override("fill",fill)
 banner.add_child(track)
 var detail = HBoxContainer.new()
 banner.add_child(detail)
 var next_label: String = "Campanha concluída. Rejogue ou conclua os desafios extras."
 if completed<Campaign.TOTAL:
  var scene: Dictionary = Campaign.scene(completed)
  next_label = "Próximo confronto: "+str(scene.get("title",""))
 var next_info: Label = inline_line(detail,next_label,15,true)
 next_info.name = "HubNextEncounter"
 var counts: Label = inline_line(detail,"Torres %d/3 | Desafios %d/3" % [profile.data.tower_cleared,profile.data.challenges.size()],15)
 counts.modulate = Color("aab8c9")

func show_create(slot: int) -> void:
 clear()
 line(root,"Criar campeao %d" % (slot+1),32)
 line(root,"Todos comecam no nivel 1. Escolha uma classe desbloqueada.",18)
 var grid = HBoxContainer.new()
 root.add_child(grid)
 for id in ["warrior","mage","hunter","samurai","renegade"]:
  var unlocked: bool = profile.data.unlocked.has(id)
  var body: VBoxContainer = menu_panel(grid,Color("b69a65") if unlocked else Color("596473"))
  add_champion_preview(body,id,130)
  line(body,Champions.CLASS_NAMES[id],22)
  line(body,CLASS_HINTS[id],16)
  line(body,"%d HP base" % Champions.BASE_HP[id],17)
  line(body,unlock_status(id),16)
  action(body,"Escolher" if unlocked else "Bloqueado",create_champion.bind(slot,id),not unlocked or not profile.readable)
 var footer = HBoxContainer.new()
 root.add_child(footer)
 action(footer,"Loja de campeoes",show_champion_shop)
 action(footer,"Cancelar",show_selection)

func create_champion(slot: int,id: String) -> void:
 if profile.create_champion(slot,id):
  hub_slot = slot
 show_selection()

func show_attributes(slot: int) -> void:
 if slot<0 or slot>=2 or profile.data.slots[slot].is_empty():
  show_selection()
  return
 clear()
 screen_mode = "attributes"
 attribute_slot = slot
 attribute_key = ""
 attribute_identity = ""
 var entry: Dictionary = profile.data.slots[slot]
 var hero: String = str(entry["class"])
 var lv: int = Champions.level_for(int(entry.xp))
 var progress: Dictionary = DuelResult.level_progress(int(entry.xp))
 var points: int = Champions.available(entry)
 line(root,"EVOLUÇÃO | %s | Nível %d/%d" % [Champions.CLASS_NAMES[hero],lv,Champions.MAX_LEVEL],30)
 line(root,"%d XP | %d pontos livres | %s" % [entry.xp,points,"Nível máximo" if bool(progress.maxed) else "%d XP para o próximo nível" % progress.remaining],19)
 var overview: VBoxContainer = menu_panel(root,Color("82b9ae"))
 overview.name = "AttributeOverview"
 var stats: Dictionary = Champions.bonuses(entry.attributes)
 line(overview,"%d HP máximos | Capacidade em duelo: %d EN | %d%% crítico" % [int(Champions.BASE_HP[hero])+int(stats.hp),DuelEngine.ENERGY_LIMIT+int(stats.capacity),stats.critical],22).modulate = Color("a7e3d3")
 line(overview,"A energia começa em 3 EN em cada duelo e acumula apenas durante a partida.",15).modulate = Color("aab8c9")
 line(overview,"Dano físico +%d | Mágico +%d | Fusão ofensiva +%d" % [stats.physical,stats.magic,stats.combo],17)
 line(overview,"Bloqueio +%d | Cura direta +%d | Contra-ataque +%d | Esquiva +%d turno(s)" % [stats.shield,stats.heal,stats.counter,stats.dodge_duration],17)
 line(root,"Simule cada investimento antes de confirmar. A distribuição continua permanente; a simulação não gasta pontos.",17)
 if not profile.error_message.is_empty():
  line(root,profile.error_message,18)
 var grid = GridContainer.new()
 grid.name = "AttributeGrid"
 grid.columns = 2
 grid.add_theme_constant_override("h_separation",10)
 grid.add_theme_constant_override("v_separation",10)
 root.add_child(grid)
 for key in Champions.ATTRS:
  var spec: Dictionary = AttributePreview.info(entry,key)
  var body: VBoxContainer = menu_panel(grid,Color("82b9ae") if int(spec.distance)==1 else Color("647a91"))
  body.name = "Attribute_"+key
  line(body,"%s: %d/%d" % [Champions.NAMES[key],spec.current,Champions.ATTR_LIMIT],21)
  line(body,"Atual: "+str(spec.current_text),18).modulate = Color("a7e3d3")
  line(body,AttributePreview.next_note(spec),16).modulate = Color("d5b575") if int(spec.distance)==1 else Color("b5c3d2")
  var button: Button = action(body,"Simular investimento",confirm_attribute.bind(slot,key,entry.id))
  button.name = "Preview_"+key
 var back: Button = action(root,"Voltar ao confronto" if not preparation_context.is_empty() else "Voltar",return_from_preparation)
 back.name = "AttributeReturn"

func confirm_attribute(slot: int,key: String,identity: String) -> void:
 if slot<0 or slot>=2 or key not in Champions.ATTRS:
  return
 var entry: Dictionary = profile.data.slots[slot]
 if entry.is_empty() or str(entry.id)!=identity:
  show_selection()
  return
 var spec: Dictionary = AttributePreview.info(entry,key)
 clear()
 screen_mode = "attribute_confirm"
 attribute_slot = slot
 attribute_key = key
 attribute_identity = identity
 action(root,"Voltar à evolução [Esc]",show_attributes.bind(slot))
 line(root,"SIMULAÇÃO | "+str(Champions.NAMES[key]),30)
 line(root,AttributePreview.NOTES[key],18)
 var body: VBoxContainer = menu_panel(root,Color("82b9ae"))
 body.name = "AttributeComparison"
 line(body,"Atributo %d → %d | %d pontos livres" % [spec.current,spec.next,spec.points],23)
 line(body,"%s → %s" % [spec.current_text,spec.next_text],22).modulate = Color("a7e3d3")
 line(body,AttributePreview.next_note(spec),18).modulate = Color("d5b575")
 if int(spec.distance)>1:
  line(body,"A projeção abaixo mostra o próximo benefício, no atributo %d. O botão investe somente um ponto." % int(spec.milestone),16)
  if int(spec.points)<int(spec.distance):
   line(body,"Você ainda não tem todos os pontos necessários para esse benefício.",16).modulate = Color("e6b88a")
 if int(spec.milestone)<0:
  line(body,"Nenhum benefício adicional até o limite deste atributo.",17).modulate = Color("e6b88a")
 var target: Dictionary = spec.target_attrs
 if key=="energy":
  var capacity: Dictionary = AttributePreview.capacity_preview(entry,target)
  line(root,"FUSÕES DO BARALHO | CAPACIDADE DE ENERGIA",22)
  line(root,"%d/%d receitas dentro da capacidade atual → %d/%d na projeção." % [capacity.current,capacity.total,capacity.future,capacity.total],18)
  for item in capacity.new:
   line(root,"%s (%d EN) | %s" % [item.name,item.cost,item.materials],17).modulate = Color("a7e3d3")
  line(root,"O custo dentro da capacidade não garante energia acumulada nem materiais na mão.",15)
 elif key=="vitality":
  line(root,"O HP inicial acompanha o HP máximo em novos duelos. As cartas não mudam de valor.",18)
 else:
  var samples: Array = AttributePreview.examples(entry,key,target)
  line(root,"IMPACTO NO BARALHO SALVO | %d carta(s) e receita(s)" % samples.size(),22)
  line(root,"Sem este atributo (os demais mantidos) → Atual → Projeção. Valores sem foco, crítico aplicado, efeitos condicionais ou reação adversária.",15)
  if samples.is_empty():
   line(root,"Nenhuma carta ou fusão do baralho atual utiliza este bônus.",18)
  for item in samples:
   var example: VBoxContainer = menu_panel(root,Color("647a91"))
   line(example,str(item.title),18).modulate = Color("f0d39b")
   if not str(item.material).is_empty():
    line(example,str(item.material),15)
   line(example,"%s → %s → %s" % [item.base,item.current,item.target],17).modulate = Color("a7e3d3") if item.current!=item.target else Color("b5c3d2")
 line(root,"A escolha é permanente. A prévia não altera o baralho, o perfil ou os pontos.",17)
 var controls = HBoxContainer.new()
 root.add_child(controls)
 var apply: Button = action(controls,"Confirmar investimento de 1 ponto",apply_attribute.bind(slot,key,identity),not profile.readable or not bool(spec.can_invest))
 apply.name = "ConfirmAttribute"
 if int(spec.milestone)<0:
  apply.tooltip_text = "Este ponto não aumenta o bônus."
 action(controls,"Cancelar",show_attributes.bind(slot))

func apply_attribute(slot: int,key: String,identity: String) -> void:
 if screen_mode!="attribute_confirm" or slot!=attribute_slot or key!=attribute_key or identity!=attribute_identity:
  return
 profile.allocate(slot,key,identity)
 show_attributes(slot)

func confirm_delete(slot: int) -> void:
 var entry: Dictionary = profile.data.slots[slot]
 if entry.is_empty():
  return
 clear()
 line(root,"Apagar "+str(Champions.CLASS_NAMES[entry["class"]])+"?",32)
 line(root,"Todo o XP e todos os atributos deste campeao serao perdidos. O outro espaco nao sera afetado.")
 action(root,"Apagar definitivamente",delete_champion.bind(slot,entry.id))
 action(root,"Cancelar",show_selection)

func delete_champion(slot: int,identity: String) -> void:
 profile.delete_champion(slot,identity)
 show_selection()

# Treinamento usa uma copia isolada, nunca chama save_deck/record_duel.
func training_entry() -> Dictionary:
 if not profile.readable or training_slot<0 or training_slot>=2:
  return {}
 var entry: Dictionary = profile.data.slots[training_slot]
 if entry.is_empty() or str(entry.id)!=training_identity:
  return {}
 return entry

# Apenas o editor vinculado a uma preparacao valida pode ensaiar seu confronto.
func editor_story_step() -> int:
 if preparation_context.is_empty() or not profile.readable or editor_slot<0 or editor_slot>=profile.data.slots.size():
  return -1
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or str(entry.id)!=editor_identity:
  return -1
 if int(preparation_context.get("checkpoint",-1))!=int(profile.data.campaign_step) or int(preparation_context.get("slot",-1))!=editor_slot or str(preparation_context.get("identity",""))!=editor_identity:
  return -1
 var step: int = int(preparation_context.get("step",-1))
 return step if step>=0 and step<Campaign.TOTAL else -1

func open_training(slot: int,from_draft: bool = false,story_practice: bool = false) -> void:
 if playback_busy or training_active or not profile.readable or slot<0 or slot>=2:
  return
 var entry: Dictionary = profile.data.slots[slot]
 if entry.is_empty() or (from_draft and (editor_slot!=slot or editor_identity!=entry.id)):
  return
 var chosen: Array = draft_deck if from_draft else entry.deck
 if not Catalog.valid_deck(chosen,entry["class"],profile.data.collection):
  return
 var story_step: int = -1
 if story_practice:
  if not from_draft or screen_mode!="deck_editor":
   return
  story_step = editor_story_step()
  if story_step<0:
   return
 training_from_draft = from_draft
 training_story_step = story_step
 training_slot = slot
 training_identity = str(entry.id)
 training_deck = chosen.duplicate()
 training_opponent = "warrior" if entry["class"]=="mage" else "mage"
 training_style = "balanced"
 training_recipe_index = 0
 training_seed = int(randi())
 show_training_setup()

# Resolve only the encounter that the player has already reached.
func training_story_enemy(entry: Dictionary) -> Dictionary:
 if entry.is_empty() or training_story_step<0 or training_story_step>=Campaign.TOTAL or preparation_context.is_empty():
  return {}
 if int(preparation_context.step)!=training_story_step or int(preparation_context.checkpoint)!=int(profile.data.campaign_step) or int(preparation_context.slot)!=training_slot or str(preparation_context.identity)!=training_identity:
  return {}
 return Tower.story_encounter(training_story_step,Champions.level_for(int(entry.xp)))

func training_recipes() -> Array:
 var entry: Dictionary = training_entry()
 if entry.is_empty():
  return []
 var cap: int = DuelEngine.ENERGY_LIMIT+int(Champions.bonuses(entry.attributes).capacity)
 return Training.recipes(training_deck,cap)

func show_training_setup() -> void:
 if playback_busy or is_instance_valid(card_preview) or is_instance_valid(abandon_dialog):
  return
 var entry: Dictionary = training_entry()
 if entry.is_empty() or not Catalog.valid_deck(training_deck,entry["class"],profile.data.collection):
  exit_training()
  return
 training_active = false
 clear()
 screen_mode = "training_setup"
 line(root,"ARENA DE TREINAMENTO",32).modulate = Color("82d8cc")
 line(root,"%s | %s | %d cartas" % [Champions.CLASS_NAMES[entry["class"]],"Rascunho nao salvo" if training_from_draft else "Baralho salvo",training_deck.size()],20)
 line(root,"Nenhum custo, XP, ouro, missao ou progresso de campanha. O baralho original permanece intacto.",18)
 var body: VBoxContainer = menu_panel(root,Color("82b9ae"))
 if training_story_step>=0:
  var encounter: Dictionary = training_story_enemy(entry)
  if encounter.is_empty():
   exit_training()
   return
  line(body,"TREINO DO CONFRONTO %d" % (training_story_step+1),24)
  line(body,str(encounter.name),22)
  var encounter_preview: Dictionary = Tower.public_preview(encounter)
  line(body,"Vida inicial: %d HP" % int(encounter_preview.hp),18)
  line(body,str(encounter_preview.tip),17)
  if not encounter.power.is_empty():
   line(body,Campaign.power_description(encounter.power),18)
  line(body,"Mesmo adversário e regras da campanha. Mão aleatória, sem recompensas.",17)
  var story_buttons = HBoxContainer.new()
  root.add_child(story_buttons)
  action(story_buttons,"Iniciar treino",begin_training)
  action(story_buttons,"Voltar ao rascunho" if training_from_draft else "Voltar ao confronto",exit_training)
  return
 line(body,"Adversario",20)
 var opponent = OptionButton.new()
 opponent.name = "TrainingOpponent"
 opponent.custom_minimum_size.y = 44
 var classes: Array = Catalog.DECKS.keys()
 for id in classes:
  opponent.add_item(str(Champions.CLASS_NAMES[id]))
 opponent.select(classes.find(training_opponent))
 opponent.item_selected.connect(select_training_opponent)
 body.add_child(opponent)
 line(body,"Estilo da IA",20)
 var style = OptionButton.new()
 style.name = "TrainingStyle"
 style.custom_minimum_size.y = 44
 for label in Training.STYLE_NAMES:
  style.add_item(label)
 style.select(Training.STYLES.find(training_style))
 style.item_selected.connect(select_training_style)
 body.add_child(style)
 line(body,"Exercicio",20)
 var choices: Array = training_recipes()
 training_recipe_index = clampi(training_recipe_index,0,choices.size())
 var exercise = OptionButton.new()
 exercise.name = "TrainingRecipe"
 exercise.custom_minimum_size.y = 48
 exercise.fit_to_longest_item = false
 exercise.clip_text = true
 exercise.add_item("Duelo livre | Mao aleatoria")
 for recipe in choices:
  exercise.add_item("%s | %s | %d EN" % [recipe.card.name,Catalog.fusion_kind(recipe.card),recipe.card.cost])
 exercise.select(training_recipe_index)
 exercise.item_selected.connect(select_training_recipe)
 body.add_child(exercise)
 if training_recipe_index>0:
  var recipe: Dictionary = choices[training_recipe_index-1]
  line(body,(str(Catalog.DATA[recipe.card.activation].name)+" + " if not str(recipe.card.get("activation","")).is_empty() else "")+"%s + %s" % [Catalog.DATA[recipe.first].name,Catalog.DATA[recipe.second].name],18).modulate = Color("f0d39b")
  line(body,Catalog.describe(recipe.card),17)
  line(body,"Os materiais entram na mao inicial, usando as copias do proprio baralho. Energia ajustada ao custo; acoes de cura comecam com ate 12 HP perdidos. Outras cartas e regras permanecem normais.",16)
 else:
  line(body,"Baralho embaralhado normalmente, cinco cartas iniciais e tres de energia. O rival joga com seu baralho inicial.",16)
 var buttons = HBoxContainer.new()
 root.add_child(buttons)
 action(buttons,"Iniciar treino",begin_training)
 action(buttons,"Voltar sem salvar",exit_training)

func select_training_opponent(index: int) -> void:
 var classes: Array = Catalog.DECKS.keys()
 if training_story_step<0 and screen_mode=="training_setup" and index>=0 and index<classes.size():
  training_opponent = str(classes[index])

func select_training_style(index: int) -> void:
 if training_story_step<0 and screen_mode=="training_setup" and index>=0 and index<Training.STYLES.size():
  training_style = str(Training.STYLES[index])

func select_training_recipe(index: int) -> void:
 if training_story_step>=0 or screen_mode!="training_setup" or index<0 or index>training_recipes().size():
  return
 training_recipe_index = index
 show_training_setup()

func begin_training() -> void:
 if playback_busy or is_instance_valid(card_preview) or is_instance_valid(abandon_dialog):
  return
 if screen_mode!="training_setup" and not (training_active and screen_mode=="combat"):
  return
 var entry: Dictionary = training_entry()
 if entry.is_empty() or not Catalog.valid_deck(training_deck,entry["class"],profile.data.collection) or not Catalog.DECKS.has(training_opponent):
  exit_training()
  return
 var story_practice: bool = training_story_step>=0
 var encounter: Dictionary = training_story_enemy(entry) if story_practice else {}
 if story_practice and encounter.is_empty():
  exit_training()
  return
 var choices: Array = [] if story_practice else training_recipes()
 if training_recipe_index<0 or training_recipe_index>choices.size():
  return
 var recipe: Dictionary = {} if training_recipe_index==0 else choices[training_recipe_index-1]
 var enemy_deck: Array = encounter.deck if story_practice else Catalog.initial_deck(training_opponent,Catalog.new_account_collection())
 var enemy_hp: int = int(encounter.hp) if story_practice else int(Champions.BASE_HP[training_opponent])
 var enemy_attrs: Dictionary = encounter.attributes if story_practice else {}
 var power: Dictionary = encounter.power if story_practice else {}
 var trial = DuelEngine.new()
 if not trial.setup(training_deck,enemy_deck,training_seed,int(Champions.BASE_HP[entry["class"]]),enemy_hp,entry.attributes,enemy_attrs,power):
  return
 if not Training.prepare(trial,recipe):
  return
 # Apenas troca o motor apos todas as validacoes do exercicio.
 game = trial
 training_active = true
 selected_slot = training_slot
 selected_identity = training_identity
 champion = str(entry["class"])
 rival = str(encounter["class"]) if story_practice else training_opponent
 rival_name = str(encounter.name) if story_practice else str(Champions.CLASS_NAMES[rival])
 rival_style = str(encounter.style) if story_practice else training_style
 rival_hint = str(encounter.hint) if story_practice else "Treinamento"
 tower_number = 0
 tower_floor = 0
 tower_route.clear()
 campaign_index = 0
 if story_practice:
  campaign_index = training_story_step
  tower_number = Campaign.chapter(campaign_index)
  tower_floor = Campaign.floor_index(campaign_index)
  tower_route = Campaign.route(tower_number)
  tower_level = Champions.level_for(int(entry.xp))
 challenge_active = false
 challenge_valid = false
 campaign_replay = false
 story_transition = ""
 duel_id = ""
 result_saved = false
 result_receipt.clear()
 earned_xp = 0
 earned_gold = 0
 unlocked_reward = false
 reward_messages.clear()
 event_cursor = 0
 history_filter = "all"
 history_page = 0
 anim_state = ["idle","idle"]
 hand_position = 0
 if is_instance_valid(hand_scroll):
  hand_scroll.scroll_horizontal = 0
 status = "Treino livre. Nenhuma recompensa ou penalidade." if recipe.is_empty() else "Exercicio: "+str(recipe.card.name)+". Abra uma das duas primeiras cartas para fundir."
 if story_practice:
  status = "Treino do confronto. Nenhuma recompensa ou progresso."
 render()

func restart_training(new_seed: bool = false) -> void:
 if not training_active or screen_mode!="combat" or playback_busy or is_instance_valid(card_preview) or is_instance_valid(abandon_dialog):
  return
 if new_seed:
  var previous: int = training_seed
  training_seed = int(randi())
  if training_seed==previous:
   training_seed += 1
 begin_training()

func exit_training() -> void:
 if playback_busy:
  return
 var restore_draft: bool = training_from_draft and editor_slot==training_slot and editor_identity==training_identity and not training_entry().is_empty()
 var restore_story: bool = training_story_step>=0
 if restore_story and editor_story_step()!=training_story_step:
  restore_draft = false
 training_story_step = -1
 training_active = false
 training_from_draft = false
 training_slot = -1
 training_identity = ""
 training_deck.clear()
 if restore_draft:
  show_deck_editor()
 elif restore_story:
  return_from_preparation()
 else:
  show_selection()

func start_campaign(slot: int) -> void:
 if training_active or not select_campaign_champion(slot):
  return
 preparation_context.clear()
 challenge_active = false
 challenge_valid = false
 campaign_replay = int(profile.data.campaign_step)==Campaign.TOTAL
 campaign_index = 0 if campaign_replay else int(profile.data.campaign_step)
 story_transition = Campaign.recap(campaign_index)
 hand_position = 0
 prepare_campaign_scene()

func select_campaign_champion(slot: int) -> bool:
 if not profile.readable or slot<0 or slot>=2:
  return false
 var entry: Dictionary = profile.data.slots[slot]
 if entry.is_empty():
  return false
 selected_slot = slot
 selected_identity = entry.id
 champion = entry["class"]
 return true

func start_challenge(slot: int) -> void:
 if training_active or int(profile.data.campaign_step)!=Campaign.TOTAL or not select_campaign_champion(slot):
  return
 var number: int = Campaign.next_challenge(profile.data.challenges)
 if number==0:
  return
 preparation_context.clear()
 challenge_active = true
 challenge_valid = true
 campaign_replay = false
 campaign_index = Campaign.chapter_start(number)
 story_transition = ""
 prepare_campaign_scene()

# Keep the exact encounter, including replay/challenge and the story recap,
# while the player voluntarily edits the deck or visits the card shop.
func open_story_preparation(destination: String,review_topics: Array = []) -> void:
 if screen_mode!="story" or training_active or not profile.readable or destination not in ["editor","shop","training","attributes"]:
  return
 if selected_slot<0 or selected_slot>=profile.data.slots.size() or campaign_index<0 or campaign_index>=Campaign.TOTAL:
  return
 var entry: Dictionary = profile.data.slots[selected_slot]
 if entry.is_empty() or str(entry.id)!=selected_identity:
  return
 preparation_context = {"slot":selected_slot,"identity":selected_identity,"checkpoint":int(profile.data.campaign_step),"step":campaign_index,"replay":campaign_replay,"challenge":challenge_active,"challenge_valid":challenge_valid,"transition":story_transition}
 if destination=="editor":
  preparation_context["review_topics"] = review_topics.duplicate()
  open_deck_editor(selected_slot)
 elif destination=="shop":
  show_shop()
 elif destination=="attributes":
  show_attributes(selected_slot)
 else:
  if not Catalog.valid_deck(entry.deck,entry["class"],profile.data.collection):
   preparation_context.clear()
   return
  training_story_step = campaign_index
  training_slot = selected_slot
  training_identity = selected_identity
  training_from_draft = false
  training_deck = entry.deck.duplicate()
  training_opponent = "mage"
  training_recipe_index = 0
  training_seed = int(randi())
  show_training_setup()

func return_from_preparation() -> void:
 var context: Dictionary = preparation_context.duplicate(true)
 preparation_context.clear()
 if context.is_empty() or not profile.readable:
  show_selection()
  return
 var slot: int = int(context.slot)
 if int(context.checkpoint)!=int(profile.data.campaign_step) or not select_campaign_champion(slot) or selected_identity!=str(context.identity):
  show_selection()
  return
 campaign_index = int(context.step)
 if campaign_index<0 or campaign_index>=Campaign.TOTAL:
  show_selection()
  return
 campaign_replay = bool(context.replay)
 challenge_active = bool(context.challenge)
 challenge_valid = bool(context.challenge_valid)
 story_transition = str(context.transition)
 hand_position = 0
 prepare_campaign_scene()

func prepare_campaign_scene() -> void:
 if campaign_index<0 or campaign_index>=Campaign.TOTAL:
  show_campaign_end()
  return
 tower_number = Campaign.chapter(campaign_index)
 tower_floor = Campaign.floor_index(campaign_index)
 tower_route = Campaign.route(tower_number)
 tower_level = Champions.level_for(int(profile.data.slots[selected_slot].xp))
 show_story()

func begin_encounter(slot: int) -> void:
 if training_active or screen_mode!="story" or slot<0 or slot>=2 or tower_floor<0 or tower_floor>=tower_route.size():
  return
 var entry: Dictionary = profile.data.slots[slot]
 if entry.is_empty() or entry.id!=selected_identity:
  show_selection()
  return
 selected_slot = slot
 selected_identity = entry.id
 champion = entry["class"]
 rival = "warrior" if champion=="mage" else "mage"
 var enemy_deck: Array = Catalog.DECKS[rival]
 var enemy_hp: int = int(Champions.BASE_HP[rival])
 var enemy_attrs: Dictionary = {}
 var power: Dictionary = {}
 rival_name = Champions.CLASS_NAMES[rival]
 rival_style = "balanced"
 rival_hint = "Combate livre"
 if tower_number>0:
  var encounter: Dictionary = Tower.story_encounter(campaign_index,tower_level)
  enemy_deck = encounter.deck
  enemy_hp = encounter.hp
  enemy_attrs = encounter.attributes
  rival_name = encounter.name
  rival_style = encounter.style
  rival_hint = encounter.hint
  power = encounter.get("power",{})
 if not game.setup(entry.deck,enemy_deck,randi(),int(Champions.BASE_HP[champion]),enemy_hp,entry.attributes,enemy_attrs,power):
  show_selection()
  return
 duel_id = Crypto.new().generate_random_bytes(16).hex_encode()
 result_saved = false
 result_receipt.clear()
 earned_xp = 0
 earned_gold = 0
 unlocked_reward = false
 reward_messages.clear()
 status = "Estilo inimigo: "+rival_hint+". Escolha sua jogada."
 event_cursor = 0
 history_filter = "all"
 history_page = 0
 anim_state = ["idle","idle"]
 render()

func save_result() -> void:
 if game.winner==-1 or result_saved:
  return
 # Nunca envia resultados de treino ao perfil, inclusive derrotas elegiveis.
 if training_active:
  result_receipt.clear()
  earned_xp = 0
  earned_gold = 0
  unlocked_reward = false
  reward_messages.clear()
  result_saved = true
  return
 var eligible_loss: bool = game.round_number>=3 and int(game.sides[0].damage_dealt)>=15
 var before: Dictionary = profile.data.duplicate(true)
 var old_gold: int = int(before.gold)
 var already_unlocked: bool = before.unlocked.has("renegade")
 var meets: bool = challenge_valid
 if challenge_active:
  var prepared: int = 0
  for event in game.events:
   if event.type=="prepared" and int(event.side)==0:
    prepared += 1
  meets = challenge_valid and game.winner==0 and Champions.challenge_met(tower_number,game.round_number,int(game.sides[0].hp),int(game.sides[0].max_hp),prepared)
 var checkpoint: int = campaign_index if not challenge_active and not campaign_replay else -1
 var result: int = profile.record_duel(selected_slot,selected_identity,duel_id,game.winner==0,eligible_loss,Campaign.reward_tower(campaign_index),Campaign.reward_floor(campaign_index),challenge_active and meets and Campaign.is_chapter_end(campaign_index),checkpoint)
 if result>=0:
  challenge_valid = meets
  reward_messages.assign(profile.last_awards)
  result_receipt = DuelResult.receipt(before,profile.data,selected_slot,reward_messages)
  unlocked_reward = not already_unlocked and profile.data.unlocked.has("renegade")
  earned_xp = int(result_receipt.get("xp",result))
  earned_gold = int(profile.data.gold)-old_gold
  result_saved = true

func description(id: String) -> String:
 return Catalog.describe(game.effective_card(0,id))

func render() -> void:
 if is_instance_valid(hand_scroll):
  hand_position = hand_scroll.scroll_horizontal
 clear(true)
 tutorial_button = null
 sync_ambience(DuelAudio.ambience_for(tower_number) if game.winner==-1 else "")
 sync_music(DuelMusic.track_for(Campaign.rank(campaign_index) if tower_number>0 else "CONFRONTO",game.winner))
 arena_actors.clear()
 arena_bars.clear()
 arena_hp_texts.clear()
 arena_turn_label = null
 boss_power_label = null
 boss_power_marker = null
 boss_power_shown = game.enemy_power_used
 energy_bars.clear()
 energy_labels.clear()
 hand_summary = null
 status_labels.clear()
 if game.winner!=-1:
  save_result()
  render_duel_result()
  return
 var view: Dictionary = game.view_for(0)
 var own: Dictionary = view.own
 var enemy: Dictionary = view.opponent
 var header = HBoxContainer.new()
 root.add_child(header)
 var heading: String = "TREINO | Sem recompensas | Rodada %d" % game.round_number if training_active else "DUELO | Rodada %d" % game.round_number
 if tower_number>0:
  heading = "CAPITULO %d | Duelo %d/%d | Rodada %d" % [tower_number,tower_floor+1,Campaign.chapter_size(tower_number),game.round_number]
  var visual: Dictionary = BossVisual.profile(campaign_index)
  if not visual.is_empty():
   add_chapter_crest(header,visual,30)
   heading += " | "+str(visual.rank)
  if challenge_active:
   heading += " | Desafio "+("ativo" if challenge_valid else "falhou")
  if training_active:
   heading = "TREINO | "+heading
 var title_label: Label = inline_line(header,heading,16,true)
 title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 if challenge_active:
  title_label.tooltip_text = str(Champions.CHALLENGE_RULES[tower_number])
  title_label.text += " | "+("Meta ativa" if challenge_valid else "Meta falhou")
 if not game.enemy_power.is_empty():
  boss_power_label = inline_line(header,BossVisual.power_text(game.enemy_power,boss_power_shown),12)
  boss_power_label.name = "BossPowerState"
  boss_power_label.tooltip_text = BossVisual.power_hint(game.enemy_power,boss_power_shown)
 add_combat_hud(own,enemy)
 add_arena(own,enemy)
 combat_caption = inline_line(root,status,12,true)
 combat_caption.name = "CombatFeedback"
 combat_caption.custom_minimum_size.y = 18
 combat_caption.max_lines_visible = 1
 combat_caption.modulate = Color("ded7bf")
 add_reaction_fields(own,enemy)
 var hand_header = HBoxContainer.new()
 root.add_child(hand_header)
 var available: int = playable_fusion_pairs()
 var pair_label: String = "1 par jogável" if available==1 else "%d pares jogáveis" % available
 hand_summary = inline_line(hand_header,"MÃO %d/7 | %s" % [own.hand.size(),pair_label],16,true)
 hand_summary.name = "HandSummary"
 hand_summary.modulate = Color("f0d39b") if available>0 else Color("b3bacb")
 hand_summary.tooltip_text = "Combos com abertura própria ou fusões com iniciador específico e dois materiais."
 var turn_budget: String = "Ataque: "+("gasto" if own.attacked else "livre")+" | Ação: "+("gasta" if own.action_used else "livre")
 var attack_label: Label = inline_line(hand_header,turn_budget if game.active==0 else "Aguarde seu turno",14)
 attack_label.name = "TurnBudget"
 attack_label.modulate = Color("a0a8b8") if game.active!=0 or (own.attacked and own.action_used) else Color("f0d39b")
 var seal_index: int = -1
 for i in range(own.hand.size()):
  if Catalog.is_fusion_activator(str(own.hand[i])) and seal_has_recipe(i,true):
   seal_index = i
   break
 var seal_id: String = str(own.hand[seal_index]) if seal_index>=0 else ""
 var seal_shortcut: Button = action(hand_header,"FUSÃO",show_card_preview.bind(seal_index,seal_id),playback_busy or seal_index<0)
 seal_shortcut.name = "FusionShortcut"
 seal_shortcut.custom_minimum_size = Vector2(100,28)
 seal_shortcut.size_flags_horizontal = Control.SIZE_SHRINK_END
 seal_shortcut.add_theme_font_size_override("font_size",14)
 seal_shortcut.add_theme_stylebox_override("normal",Presentation.skin("gold",card_style(Color("57482d"),Color("e4c17b"))))
 seal_shortcut.add_theme_stylebox_override("hover",Presentation.skin("gold",card_style(Color("6c5834"),Color("f7d99c")),Color(1.12,1.12,1.12)))
 seal_shortcut.tooltip_text = "Ativar uma carta de fusão específica que esteja na mão."
 var back_card: Button = action(hand_header,"<",scroll_hand.bind(-1))
 back_card.custom_minimum_size = Vector2(36,28)
 back_card.size_flags_horizontal = Control.SIZE_SHRINK_END
 back_card.add_theme_font_size_override("font_size",12)
 var next_card: Button = action(hand_header,">",scroll_hand.bind(1))
 next_card.custom_minimum_size = Vector2(36,28)
 next_card.size_flags_horizontal = Control.SIZE_SHRINK_END
 next_card.add_theme_font_size_override("font_size",12)
 hand_scroll = ScrollContainer.new()
 hand_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
 hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 hand_scroll.custom_minimum_size.y = HAND_CARD_SIZE.y+14
 hand_scroll.size_flags_vertical = Control.SIZE_FILL
 root.add_child(hand_scroll)
 var hand = HBoxContainer.new()
 hand.name = "HandCards"
 hand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 hand.alignment = BoxContainer.ALIGNMENT_CENTER
 hand.add_theme_constant_override("separation",HAND_CARD_GAP)
 hand_scroll.add_child(hand)
 for i in range(own.hand.size()):
  add_hand_card(hand,i,str(own.hand[i]))
 if own.hand.is_empty():
  var empty_label: Label = inline_line(hand,"SEM CARTAS NA MÃO",16,true)
  empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
  empty_label.modulate = Color("8492a4")
 hand_scroll.set_deferred("scroll_horizontal",hand_position)
 var controls = HBoxContainer.new()
 root.add_child(controls)
 var end_turn_button: Button = action(controls,"Encerrar turno [Espaço]",enemy_turn,playback_busy or game.active!=0)
 end_turn_button.name = "EndTurn"
 end_turn_button.custom_minimum_size.y = 44
 end_turn_button.size_flags_stretch_ratio = 1.6
 end_turn_button.add_theme_stylebox_override("normal",Presentation.skin("gold",card_style(Color("57482d"),Color("e4c17b")),Color.WHITE))
 end_turn_button.add_theme_stylebox_override("hover",Presentation.skin("gold",card_style(Color("6c5834"),Color("f7d99c")),Color(1.12,1.12,1.12)))
 end_turn_button.add_theme_stylebox_override("pressed",Presentation.skin("gold",card_style(Color("403521"),Color("c9a766")),Color(0.8,0.8,0.8)))
 end_turn_button.add_theme_stylebox_override("disabled",Presentation.skin("steel",card_style(Color("252a32"),Color("485161")),Color(0.55,0.55,0.55)))
 end_turn_button.add_theme_color_override("font_color",Color("fff1d3"))
 end_turn_button.tooltip_text = "Encerra seu turno e passa a vez ao adversário."
 tutorial_button = action(controls,"Como jogar",show_tutorial_help,playback_busy)
 tutorial_button.name = "TutorialHelp"
 tutorial_button.clip_text = true
 if training_active:
  action(controls,"Reiniciar treino",restart_training.bind(false),playback_busy)
 add_history_button(controls)
 action(controls,"Sair do treino" if training_active else "Sair do duelo",leave,playback_busy)
 for button in controls.get_children():
  if button is Button:
   button.add_theme_font_size_override("font_size",15 if button==end_turn_button else 14)
   button.clip_text = true
 refresh_tutorial_hint()

# Conta pares fisicos, nao o numero de cartas que possuem um parceiro.
func playable_fusion_pairs() -> int:
 if game.sides.size()!=2 or game.active!=0 or game.winner!=-1:
  return 0
 var pairs: Dictionary = {}
 for i in range(game.sides[0].hand.size()):
  for partner in game.fusion_partners(0,i):
   var j: int = int(partner)
   pairs["%d:%d" % [mini(i,j),maxi(i,j)]] = true
 return pairs.size()

func add_history_button(parent: Node) -> Button:
 var button: Button = action(parent,"Histórico [H]",show_duel_history,playback_busy)
 button.name = "DuelHistory"
 button.clip_text = true
 return button

func public_duel_result() -> Dictionary:
 return DuelResult.summary(game.view_for(0),public_duel_history(),training_active,result_saved,result_receipt)

func render_duel_result() -> void:
 # Mantem screen_mode combat para historico, Esc e rotas de continuacao.
 # A reproducao terminou; nao ha mais mao, jogada ou animacao a processar.
 arena_layer = null
 combat_caption = null
 root.add_theme_constant_override("separation",8)
 var report: Dictionary = public_duel_result()
 var won: bool = int(report.winner)==0
 var edge: Color = Color("82b9ae") if won else Color("bf777c")
 var banner: VBoxContainer = menu_panel(root,edge)
 banner.name = "DuelResult"
 var banner_row = HBoxContainer.new()
 banner.add_child(banner_row)
 if tower_number>0:
  var visual: Dictionary = BossVisual.profile(campaign_index)
  if not visual.is_empty():
   add_chapter_crest(banner_row,visual,58)
 var headline = VBoxContainer.new()
 headline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 banner_row.add_child(headline)
 line(headline,"VITÓRIA" if won else "DERROTA",34).modulate = edge
 var context: String = "Arena de treinamento" if training_active else ("Desafio extra" if challenge_active else ("Repetição da campanha" if campaign_replay else "Campanha"))
 if tower_number>0:
  context += " | Capítulo %d • Duelo %d/%d" % [tower_number,tower_floor+1,Campaign.chapter_size(tower_number)]
 line(headline,"%s | %s | Rodada %d" % [context,rival_name,report.rounds],17)
 var comparison = HBoxContainer.new()
 comparison.add_theme_constant_override("separation",10)
 root.add_child(comparison)
 for side in range(2):
  add_result_fighter(comparison,side,report.fighters[side])
 var rewards: VBoxContainer = menu_panel(root,Color("b69a65"))
 rewards.name = "DuelRewards"
 match str(report.reward_state):
  "training":
   line(rewards,"TREINAMENTO | Sem recompensas",22).modulate = Color("82d8cc")
   line(rewards,"XP, ouro, missões e progresso da história permanecem intactos.",17)
  "confirmed":
   add_result_receipt(rewards,report.receipt)
  _:
   line(rewards,"RECOMPENSAS PENDENTES",22).modulate = Color("e6b88a")
   line(rewards,"Não foi possível confirmar o salvamento. Tente novamente antes de sair ou avançar.",17)
   if not profile.error_message.is_empty():
    line(rewards,profile.error_message,16)
 var controls = HBoxContainer.new()
 root.add_child(controls)
 if training_active:
  action(controls,"Repetir treino",restart_training.bind(false))
  action(controls,"Nova mão",restart_training.bind(true))
  action(controls,"Configurar",show_training_setup)
 elif not result_saved:
  var retry: Button = action(controls,"Tentar salvar novamente",render)
  retry.name = "RetryResultSave"
 elif won:
  action(controls,"Continuar desafio" if challenge_active else "Continuar história",next_campaign_scene)
 elif not challenge_active:
  action(controls,"Tentar novamente",retry_campaign_scene)
 add_history_button(controls)
 var exit_label: String = "Voltar aos campeões"
 if training_active:
  exit_label = "Voltar ao rascunho" if training_from_draft else ("Voltar ao confronto" if training_story_step>=0 else "Sair do treino")
 action(controls,exit_label,leave,not result_saved)
 for child in controls.get_children():
  if child is Button:
   child.add_theme_font_size_override("font_size",16)
   child.clip_text = true
 var review: Array = DuelResult.tactical_review(report)
 if not review.is_empty():
  var tips: VBoxContainer = menu_panel(root,Color("82b9ae"))
  tips.name = "ResultTacticalReview"
  line(tips,"O QUE EXPERIMENTAR NA PRÓXIMA TENTATIVA",18).modulate = Color("82d8cc")
  for item in review:
   line(tips,str(item.label),16)
  if result_saved and tower_number>0 and (not challenge_active or training_story_step>=0) and (not training_active or training_story_step>=0) and not DeckAnalysis.review_topics(review).is_empty():
   var consult: Button = action(tips,"Consultar cartas úteis",open_review_editor)
   consult.name = "ResultReviewDeck"

func open_review_editor() -> void:
 if screen_mode!="combat" or playback_busy or is_instance_valid(card_preview) or is_instance_valid(abandon_dialog) or not result_saved or game.winner!=1 or not profile.readable or tower_number<=0:
  return
 if training_active and training_story_step<0:
  return
 if challenge_active and not training_active:
  return
 var topics: Array[String] = DeckAnalysis.review_topics(DuelResult.tactical_review(public_duel_result()))
 if topics.is_empty():
  return
 var old_step: int = campaign_index
 var old_slot: int = selected_slot
 var old_identity: String = selected_identity
 if training_active and training_from_draft:
  exit_training()
  if screen_mode=="deck_editor" and editor_story_step()==old_step and editor_slot==old_slot and editor_identity==old_identity:
   preparation_context["review_topics"] = topics.duplicate()
   deck_search = ""
   set_filter("tactical",true)
  return
 if training_active:
  exit_training()
 else:
  retry_campaign_scene()
 if screen_mode=="story" and campaign_index==old_step and selected_slot==old_slot and selected_identity==old_identity:
  open_story_preparation("editor",topics)

func add_result_fighter(parent: Node,side: int,stats: Dictionary) -> void:
 var tint: Color = Color("82b9ae") if side==0 else Color("bf777c")
 var body: VBoxContainer = menu_panel(parent,tint)
 body.name = "ResultFighter%d" % side
 line(body,"VOCÊ | "+str(Champions.CLASS_NAMES[champion]) if side==0 else "INIMIGO | "+rival_name,19).modulate = tint
 var hp: Label = line(body,"%d / %d HP restantes | %d EN" % [stats.hp,stats.max_hp,stats.energy],22)
 hp.name = "ResultHP"
 var bar = ProgressBar.new()
 bar.name = "ResultHPBar"
 bar.max_value = float(stats.max_hp)
 bar.value = float(stats.hp)
 bar.show_percentage = false
 bar.custom_minimum_size.y = 15
 var fill = StyleBoxFlat.new()
 fill.bg_color = tint
 bar.add_theme_stylebox_override("fill",fill)
 body.add_child(bar)
 var loss: Label = line(body,"HP perdido: %d | %d golpes • %d efeitos • %d outros" % [stats.loss,stats.direct_damage,stats.status_damage,stats.other_loss],16)
 loss.name = "ResultLoss"
 line(body,"Bloqueou %d de dano | Recuperou %d HP" % [stats.blocked,stats.healed],16)
 line(body,"%d ataques | %d ações | %d fusões reveladas" % [stats.attacks,stats.actions,stats.fusions],16)
 line(body,"Armadilhas: %d preparadas | %d ativadas" % [stats.prepared,stats.revealed],15)

func add_result_receipt(parent: Node,receipt: Dictionary) -> void:
 line(parent,"RECOMPENSAS CONFIRMADAS",21).modulate = Color("d5b575")
 var gain: Label = line(parent,"+%d XP     +%d ouro  |  Saldo: %d ouro" % [receipt.xp,receipt.gold,receipt.gold_after],25)
 gain.name = "ResultGain"
 var progress: Dictionary = DuelResult.level_progress(int(receipt.xp_after))
 var level: Label = line(parent,"Nível %d → %d | %d pontos livres" % [receipt.level_before,receipt.level_after,receipt.points],17)
 level.name = "ResultLevel"
 if int(receipt.level_after)>int(receipt.level_before):
  level.modulate = Color("a8e5ad")
 var xp = ProgressBar.new()
 xp.name = "ResultXPBar"
 xp.max_value = float(progress.needed)
 xp.value = float(progress.current)
 xp.custom_minimum_size.y = 16
 xp.show_percentage = false
 parent.add_child(xp)
 line(parent,"Nível máximo alcançado." if bool(progress.maxed) else "Faltam %d XP para o próximo nível." % int(progress.remaining),15)
 if int(receipt.campaign_after)>int(receipt.campaign_before):
  line(parent,"História: %d/%d confrontos concluídos." % [receipt.campaign_after,Campaign.TOTAL],17).modulate = Color("a8e5ad")
 if tower_number>0 and game.winner==0 and Campaign.is_chapter_end(campaign_index):
  line(parent,"Capítulo concluído!",18).modulate = Color("d5b575")
 if challenge_active:
  line(parent,"Meta do confronto cumprida." if challenge_valid else "Meta do desafio não cumprida.",16)
 for id in receipt.unlocked:
  line(parent,"Campeão desbloqueado: "+str(id),17).modulate = Color("d5b575")
 for id in receipt.challenges:
  line(parent,"Desafio %d concluído." % int(id),17).modulate = Color("d5b575")
 for card in receipt.cards:
  var row = HBoxContainer.new()
  parent.add_child(row)
  add_icon(row,str(card.id),32)
  line(row,"Carta recebida: %s ×%d" % [card.name,card.count],17).modulate = Color("d5b575")
 # Mensagens de conversao em ouro nao aparecem como novas cartas.
 for message in receipt.awards:
  if str(message).contains(" convertido em "):
   line(parent,str(message),15).modulate = Color("cbbd99")

func card_style(bg: Color,edge: Color) -> StyleBoxFlat:
 var style = StyleBoxFlat.new()
 style.bg_color = bg
 style.border_color = edge
 style.set_border_width_all(2)
 style.set_corner_radius_all(6)
 style.content_margin_left = 6
 style.content_margin_right = 6
 style.content_margin_top = 5
 style.content_margin_bottom = 5
 return style

# Os estilos das duas faixas nao usam a margem vertical dos paineis de menu.
func board_slot_style(bg: Color,edge: Color) -> StyleBoxFlat:
 var style: StyleBoxFlat = card_style(bg,edge)
 style.content_margin_top = 0
 style.content_margin_bottom = 0
 style.set_corner_radius_all(3)
 return style

func add_reaction_fields(own: Dictionary,enemy: Dictionary) -> void:
 var fields = VBoxContainer.new()
 fields.name = "ReactionFields"
 fields.add_theme_constant_override("separation",0)
 root.add_child(fields)
 # Tabuleiro espelhado: zona rival acima, zona do jogador abaixo.
 for side in [1,0]:
  var slots = HBoxContainer.new()
  slots.name = "OwnTraps" if side==0 else "EnemyTraps"
  slots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  fields.add_child(slots)
  var trap_label: Label = inline_line(slots,"VOCÊ %d/3" % own.field.size() if side==0 else "RIVAL %d/3" % int(enemy.field_count),12)
  trap_label.custom_minimum_size.x = 105
  trap_label.modulate = Color("78c9f4") if side==0 else Color("e0a5a5")
  trap_label.tooltip_text = "Armadilhas preparadas; apenas as suas podem ser inspecionadas."
  for i in range(3):
   var occupied: bool = i<own.field.size() if side==0 else i<int(enemy.field_count)
   var node_name: String = "TrapSlot%d" % i
   if occupied and side==0:
    var entry: Dictionary = own.field[i]
    var prepared: Dictionary = Catalog.field_card(entry)
    var fused: bool = not str(entry.get("material","")).is_empty()
    var duration: String = "ATE ATIVAR" if int(entry.remaining)==0 else "%d T" % int(entry.remaining)
    var button = Button.new()
    button.name = node_name
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.custom_minimum_size = Vector2(0,24)
    button.clip_text = true
    button.text = "%s%s | %s" % ["F | " if fused else "",prepared.name,duration]
    button.tooltip_text = Catalog.describe(prepared)
    button.add_theme_font_size_override("font_size",11)
    var edge: Color = Color("d5b575") if fused else Color("9076bc")
    button.add_theme_stylebox_override("normal",Presentation.skin("gold" if fused else "steel",board_slot_style(Color("362c40") if fused else Color("30243e"),edge)))
    button.add_theme_stylebox_override("hover",board_slot_style(Color("453853"),edge.lightened(0.18)))
    button.add_theme_stylebox_override("pressed",board_slot_style(Color("252039"),edge))
    button.add_theme_stylebox_override("focus",board_slot_style(Color("453853"),edge.lightened(0.18)))
    button.add_theme_stylebox_override("disabled",board_slot_style(Color("252039"),Color("596473")))
    button.pressed.connect(show_prepared_reaction.bind(i))
    slots.add_child(button)
   else:
    var slot = PanelContainer.new()
    slot.name = node_name
    slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    slot.custom_minimum_size = Vector2(0,24)
    slot.add_theme_stylebox_override("panel",Presentation.skin("frame",board_slot_style(Color("30243e") if occupied else Color("1a212b"),Color("9076bc") if occupied else Color("394252")),Color(0.85,0.85,0.95) if occupied else Color(0.55,0.55,0.55)))
    slots.add_child(slot)
    var value: String = "? | Oculta" if occupied else "Vazio"
    var slot_label: Label = inline_line(slot,value,11,true)
    slot_label.tooltip_text = value
    slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    slot_label.max_lines_visible = 1
  var state: Dictionary = own if side==0 else enemy
  var pile: Label = inline_line(slots,"MONTE %d | LIXO %d" % [int(state.draw_count),int(state.discard_count)],11)
  pile.custom_minimum_size.x = 132
  pile.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
  pile.modulate = Color("b7c6da")

# Somente armadilhas do jogador podem ser inspecionadas; sem custo ou mudanca de estado.
# Consulta no mesmo modal das cartas. Nao executa jogadas ou modifica o perfil.
func public_duel_history() -> Dictionary:
 return DuelHistory.build(game.events,event_cursor,int(game.winner))

func show_duel_history() -> void:
 if screen_mode!="combat" or playback_busy or game.sides.size()!=2 or is_instance_valid(abandon_dialog) or is_instance_valid(card_preview):
  return
 lock_preview_buttons(root)
 var overlay = ColorRect.new()
 overlay.color = Color(0.035,0.045,0.07,0.94)
 overlay.mouse_filter = Control.MOUSE_FILTER_STOP
 overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card_preview = overlay
 add_child(overlay)
 var panel = PanelContainer.new()
 panel.name = "DuelHistoryPanel"
 panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 var half_width: float = minf(520.0,maxf(120.0,size.x*0.5-20.0))
 var half_height: float = minf(320.0,maxf(100.0,size.y*0.5-16.0))
 panel.offset_left = -half_width
 panel.offset_right = half_width
 panel.offset_top = -half_height
 panel.offset_bottom = half_height
 panel.add_theme_stylebox_override("panel",card_style(Color("202a36"),Color("91b8ce")))
 overlay.add_child(panel)
 var body = VBoxContainer.new()
 body.add_theme_constant_override("separation",6)
 panel.add_child(body)
 line(body,"HISTÓRICO DO DUELO",25).modulate = Color("a5d1e5")
 var heading = HBoxContainer.new()
 body.add_child(heading)
 inline_line(heading,"Filtrar:",16)
 var filter = OptionButton.new()
 filter.name = "HistoryFilter"
 filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 filter.custom_minimum_size.y = 40
 for name_value in DuelHistory.FILTER_NAMES:
  filter.add_item(name_value)
 filter.select(maxi(0,DuelHistory.FILTERS.find(history_filter)))
 filter.item_selected.connect(select_history_filter)
 heading.add_child(filter)
 history_body = VBoxContainer.new()
 history_body.name = "HistoryBody"
 history_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
 history_body.add_theme_constant_override("separation",5)
 body.add_child(history_body)
 refresh_history_panel()
 action(body,"Fechar [Esc]",close_preview).grab_focus()

func select_history_filter(index: int) -> void:
 if not is_instance_valid(history_body) or index<0 or index>=DuelHistory.FILTERS.size():
  return
 history_filter = str(DuelHistory.FILTERS[index])
 history_page = 0
 refresh_history_panel()

func move_history_page(delta: int) -> void:
 if not is_instance_valid(history_body):
  return
 history_page += delta
 refresh_history_panel()

func refresh_history_panel() -> void:
 if not is_instance_valid(history_body) or not is_instance_valid(card_preview) or not card_preview.has_node("DuelHistoryPanel"):
  return
 for child in history_body.get_children():
  history_body.remove_child(child)
  child.queue_free()
 var report: Dictionary = public_duel_history()
 var summary = HBoxContainer.new()
 summary.add_theme_constant_override("separation",10)
 history_body.add_child(summary)
 for side in range(2):
  var stats: Dictionary = report.totals[side]
  var column: VBoxContainer = menu_panel(summary,Color("72ab8d") if side==0 else Color("bf6967"))
  inline_line(column,DuelHistory.actor_name(side).to_upper(),16).modulate = Color("e1f0dc") if side==0 else Color("ffe1d5")
  var health: Label = line(column,"HP perdido %d | Bloqueado %d | Curado %d" % [DuelHistory.hp_lost(stats),stats.blocked,stats.healed],15)
  health.name = "HealthTotals"
  health.tooltip_text = "Perda de HP inclui golpes, efeitos, fadiga e sacrifício; não é apenas dano do adversário."
  var cards: Label = line(column,"Ataques %d | Ações %d | Fusões reveladas %d" % [stats.attacks,stats.actions,stats.fusions],14)
  cards.name = "CardTotals"
  line(column,"Armadilhas: %d preparadas | %d ativadas" % [stats.prepared,stats.revealed],14)
 var filtered_rows: Array = DuelHistory.filtered(report.rows,history_filter)
 var page: Dictionary = DuelHistory.page(filtered_rows,history_page)
 history_page = int(page.index)
 var scroll = ScrollContainer.new()
 scroll.name = "HistoryScroll"
 scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 history_body.add_child(scroll)
 var entries = VBoxContainer.new()
 entries.name = "HistoryEntries"
 entries.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 scroll.add_child(entries)
 if page.rows.is_empty():
  line(entries,"Nenhum acontecimento neste filtro.",18)
 for item in page.rows:
  var tint: Color = Color("8abda9") if int(item.side)==0 else (Color("d3a0a0") if int(item.side)==1 else Color("9fb6ce"))
  var entry: VBoxContainer = menu_panel(entries,tint)
  entry.name = "Event%d" % int(item.sequence)
  var title: Label = line(entry,"#%d | %s" % [item.sequence,item.title],17)
  title.modulate = tint
  if not str(item.detail).is_empty():
   line(entry,str(item.detail),15)
 var navigation = HBoxContainer.new()
 history_body.add_child(navigation)
 action(navigation,"Mais antigos",move_history_page.bind(1),history_page>=int(page.pages)-1)
 var pagination: Label = inline_line(navigation,"%d/%d | %d registros" % [history_page+1,page.pages,page.count],15,true)
 pagination.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 action(navigation,"Mais recentes",move_history_page.bind(-1),history_page<=0)
 line(history_body,"Apenas eventos já apresentados. A identidade de armadilhas não reveladas permanece oculta.",13).modulate = Color("b4c2d0")

func show_prepared_reaction(index: int) -> void:
 if screen_mode!="combat" or playback_busy or is_instance_valid(abandon_dialog) or game.sides.size()!=2 or index<0 or index>=game.sides[0].field.size():
  return
 close_preview()
 lock_preview_buttons(root)
 var entry: Dictionary = game.sides[0].field[index]
 var prepared: Dictionary = Catalog.field_card(entry)
 var overlay = ColorRect.new()
 overlay.color = Color(0.035,0.045,0.07,0.94)
 overlay.mouse_filter = Control.MOUSE_FILTER_STOP
 overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card_preview = overlay
 add_child(overlay)
 var panel = PanelContainer.new()
 panel.name = "PreparedReaction"
 panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 var half_width: float = minf(380.0,maxf(120.0,size.x*0.5-20.0))
 var half_height: float = minf(240.0,maxf(100.0,size.y*0.5-16.0))
 panel.offset_left = -half_width
 panel.offset_right = half_width
 panel.offset_top = -half_height
 panel.offset_bottom = half_height
 panel.add_theme_stylebox_override("panel",card_style(Color("322b45"),Color("d5b575") if entry.has("material") else Color("9076bc")))
 overlay.add_child(panel)
 var body = VBoxContainer.new()
 body.add_theme_constant_override("separation",8)
 panel.add_child(body)
 var scroll = ScrollContainer.new()
 scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 body.add_child(scroll)
 var details = VBoxContainer.new()
 details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 scroll.add_child(details)
 line(details,"ARMADILHA PREPARADA",17).modulate = Color("b39bdc")
 var title: Label = line(details,str(prepared.name),25)
 title.name = "PreparedName"
 var materials = HBoxContainer.new()
 details.add_child(materials)
 var ids: Array = [entry.id]
 if entry.has("material"):
  ids.append(entry.material)
 for id in ids:
  var column = VBoxContainer.new()
  column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  materials.add_child(column)
  add_card_art(column,str(id),58)
  inline_line(column,str(Catalog.DATA[id].name),15,true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 line(details,"Restam: "+("ate ativar" if int(entry.remaining)==0 else "%d turno(s)" % int(entry.remaining)),17)
 line(details,Catalog.describe(prepared),18)
 line(details,"Esta armadilha ja foi preparada. A consulta nao modifica o duelo.",15)
 action(body,"Fechar [Esc]",close_preview).grab_focus()

func card_icon_path(id: String) -> String:
 return CardVisual.art_path(id,Catalog.DATA[id])

# The same real card face in collection, market and duel inspection.
func add_display_card(parent: Node,id: String) -> Control:
 var holder = CenterContainer.new()
 holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 parent.add_child(holder)
 var tile = Control.new()
 tile.custom_minimum_size = HAND_CARD_SIZE
 holder.add_child(tile)
 var card: Dictionary = Catalog.DATA[id]
 var path: String = card_icon_path(id)
 CardVisual.make_face(tile,id,card,load(path) as Texture2D,0,false,true,false)
 return tile

func add_card_art(parent: Node,id: String,height_value: int) -> void:
 var path: String = card_icon_path(id)
 var portrait = TextureRect.new()
 if ResourceLoader.exists(path):
  portrait.texture = load(path) as Texture2D
 portrait.custom_minimum_size = Vector2(0,height_value)
 portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 parent.add_child(portrait)

func compact_effect(id: String) -> String:
 var c: Dictionary = game.effective_card(0,id)
 var value: String = Catalog.effect_text(c)
 if c.type=="combo":
  value += "\nEscolha 1 material"
 elif not Catalog.extra_recipe_text(id).is_empty():
  value += "\nPode fundir"
 if c.has("status"):
  value += "\n%s %dx%d" % [Catalog.STATUS_NAMES[c.status],c.tick_damage,c.ticks]
 if c.has("pierce"):
  value += "\nPenetra %d" % int(c.pierce)
 if c.has("lifesteal"):
  value += "\nCura %d%%" % int(c.lifesteal)
 return value

func add_hand_card(parent: Node,index: int,id: String) -> void:
 var c: Dictionary = game.effective_card(0,id)
 var why: String = game.invalid_reason(0,index)
 var can_fuse: bool = seal_has_recipe(index,true) if Catalog.is_fusion_activator(id) else (c.type=="combo" and not game.fusion_partners(0,index).is_empty())
 var tile = Button.new()
 tile.custom_minimum_size = HAND_CARD_SIZE
 tile.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
 tile.size_flags_vertical = Control.SIZE_EXPAND_FILL
 tile.disabled = playback_busy
 tile.tooltip_text = Catalog.describe(c)+("\n"+why if not why.is_empty() else "")+("\nFusao disponivel" if can_fuse else "")
 var edge: Color = Color("f0d39b") if can_fuse else card_type_color(c)
 var paper: Color = Color(CardVisual.palette(c).paper)
 tile.add_theme_stylebox_override("normal",card_style(paper if why.is_empty() or can_fuse else paper.darkened(0.24),edge))
 tile.add_theme_stylebox_override("hover",card_style(paper.lightened(0.12),edge.lightened(0.25)))
 tile.add_theme_stylebox_override("pressed",card_style(Color("18212c"),edge))
 tile.add_theme_stylebox_override("disabled",card_style(Color("1c222d"),Color("596473")))
 tile.pressed.connect(show_card_preview.bind(index,id))
 parent.add_child(tile)
 var path: String = card_icon_path(id)
 var texture: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
 var face: Control = CardVisual.make_face(tile,id,c,texture,index,can_fuse,why.is_empty())
 tile.set_meta("tutorial_style",tile.get_theme_stylebox("normal"))
 tile.set_meta("tutorial_tooltip",tile.tooltip_text)
 tile.set_meta("tutorial_footer",face.get_node("Footer").text)

func ignore_card_children(node: Node) -> void:
 if node is Control:
  node.mouse_filter = Control.MOUSE_FILTER_IGNORE
 for child in node.get_children():
  ignore_card_children(child)

func close_preview() -> void:
 for button in preview_buttons:
  if is_instance_valid(button):
   button.disabled = false
 preview_buttons.clear()
 if is_instance_valid(card_preview):
  remove_child(card_preview)
  card_preview.queue_free()
 card_preview = null
 history_body = null
 preview_index = -1
 preview_id = ""
 preview_partner = -1
 preview_partner_id = ""
 seal_first = -1
 seal_second = -1
 seal_first_id = ""
 seal_second_id = ""
 seal_first_label = null
 seal_second_label = null
 fusion_summary = null
 fusion_confirm = null
 fusion_choices.clear()
 fusion_material_label = null
 fusion_material_art = null
 fusion_result_label = null
 fusion_cost_label = null
 fusion_result_kind = null
 if screen_mode=="combat" and is_instance_valid(hand_scroll) and is_instance_valid(tutorial_button) and not playback_busy:
  refresh_tutorial_hint()

func lock_preview_buttons(node: Node) -> void:
 if node is Button and not node.disabled:
  preview_buttons.append(node)
  node.disabled = true
 for child in node.get_children():
  lock_preview_buttons(child)

func show_card_preview(index: int,id: String) -> void:
 if screen_mode!="combat" or playback_busy or is_instance_valid(abandon_dialog) or game.sides.size()!=2 or index<0 or index>=game.sides[0].hand.size() or game.sides[0].hand[index]!=id:
  return
 close_preview()
 if not training_active:
  tutorial_progress["inspect"] = true
 preview_index = index
 preview_id = id
 lock_preview_buttons(root)
 var c: Dictionary = game.effective_card(0,id)
 var overlay = ColorRect.new()
 overlay.color = Color(0.035,0.045,0.07,0.94)
 overlay.mouse_filter = Control.MOUSE_FILTER_STOP
 overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card_preview = overlay
 add_child(overlay)
 var panel = PanelContainer.new()
 panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 var half_width: float = minf(530.0,maxf(120.0,size.x*0.5-20.0))
 var half_height: float = minf(336.0,maxf(100.0,size.y*0.5-16.0))
 panel.offset_left = -half_width
 panel.offset_right = half_width
 panel.offset_top = -half_height
 panel.offset_bottom = half_height
 panel.add_theme_stylebox_override("panel",card_style(Color("252e3d"),card_type_color(c)))
 overlay.add_child(panel)
 var shell = VBoxContainer.new()
 shell.add_theme_constant_override("separation",8)
 panel.add_child(shell)
 var details = ScrollContainer.new()
 details.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 details.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
 details.size_flags_vertical = Control.SIZE_EXPAND_FILL
 shell.add_child(details)
 var content = VBoxContainer.new()
 content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 content.add_theme_constant_override("separation",7)
 details.add_child(content)
 line(content,str(c.name),24).modulate = Color(RARITY_COLORS[Catalog.RARITY[id]])
 line(content,"%s | %s | Nivel %d | %d EN" % [type_name(c),Catalog.RARITY_NAMES[Catalog.RARITY[id]],c.level,CardVisual.display_cost(c)],17)
 var headline = HBoxContainer.new()
 content.add_child(headline)
 add_display_card(headline,id)
 inline_line(headline,CardVisual.primary(c)+" | "+CardVisual.secondary(c),16,true).modulate = card_type_color(c)
 if Catalog.is_fusion_activator(id):
  add_seal_preview(content,shell,index)
  return
 if c.type=="reaction":
  line(content,"Reacao preparada: ocupa 1 dos 3 espacos.",18)
 elif c.type=="action":
  line(content,"Acao imediata: nao consome o ataque. Uma por turno.",18)
 elif c.type=="combo":
  line(content,"Esta carta exige material.",18)
 var partners: Array = Catalog.combo_partners(game.sides[0].hand,index) if c.type=="combo" else []
 if c.type=="combo" and partners.is_empty():
  line(content,"Nenhum material compativel na mao.",18)
 if not partners.is_empty():
  line(content,"ABERTURA DE COMBO: selecione um material",18).modulate = Color("f0d39b")
  for partner in partners:
   var material: Dictionary = Catalog.DATA[game.sides[0].hand[partner]]
   var combined: Dictionary = game.fusion_card(0,index,int(partner))
   var reason: String = game.fusion_reason(0,index,int(partner))
   var option = HBoxContainer.new()
   content.add_child(option)
   add_icon(option,str(game.sides[0].hand[partner]),32)
   var choice: Button = action(option,"%s | %s | %d EN" % [material.name,Catalog.fusion_kind(combined),combined.cost],select_fusion_material.bind(int(partner)),not reason.is_empty())
   choice.clip_text = true
   choice.toggle_mode = true
   choice.add_theme_font_size_override("font_size",16)
   choice.tooltip_text = Catalog.describe(combined) if reason.is_empty() else reason
   fusion_choices[int(partner)] = choice
   if not reason.is_empty():
    line(content,reason,13).modulate = Color("c9a0a0")
  fusion_summary = line(content,"Selecione um material para ver os efeitos completos.",16)
  fusion_summary.modulate = Color("f0d39b")
 line(content,description(id),17)
 var recipe_text: String = Catalog.extra_recipe_text(id)
 if not recipe_text.is_empty():
  line(content,"Receitas com iniciador específico: "+recipe_text,15).modulate = Color("cbbd99")
 var why: String = game.invalid_reason(0,index)
 if not why.is_empty():
  line(content,why,18)
 if c.type=="combo" or not partners.is_empty():
  add_fusion_preview(shell,id)
 var buttons = HBoxContainer.new()
 shell.add_child(buttons)
 if c.type!="combo":
  action(buttons,"Usar so esta carta",confirm_preview.bind(index,id,0),not why.is_empty()).custom_minimum_size.y = 60
 if c.type=="combo" or not partners.is_empty():
  fusion_confirm = action(buttons,"Confirmar fusao",confirm_preview.bind(index,id,1),true)
  fusion_confirm.custom_minimum_size.y = 60
 var cancel_button: Button = action(buttons,"Cancelar",close_preview)
 cancel_button.custom_minimum_size.y = 60
 cancel_button.grab_focus()

# Faixa fixa: nao desaparece ao rolar as regras e as opcoes de material.
func fusion_preview_column(parent: Node,caption_text: String) -> VBoxContainer:
 var panel = PanelContainer.new()
 panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 panel.add_theme_stylebox_override("panel",card_style(Color("192330"),Color("645b50")))
 parent.add_child(panel)
 var body = VBoxContainer.new()
 body.add_theme_constant_override("separation",2)
 panel.add_child(body)
 var title: Label = inline_line(body,caption_text,12,true)
 title.modulate = Color("b8bfcf")
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 return body

func add_fusion_preview(parent: Node,id: String) -> void:
 var row = HBoxContainer.new()
 row.add_theme_constant_override("separation",6)
 parent.add_child(row)
 var first: VBoxContainer = fusion_preview_column(row,"1 | INICIADOR")
 add_card_art(first,id,36)
 var base_name: Label = inline_line(first,str(Catalog.DATA[id].name),15,true)
 base_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 var plus: Label = inline_line(row,"+",24)
 plus.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 var second: VBoxContainer = fusion_preview_column(row,"2 | MATERIAL")
 fusion_material_art = TextureRect.new()
 fusion_material_art.custom_minimum_size.y = 36
 fusion_material_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 fusion_material_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 fusion_material_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 second.add_child(fusion_material_art)
 fusion_material_label = inline_line(second,"Escolha uma carta",15,true)
 fusion_material_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 var arrow: Label = inline_line(row,"=",24)
 arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 var result: VBoxContainer = fusion_preview_column(row,"3 | RESULTADO")
 result.size_flags_stretch_ratio = 1.35
 fusion_result_kind = inline_line(result,"FUSAO",12,true)
 fusion_result_kind.modulate = Color("f0d39b")
 fusion_result_kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 fusion_result_label = inline_line(result,"Aguardando material",15,true)
 fusion_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 fusion_cost_label = inline_line(result,"Energia: --",13,true)
 fusion_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func select_fusion_material(partner: int) -> void:
 if not is_instance_valid(card_preview) or not is_instance_valid(fusion_confirm) or not game.fusion_reason(0,preview_index,partner).is_empty():
  return
 preview_partner = partner
 preview_partner_id = str(game.sides[0].hand[partner])
 var card: Dictionary = game.fusion_card(0,preview_index,partner)
 for index in fusion_choices:
  var choice: Button = fusion_choices[index]
  choice.set_pressed_no_signal(int(index)==partner)
 fusion_summary.text = "%s\n%s\n%s" % [card.name,Catalog.describe(card),Catalog.fusion_rule(card)]
 fusion_summary.tooltip_text = fusion_summary.text
 fusion_material_label.text = str(Catalog.DATA[preview_partner_id].name)
 fusion_material_label.tooltip_text = fusion_material_label.text
 var path: String = card_icon_path(preview_partner_id)
 fusion_material_art.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
 fusion_result_kind.text = Catalog.fusion_kind(card)
 fusion_result_kind.modulate = card_type_color(card)
 fusion_result_label.text = str(card.name)
 fusion_result_label.tooltip_text = Catalog.describe(card)
 fusion_cost_label.text = "%d EN | Restam %d" % [card.cost,int(game.sides[0].energy)-int(card.cost)]
 fusion_cost_label.tooltip_text = fusion_cost_label.text
 fusion_confirm.text = ("Preparar" if card.type=="reaction" else ("Usar suporte" if card.type=="action" else "Fundir ataque"))+" | %d EN" % int(card.cost)
 fusion_confirm.disabled = false

# O atalho e a carta na mao usam a mesma lista de pares fisicos.
func seal_pairs(activation: int) -> Array:
 var pairs: Array = []
 if game.sides.size()!=2:
  return pairs
 var hand: Array = game.sides[0].hand
 if activation<0 or activation>=hand.size() or not Catalog.is_fusion_activator(str(hand[activation])):
  return pairs
 for first in range(hand.size()):
  for second in range(first+1,hand.size()):
   if first!=activation and second!=activation and Catalog.fusion_activator_id(str(hand[first]),str(hand[second]))==str(hand[activation]):
    pairs.append({"first":first,"second":second})
 return pairs

func seal_has_recipe(activation: int,legal_only: bool = false) -> bool:
 for pair in seal_pairs(activation):
  if not legal_only or game.fusion_reason(0,int(pair.first),int(pair.second),activation).is_empty():
   return true
 return false

func add_seal_preview(content: Node,shell: Node,activation: int) -> void:
 var activation_id: String = str(game.sides[0].hand[activation])
 var activation_card: Dictionary = Catalog.DATA[activation_id]
 line(content,"1 | "+str(activation_card.name).to_upper(),18).modulate = Color("78c9f4")
 line(content,Catalog.describe(activation_card),16)
 var pairs: Array = seal_pairs(activation)
 if pairs.is_empty():
  line(content,"Faltam os dois materiais específicos desta fusão. A carta não pode ser usada sozinha.",18)
 for pair in pairs:
  var first: int = int(pair.first)
  var second: int = int(pair.second)
  var hand: Array = game.sides[0].hand
  var combined: Dictionary = game.fusion_card(0,first,second)
  var reason: String = game.fusion_reason(0,first,second,activation)
  var row = HBoxContainer.new()
  content.add_child(row)
  add_icon(row,str(hand[first]),30)
  add_icon(row,str(hand[second]),30)
  var choice: Button = action(row,"%s + %s → %s | %d EN" % [Catalog.DATA[hand[first]].name,Catalog.DATA[hand[second]].name,combined.name,combined.cost],select_seal_recipe.bind(first,second),not reason.is_empty())
  choice.toggle_mode = true
  choice.clip_text = true
  choice.add_theme_font_size_override("font_size",15)
  choice.tooltip_text = Catalog.describe(combined) if reason.is_empty() else reason
  fusion_choices[first*DuelEngine.HAND_LIMIT+second] = choice
  if not reason.is_empty():
   line(content,reason,13).modulate = Color("c9a0a0")
 fusion_summary = line(content,"Confira os dois materiais e confirme a ativação desta carta.",16)
 var preview = HBoxContainer.new()
 preview.name = "SealFusionPreview"
 preview.add_theme_constant_override("separation",6)
 shell.add_child(preview)
 var starter: VBoxContainer = fusion_preview_column(preview,"1 | ATIVAÇÃO")
 add_card_art(starter,activation_id,32)
 inline_line(starter,str(activation_card.name),14,true)
 var material_a: VBoxContainer = fusion_preview_column(preview,"2 | MATERIAL A")
 seal_first_label = inline_line(material_a,"Selecione",14,true)
 var material_b: VBoxContainer = fusion_preview_column(preview,"3 | MATERIAL B")
 seal_second_label = inline_line(material_b,"Selecione",14,true)
 var output: VBoxContainer = fusion_preview_column(preview,"RESULTADO")
 output.size_flags_stretch_ratio = 1.4
 fusion_result_kind = inline_line(output,"FUSÃO",12,true)
 fusion_result_label = inline_line(output,"Aguardando",14,true)
 fusion_cost_label = inline_line(output,"Energia: --",13,true)
 var buttons = HBoxContainer.new()
 shell.add_child(buttons)
 fusion_confirm = action(buttons,"Confirmar fusão",confirm_seal_fusion,true)
 fusion_confirm.name = "ConfirmSealFusion"
 fusion_confirm.custom_minimum_size.y = 56
 action(buttons,"Cancelar",close_preview).custom_minimum_size.y = 56

func select_seal_recipe(first: int,second: int) -> void:
 if not is_instance_valid(card_preview) or not Catalog.is_fusion_activator(preview_id) or not is_instance_valid(fusion_confirm):
  return
 if not game.fusion_reason(0,first,second,preview_index).is_empty():
  return
 var hand: Array = game.sides[0].hand
 if Catalog.fusion_activator_id(str(hand[first]),str(hand[second]))!=preview_id:
  return
 seal_first = first
 seal_second = second
 seal_first_id = str(hand[first])
 seal_second_id = str(hand[second])
 var card: Dictionary = game.fusion_card(0,first,second)
 for key in fusion_choices:
  fusion_choices[key].set_pressed_no_signal(int(key)==first*DuelEngine.HAND_LIMIT+second)
 seal_first_label.text = str(Catalog.DATA[seal_first_id].name)
 seal_second_label.text = str(Catalog.DATA[seal_second_id].name)
 fusion_result_kind.text = Catalog.fusion_kind(card)
 fusion_result_label.text = str(card.name)
 fusion_result_label.tooltip_text = Catalog.describe(card)
 fusion_cost_label.text = "%d EN | Restam %d" % [card.cost,int(game.sides[0].energy)-int(card.cost)]
 fusion_summary.text = Catalog.describe(card)+" | "+Catalog.fusion_rule(card)
 fusion_confirm.text = "Executar fusão | %d EN" % int(card.cost)
 fusion_confirm.disabled = false

func confirm_seal_fusion() -> void:
 if screen_mode!="combat" or playback_busy or not is_instance_valid(card_preview) or not Catalog.is_fusion_activator(preview_id):
  return
 var activation: int = preview_index
 var first: int = seal_first
 var second: int = seal_second
 if not game.fusion_reason(0,first,second,activation).is_empty():
  return
 var hand: Array = game.sides[0].hand
 if activation<0 or activation>=hand.size() or str(hand[activation])!=preview_id or str(hand[first])!=seal_first_id or str(hand[second])!=seal_second_id or not Catalog.requires_fusion_seal(str(hand[first]),str(hand[second])):
  return
 close_preview()
 play_card(first,second,activation)

func confirm_preview(index: int,id: String,mode: int = -1) -> void:
 if screen_mode!="combat" or not is_instance_valid(card_preview) or preview_index!=index or preview_id!=id or playback_busy or index<0 or index>=game.sides[0].hand.size() or game.sides[0].hand[index]!=id:
  return
 if Catalog.is_fusion_activator(id):
  return
 var partner: int = preview_partner
 var fused: bool = Catalog.DATA[id].type=="combo" or mode==1 or (mode==-1 and partner>=0)
 if fused:
  if not game.fusion_reason(0,index,partner).is_empty() or str(game.sides[0].hand[partner])!=preview_partner_id:
   return
 else:
  if not game.invalid_reason(0,index).is_empty():
   return
  partner = -1
 close_preview()
 play_card(index,partner)

# O motor resolve a jogada imediatamente. A interface reproduz seus eventos
# em ordem sem recalcular dano, energia, RNG ou resultados.
func lock_buttons(node: Node) -> void:
 if node is Button:
  node.disabled = true
 for child in node.get_children():
  lock_buttons(child)

func show_message(message: String) -> void:
 status = message
 if is_instance_valid(combat_caption):
  combat_caption.text = message
  combat_caption.tooltip_text = message

func actor_act(side: int,animation: String) -> void:
 if side<0 or side>=arena_actors.size():
  return
 var actor = arena_actors[side]
 if is_instance_valid(actor):
  actor.stop()
  actor.act(animation)

func pause_visual(seconds: float) -> void:
 if DisplayServer.get_name()=="headless" or not animate_motion:
  return
 await get_tree().create_timer(seconds).timeout

func show_impact(side: int,message: String,tint: Color) -> void:
 if not animate_motion or DisplayServer.get_name()=="headless" or not is_instance_valid(arena_layer) or arena_actors.size()!=2:
  return
 var popup = Label.new()
 popup.text = message
 popup.add_theme_font_size_override("font_size",30)
 popup.add_theme_color_override("font_color",tint)
 popup.add_theme_color_override("font_outline_color",Color("141923"))
 popup.add_theme_constant_override("outline_size",6)
 popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 var width: float = minf(260.0,arena_layer.size.x)
 popup.add_theme_font_size_override("font_size",22 if message.length()>12 else 30)
 popup.position = Vector2(clampf(arena_actors[side].position.x-width*0.5,0.0,maxf(0.0,arena_layer.size.x-width)),maxf(24.0,arena_actors[side].position.y-105.0))
 popup.size = Vector2(width,40)
 popup.z_index = 6
 popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
 arena_layer.add_child(popup)
 var tween = popup.create_tween().set_parallel(true)
 tween.tween_property(popup,"position:y",maxf(5.0,popup.position.y-18.0),0.42)
 tween.tween_property(popup,"modulate:a",0.0,0.42)
 tween.chain().tween_callback(popup.queue_free)

# A apresentacao usa apenas os eventos publicos, sem modificar o duelo.
func strike_kind(event: Dictionary) -> String:
 var id: String = str(event.get("id",""))
 var school: String = str(event.get("school","physical"))
 if school=="counter":
  return "counter"
 var visual: Dictionary = fusion_visual(event)
 if not visual.is_empty():
  return str(visual.kind)
 if school=="magic":
  return "magic"
 if id.begins_with("hunter_") or id=="venom_dart":
  return "arrow"
 if hit_vfx(event)=="heavy":
  return "heavy"
 if int(event.get("hit_count",1))>1:
  return "combo"
 return "melee"

func projectile_tint(event: Dictionary) -> Color:
 var visual: Dictionary = fusion_visual(event)
 if not visual.is_empty():
  return visual.color
 match hit_vfx(event):
  "fire": return Color("ffb45e")
  "poison": return Color("9cdb79")
  "lightning": return Color("9edbff")
  "bleed": return Color("e68598")
  "arrow": return Color("e8d9a9")
 return Color("bca5ff")

func attack_frame_delay(actor: AnimatedSprite2D,animation: String,ranged: bool) -> float:
 if actor.sprite_frames==null or not actor.sprite_frames.has_animation(animation):
  return 0.075
 return CombatMotion.impact_delay(actor.sprite_frames.get_frame_count(animation),actor.sprite_frames.get_animation_speed(animation),ranged)

# Retorna um plano de retorno apenas para ataques corpo a corpo.
# O HP e o efeito sao apresentados depois de chegar ao contato, antes de voltar.
func show_strike(source: int,target: int,event: Dictionary) -> Dictionary:
 if arena_actors.size()!=2 or not is_instance_valid(arena_layer):
  return {}
 var actor: AnimatedSprite2D = arena_actors[source]
 var kind: String = strike_kind(event)
 var fused: bool = not fusion_visual(event).is_empty()
 var animation: String = CombatMotion.animation(kind,fused)
 if not animate_motion or DisplayServer.get_name()=="headless":
  actor_act(source,animation)
  play_sfx(DuelAudio.attack_cue(kind,hit_vfx(event)))
  return {}
 if CombatMotion.is_ranged(kind):
  actor_act(source,animation)
  spawn_vfx(Presentation.cast(kind,hit_vfx(event)),source,source==1,0.85)
  await pause_visual(attack_frame_delay(actor,animation,true))
  play_sfx(DuelAudio.attack_cue(kind,hit_vfx(event)))
  var origin: Vector2 = actor.position-Vector2(0,48)
  var destination: Vector2 = arena_actors[target].position-Vector2(0,48)
  var projectile = Node2D.new()
  projectile.position = origin
  projectile.rotation = origin.angle_to_point(destination)
  projectile.z_index = 4
  arena_layer.add_child(projectile)
  var tint: Color = projectile_tint(event)
  var flight_frames: SpriteFrames = cached_vfx(Presentation.flight(kind,hit_vfx(event)))
  if flight_frames!=null:
   var shot = AnimatedSprite2D.new()
   shot.sprite_frames = flight_frames
   shot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
   var cell: float = float(flight_frames.get_frame_texture("effect",0).get_width())
   shot.scale = Vector2.ONE*(104.0/maxf(1.0,cell))*(1.18 if fused else 1.0)
   projectile.add_child(shot)
   shot.play("effect")
  else:
   var trail = Line2D.new()
   trail.points = PackedVector2Array([Vector2(-38,0),Vector2(-15,0),Vector2.ZERO])
   trail.width = (4.0 if kind=="magic" else 2.0)+(2.0 if fused else 0.0)
   trail.default_color = Color(tint.r,tint.g,tint.b,0.55)
   trail.antialiased = true
   projectile.add_child(trail)
   var core = Polygon2D.new()
   core.color = tint
   if kind=="arrow":
    core.polygon = PackedVector2Array([Vector2(-24,-1.5),Vector2(3,-1.5),Vector2(3,-5),Vector2(12,0),Vector2(3,5),Vector2(3,1.5),Vector2(-24,1.5)])
   else:
    core.polygon = PackedVector2Array([Vector2(-12,0),Vector2(-5,-9),Vector2(5,-9),Vector2(12,0),Vector2(5,9),Vector2(-5,9)])
    var shine = Polygon2D.new()
    shine.polygon = PackedVector2Array([Vector2(-5,0),Vector2(0,-5),Vector2(5,0),Vector2(0,5)])
    shine.color = Color("fff5de")
    core.add_child(shine)
   projectile.add_child(core)
   if fused:
    core.scale = Vector2.ONE*1.25
  var flight = projectile.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
  var duration: float = clampf(origin.distance_to(destination)/(2300.0 if kind=="arrow" else 1750.0),0.12,0.34)
  flight.tween_property(projectile,"position",destination,duration)
  await flight.finished
  if is_instance_valid(projectile):
   projectile.queue_free()
  return {}
 var plan: Dictionary = CombatMotion.contact_plan(actor.position,arena_actors[target].position,arena_layer.size.x,kind,fused)
 actor_act(source,"idle")
 var approach = actor.create_tween()
 approach.tween_property(actor,"position",plan.anticipation,float(plan.windup_time)).set_trans(Tween.TRANS_SINE)
 approach.tween_property(actor,"position",plan.contact,float(plan.approach_time)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
 await approach.finished
 actor_act(source,animation)
 await pause_visual(attack_frame_delay(actor,animation,false))
 spawn_vfx(Presentation.swing(kind,fused),target,source==1,1.1)
 play_sfx(DuelAudio.attack_cue(kind,hit_vfx(event)))
 return plan

func retreat_striker(side: int,plan: Dictionary) -> Tween:
 if plan.is_empty() or arena_actors.size()!=2 or not is_instance_valid(arena_layer):
  return null
 var actor: AnimatedSprite2D = arena_actors[side]
 var destination: Vector2 = arena_pose(arena_layer.size,side).position
 var retreat = actor.create_tween()
 retreat.tween_property(actor,"position",destination,float(plan.return_time)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
 retreat.tween_callback(snap_combat_actor.bind(side,actor))
 return retreat

func snap_combat_actor(side: int,actor: AnimatedSprite2D) -> void:
 if not is_instance_valid(actor) or not is_instance_valid(arena_layer) or side>=arena_actors.size() or arena_actors[side]!=actor:
  return
 actor.position = arena_pose(arena_layer.size,side).position

# Recuo breve no momento do dano. Nao altera a posicao de repouso.
func recoil_actor(side: int,amount: int,heavy: bool) -> void:
 if amount<=0 or not animate_motion or DisplayServer.get_name()=="headless" or arena_actors.size()!=2:
  return
 var actor: AnimatedSprite2D = arena_actors[side]
 var home: Vector2 = arena_pose(arena_layer.size,side).position
 var direction: float = -1.0 if side==0 else 1.0
 var distance: float = 22.0 if heavy else 13.0
 var motion = actor.create_tween()
 motion.tween_property(actor,"position:x",clampf(home.x+direction*distance,0.0,arena_layer.size.x),0.065).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
 motion.tween_property(actor,"position",home,0.12).set_trans(Tween.TRANS_SINE)
 motion.tween_callback(snap_combat_actor.bind(side,actor))

func playback_events() -> void:
 while event_cursor<game.events.size():
  var event: Dictionary = game.events[event_cursor]
  event_cursor += 1
  var side: int = int(event.side)
  var who: String = "Voce" if side==0 else rival_name
  if event.has("energy_after") and side<energy_labels.size():
   update_energy(side,int(event.energy_after))
  match event.type:
   "prepared":
    show_message(who+" preparou uma reacao oculta.")
    play_sfx("prepare")
    await pause_visual(0.20)
   "action":
    var material: String = str(event.get("material",""))
    var action_card: Dictionary = Catalog.DATA[event.id] if material.is_empty() else Catalog.fuse_cards(str(event.id),material)
    show_message(who+" usou "+str(action_card.name))
    await reveal_public_card(str(event.id),side,material)
    for item in Catalog.effect_list(action_card):
     if item.effect=="focus" or item.effect=="draw":
      if item.effect=="focus":
       play_sfx("focus")
      await play_vfx("focus" if item.effect=="focus" else "energy",side)
    await pause_visual(0.15)
   "sacrifice":
    update_health(side,int(event.hp_after))
    show_impact(side,"-%d HP" % int(event.amount),Color("ffb1a0"))
    await play_vfx("bleed",side)
   "conditional_bonus":
    show_impact(side,("EXECUCAO" if event.kind=="execution" else "OPORTUNIDADE")+" +%d" % int(event.amount),Color("f3c382"))
    await play_vfx("focus",side)
   "regen_start":
    show_impact(side,"REGENERACAO",Color("a8e5ad"))
    await play_vfx("heal",side)
   "boss_power":
    update_boss_power_display(true)
    play_sfx("boss")
    show_message(who+" ativou "+str(event.name)+"!")
    show_impact(side,str(BossVisual.EFFECT_LABELS.get(str(event.effect),"PODER"))+" ESPECIAL",BossVisual.EFFECT_COLORS.get(str(event.effect),Color("f3c382")))
    actor_act(side,"special")
    if event.effect=="focus":
     await play_vfx("focus",side)
    await pause_visual(0.45)
   "action_draw":
    play_sfx("draw")
    show_message(who+" comprou %d carta(s)." % int(event.amount))
    show_impact(side,"+%d CARTA(S)" % int(event.amount),Color("94c9f4"))
    await pause_visual(0.15)
   "attack":
    var material: String = str(event.get("material",""))
    var card: Dictionary = Catalog.DATA[event.id] if material.is_empty() else Catalog.fuse_cards(str(event.id),material)
    show_message(who+" fundiu "+str(card.name) if not material.is_empty() else who+" declarou "+str(card.name))
    await reveal_public_card(str(event.id),side,material)
    # A declaracao precede as reacoes. O golpe so anima no evento de dano.
    await pause_visual(0.10)
   "reaction":
    show_message(who+" revelou "+str(event.get("name",Catalog.DATA[event.id].name)))
    if event.get("first",true):
     await reveal_public_card(str(event.id),side,str(event.get("material","")))
    actor_act(side,"special")
    var reaction_label: String = str({"shield":"BLOQUEIO","counter":"CONTRA-ATAQUE","heal":"RECUPERACAO","cancel":"ATAQUE CANCELADO","energy":"RECARGA","drain_energy":"DRENO","weaken":"DANO REDUZIDO"}.get(event.effect,"REACAO"))
    show_impact(side,reaction_label,Color("d8bcff"))
    play_sfx(DuelAudio.reaction_cue(str(event.effect)))
    var reaction_fx: String = str({"shield":"shield","counter":"counter","heal":"heal","cancel":"dodge","energy":"energy","drain_energy":"energy"}.get(event.effect,"shield"))
    if event.effect!="heal":
     await play_vfx(reaction_fx,side)
    await pause_visual(0.32)
   "dispel":
    var material: String = str(event.get("material",""))
    var removed: Dictionary = Catalog.DATA[event.id] if material.is_empty() else Catalog.fuse_cards(str(event.id),material)
    show_message(who+" perdeu uma reacao: "+str(removed.name))
    await reveal_public_card(str(event.id),side,material,false)
    play_sfx("dispel")
    show_impact(side,"DESARMADO",Color("d8bcff"))
    await play_vfx("dispel",side)
   "weaken":
    show_message("Dano reduzido em %d" % int(event.amount))
    show_impact(side,"-%d DANO" % int(event.amount),Color("94c9f4"))
    await pause_visual(0.18)
   "interrupted":
    show_message("Golpe interrompido por "+("esquiva." if event.reason=="dodge" else "contra-ataque."))
    if event.reason!="dodge":
     play_sfx("counter")
    show_impact(side,"CANCELADO",Color("cfdbf6"))
    await pause_visual(0.22)
   "damage":
    var amount: int = int(event.amount)
    var blocked: int = int(event.get("blocked",0))
    var hit_count: int = int(event.get("hit_count",1))
    var prefix: String = "FUSAO | " if not str(event.get("material","")).is_empty() else ("Combo %d/%d | " % [int(event.hit),hit_count] if hit_count>1 else "")
    var contact: Dictionary = {}
    if event.has("source"):
     contact = await show_strike(int(event.source),side,event)
    update_health(side,int(event.hp_after))
    if amount>0:
     actor_act(side,"hurt")
     recoil_actor(side,amount,strike_kind(event)=="heavy")
     play_sfx("damage")
    elif blocked>0:
     play_sfx("block")
    show_impact(side,"-%d" % amount if amount>0 else "BLOQUEADO",Color("ffb1a0") if amount>0 else Color("94c9f4"))
    show_message(prefix+"%s perdeu %d HP" % [who,amount]+(" | %d bloqueado" % blocked if blocked>0 else ""))
    var retreat: Tween
    if event.has("source"):
     # Deixa o atacante no contato no instante do impacto e inicia o retorno
     # enquanto o efeito aparece. Nenhum segundo golpe e criado.
     retreat = retreat_striker(int(event.source),contact)
     var impact_id: String = hit_vfx(event)
     if amount>0:
      spawn_vfx("hit_spark",side,int(event.source)==1,0.78)
     await play_vfx("shield" if amount==0 else impact_id,side,int(event.source)==1)
    if retreat!=null and retreat.is_running():
     await retreat.finished
    await pause_visual(0.16 if hit_count>1 else 0.22)
   "heal":
    update_health(side,int(event.hp_after))
    show_message("%s recuperou %d HP" % [who,event.amount])
    show_impact(side,"+%d" % int(event.amount),Color("a8e5ad"))
    play_sfx("heal")
    await play_vfx("heal",side)
    await pause_visual(0.15)
   "status":
    show_message(who+" sofreu "+str(Catalog.STATUS_NAMES[event.status])+" por %d turnos" % int(event.remaining))
    await play_vfx(status_vfx(str(event.status)),side)
   "cleanse":
    play_sfx("cleanse")
    var removed_names: Array[String] = []
    for effect in event.removed:
     removed_names.append(str(Catalog.STATUS_NAMES[effect]))
    show_message(who+" removeu "+", ".join(removed_names))
    show_impact(side,"PURIFICADO",Color("a8e5ad"))
    await play_vfx("cleanse",side)
    await pause_visual(0.20)
   "status_tick":
    play_sfx(status_vfx(str(event.status)))
    update_health(side,int(event.hp_after))
    show_message("%s: %s causou %d dano | %d turno(s)" % [who,Catalog.STATUS_NAMES[event.status],event.amount,event.remaining])
    show_impact(side,"-%d" % int(event.amount),Color("ffb1a0"))
    await play_vfx(status_vfx(str(event.status)),side)
    await pause_visual(0.20)
   "pierce":
    show_message(who+" ignorou %d de bloqueio!" % int(event.amount))
    show_impact(1-side,"PERFUROU",Color("e8c482"))
    await pause_visual(0.22)
   "energy":
    play_sfx("energy")
    var delta: int = int(event.amount)
    show_message("%s %s %d energia | Agora %d" % [who,"recuperou" if delta>=0 else "perdeu",absi(delta),event.energy_after])
    show_impact(side,"%+d EN" % delta,Color("e8c482"))
    await play_vfx("energy",side)
    await pause_visual(0.22)
   "critical":
    play_sfx("critical")
    show_message(who+" acertou um critico!")
    show_impact(side,"CRITICO!",Color("ffd273"))
    spawn_vfx("critical",side,false,1.0)
    await pause_visual(0.18)
   "expired":
    show_message(who+" perdeu uma reacao expirada.")
    await pause_visual(0.15)
   "fatigue":
    play_sfx("fatigue")
    update_health(side,int(event.hp_after))
    show_message("%s sofreu %d de fadiga" % [who,event.amount])
    show_impact(side,"-%d" % int(event.amount),Color("ffb1a0"))
    await pause_visual(0.25)
   "overflow":
    show_message(who+" descartou a compra: mao cheia.")
    await pause_visual(0.12)
   "turn":
    update_arena_turn(side)
    show_message("Seu turno." if side==0 else "Turno inimigo.")
    play_sfx("turn")
    await pause_visual(0.18)
 if game.winner!=-1:
  show_message("VITORIA!" if game.winner==0 else "DERROTA!")
  sync_ambience("")
  if music_volume<=0:
   play_sfx("victory" if game.winner==0 else "defeat")
  sync_music(DuelMusic.track_for("CONFRONTO",game.winner))
  actor_act(1-game.winner,"death")
  await pause_visual(0.55)

func finish_playback() -> void:
 playback_busy = false
 render()

func play_card(index: int,partner: int = -1,activation: int = -1) -> void:
 if screen_mode!="combat" or playback_busy or is_instance_valid(abandon_dialog) or is_instance_valid(card_preview) or not game.hand_reason(0,index).is_empty():
  return
 if partner>=0 and partner<game.sides[0].hand.size() and Catalog.requires_fusion_seal(str(game.sides[0].hand[index]),str(game.sides[0].hand[partner])) and activation<0:
  return
 var played: Dictionary = game.fusion_card(0,index,partner) if partner>=0 else game.effective_card(0,str(game.sides[0].hand[index]))
 if not game.play(0,index,partner,activation):
  return
 if not training_active:
  Tutorial.record_play(tutorial_progress,played,partner)
 playback_busy = true
 lock_buttons(root)
 if game.winner!=-1:
  save_result()
 await playback_events()
 finish_playback()

func enemy_turn() -> void:
 if screen_mode!="combat" or playback_busy or is_instance_valid(abandon_dialog) or is_instance_valid(card_preview) or not game.end_turn(0):
  return
 if not training_active:
  tutorial_progress["turn"] = true
 playback_busy = true
 lock_buttons(root)
 if game.winner!=-1:
  save_result()
 await playback_events()
 for i in range(8):
  if game.winner!=-1:
   break
  var plan: Dictionary = AI.choose_plan(game.view_for(1),rival_style)
  if int(plan.index)<0 or not game.play(1,int(plan.index),int(plan.partner)):
   break
  if game.winner!=-1:
   save_result()
  await playback_events()
 if game.winner==-1:
  game.end_turn(1)
  if game.winner!=-1:
   save_result()
  await playback_events()
 finish_playback()

func leave() -> void:
 if playback_busy:
  return
 if is_instance_valid(card_preview):
  close_preview()
  return
 if screen_mode=="attribute_confirm":
  show_attributes(attribute_slot)
  return
 if screen_mode=="attributes":
  return_from_preparation()
  return
 if screen_mode=="grimoire_card":
  show_grimoire()
  return
 if screen_mode=="grimoire":
  leave_grimoire()
  return
 if not preparation_context.is_empty():
  if screen_mode=="card_purchase":
   show_shop()
   return
  if screen_mode in ["deck_editor","card_shop"]:
   return_from_preparation()
   return
 if screen_mode=="selection":
  get_tree().quit()
  return
 if screen_mode=="training_setup" or (training_active and screen_mode=="combat" and game.winner!=-1):
  exit_training()
  return
 if screen_mode=="combat" and not result_saved and game.winner!=-1:
  return
 if screen_mode=="combat" and game.winner==-1:
  confirm_abandon()
  return
 show_selection()

func _input(event: InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.is_echo() or event.ctrl_pressed or event.alt_pressed:
  return
 if is_instance_valid(abandon_dialog):
  return
 if event.is_action_pressed("ui_cancel"):
  get_viewport().set_input_as_handled()
  leave()
  return
 if screen_mode=="combat" and not playback_busy and event.keycode==KEY_H and not is_instance_valid(card_preview):
  get_viewport().set_input_as_handled()
  show_duel_history()
  return
 if screen_mode!="combat" or playback_busy or game.winner!=-1 or game.active!=0:
  return
 if is_instance_valid(card_preview):
  if event.keycode==KEY_ENTER or event.keycode==KEY_KP_ENTER:
   get_viewport().set_input_as_handled()
   confirm_preview(preview_index,preview_id)
  return
 if event.keycode>=KEY_1 and event.keycode<=KEY_7:
  get_viewport().set_input_as_handled()
  var index: int = int(event.keycode)-KEY_1
  if index<game.sides[0].hand.size():
   show_card_preview(index,str(game.sides[0].hand[index]))
 elif event.keycode==KEY_SPACE:
  get_viewport().set_input_as_handled()
  enemy_turn()

func base_description(id: String) -> String:
 return Catalog.describe(Catalog.DATA[id])

func card_summary(id: String) -> String:
 var c: Dictionary = Catalog.DATA[id]
 var restriction: String = Champions.CLASS_NAMES[Catalog.EXCLUSIVE[id]] if Catalog.EXCLUSIVE.has(id) else "Universal"
 return "%s | %s | Nv.%d | %d energia | %s" % [c.name,Catalog.RARITY_NAMES[Catalog.RARITY[id]],c.level,c.cost,restriction]

# Catálogo somente de consulta. Nenhuma ação daqui compra cartas ou salva deck.
func open_grimoire(origin: String = "selection",hero: String = "all") -> void:
 if playback_busy or is_instance_valid(card_preview) or is_instance_valid(abandon_dialog) or screen_mode=="combat":
  return
 grimoire_origin = origin if origin in ["selection","shop","editor"] else "selection"
 grimoire_tab = "cards"
 grimoire_filters = {"type":"all","rarity":"all","hero":hero,"ownership":"all","query":""}
 grimoire_page = 0
 if grimoire_all_recipes.is_empty():
  grimoire_all_recipes = Grimoire.all_recipes()
 show_grimoire()

func leave_grimoire() -> void:
 if grimoire_origin=="editor":
  show_deck_editor()
 elif grimoire_origin=="shop":
  show_shop()
 else:
  show_selection()

func change_grimoire_tab(tab: String) -> void:
 if tab not in ["cards","recipes"]:
  return
 grimoire_tab = tab
 grimoire_filters.type = "all"
 grimoire_filters.rarity = "all"
 grimoire_page = 0
 show_grimoire()

func add_grimoire_filter(parent: Node,key: String,values: Array,names: Array) -> void:
 var options = OptionButton.new()
 options.name = "Grimoire_"+key
 options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 options.custom_minimum_size.y = 44
 options.fit_to_longest_item = false
 options.clip_text = true
 for caption in names:
  options.add_item(str(caption))
 options.select(maxi(0,values.find(grimoire_filters.get(key,"all"))))
 options.item_selected.connect(change_grimoire_filter.bind(key,values))
 parent.add_child(options)

func change_grimoire_filter(index: int,key: String,values: Array) -> void:
 if screen_mode!="grimoire" or index<0 or index>=values.size():
  return
 grimoire_filters[key] = str(values[index])
 grimoire_page = 0
 show_grimoire()

func apply_grimoire_search(query: String) -> void:
 if screen_mode!="grimoire":
  return
 grimoire_filters.query = query.strip_edges()
 grimoire_page = 0
 show_grimoire()

func submit_grimoire_search() -> void:
 if is_instance_valid(grimoire_search):
  apply_grimoire_search(grimoire_search.text)

func move_grimoire_page(delta: int) -> void:
 grimoire_page += delta
 show_grimoire()

func show_grimoire() -> void:
 clear()
 screen_mode = "grimoire"
 line(root,"GRIMÓRIO",32).modulate = Color("d5b575")
 var collection: Dictionary = profile.data.collection
 line(root,"%d/%d cartas diferentes possuídas | %d receitas conhecidas" % [Grimoire.collection_count(collection),Catalog.DATA.size(),grimoire_all_recipes.size()],20)
 var tabs = HBoxContainer.new()
 root.add_child(tabs)
 action(tabs,"Catálogo de cartas",change_grimoire_tab.bind("cards"),grimoire_tab=="cards")
 action(tabs,"Receitas de fusão",change_grimoire_tab.bind("recipes"),grimoire_tab=="recipes")
 action(tabs,"Voltar",leave_grimoire)
 var search_row = HBoxContainer.new()
 root.add_child(search_row)
 grimoire_search = LineEdit.new()
 grimoire_search.name = "GrimoireSearch"
 grimoire_search.text = str(grimoire_filters.get("query",""))
 grimoire_search.placeholder_text = "Buscar carta, material ou resultado"
 grimoire_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 grimoire_search.custom_minimum_size.y = 44
 grimoire_search.text_submitted.connect(apply_grimoire_search)
 search_row.add_child(grimoire_search)
 action(search_row,"Buscar",submit_grimoire_search).size_flags_horizontal = Control.SIZE_SHRINK_END
 action(search_row,"Limpar",apply_grimoire_search.bind("")).size_flags_horizontal = Control.SIZE_SHRINK_END
 var filters = HBoxContainer.new()
 root.add_child(filters)
 add_grimoire_filter(filters,"type",Grimoire.TYPES,Grimoire.TYPE_NAMES)
 if grimoire_tab=="cards":
  add_grimoire_filter(filters,"rarity",Grimoire.RARITIES,Grimoire.RARITY_NAMES)
 add_grimoire_filter(filters,"hero",Grimoire.CLASSES,Grimoire.CLASS_NAMES)
 add_grimoire_filter(filters,"ownership",Grimoire.OWNERSHIP,Grimoire.OWNERSHIP_NAMES)
 var entries: Array = Grimoire.cards(grimoire_filters,collection) if grimoire_tab=="cards" else Grimoire.recipes(grimoire_all_recipes,grimoire_filters,collection)
 var pages: int = maxi(1,ceili(float(entries.size())/Grimoire.PAGE_SIZE))
 grimoire_page = clampi(grimoire_page,0,pages-1)
 var navigation = HBoxContainer.new()
 root.add_child(navigation)
 action(navigation,"Anterior",move_grimoire_page.bind(-1),grimoire_page==0)
 var count: Label = inline_line(navigation,"%d/%d | %d resultados" % [grimoire_page+1,pages,entries.size()],16,true)
 count.name = "GrimoireCount"
 count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 action(navigation,"Próxima",move_grimoire_page.bind(1),grimoire_page>=pages-1)
 var list = VBoxContainer.new()
 list.name = "GrimoireEntries"
 root.add_child(list)
 if entries.is_empty():
  line(list,"Nenhum resultado. Altere os filtros ou limpe a busca.",20)
 for i in range(grimoire_page*Grimoire.PAGE_SIZE,mini(entries.size(),(grimoire_page+1)*Grimoire.PAGE_SIZE)):
  if grimoire_tab=="cards":
   add_grimoire_card(list,str(entries[i]))
  else:
   add_grimoire_recipe(list,entries[i])
 line(root,"Valores base, sem atributos do campeão. Possuir os materiais não garante que estejam na mão ou que haja energia suficiente.",15)

func add_grimoire_card(parent: Node,id: String) -> void:
 var card: Dictionary = Catalog.DATA[id]
 var body: VBoxContainer = menu_panel(parent,card_type_color(card))
 var row = HBoxContainer.new()
 body.add_child(row)
 add_icon(row,id,56)
 var words = VBoxContainer.new()
 words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 row.add_child(words)
 line(words,str(card.name),20).modulate = card_type_color(card)
 line(words,"%s | %s | %d EN | %d/%d cópias | %d receita(s)" % [Catalog.RARITY_NAMES[Catalog.RARITY[id]],type_name(card),CardVisual.display_cost(card),profile.data.collection.get(id,0),Catalog.copy_limit(id),Grimoire.related(id,grimoire_all_recipes).size()],16)
 line(words,CardVisual.primary(card)+" | "+(str(Champions.CLASS_NAMES[Catalog.EXCLUSIVE[id]]) if Catalog.EXCLUSIVE.has(id) else "Universal"),15)
 var button: Button = action(row,"Consultar",show_grimoire_card.bind(id))
 button.size_flags_horizontal = Control.SIZE_SHRINK_END
 button.custom_minimum_size.x = 108

func add_grimoire_recipe(parent: Node,recipe: Dictionary) -> void:
 var card: Dictionary = recipe.card
 var body: VBoxContainer = menu_panel(parent,card_type_color(card))
 var heading: Label = line(body,"%s | %s | %d EN" % [card.name,Catalog.fusion_kind(card),card.cost],19)
 heading.modulate = card_type_color(card)
 var materials = HBoxContainer.new()
 body.add_child(materials)
 var ingredients: Array = [recipe.first,recipe.second]
 if not str(card.get("activation","")).is_empty():
  ingredients.push_front(str(card.activation))
 for id in ingredients:
  add_icon(materials,str(id),34)
  var button: Button = action(materials,str(Catalog.DATA[id].name)+" (%d)" % int(profile.data.collection.get(id,0)),show_grimoire_card.bind(str(id)))
  button.add_theme_font_size_override("font_size",16)
  button.clip_text = true
 var classes: Array[String] = []
 for hero in Grimoire.compatible_classes(recipe):
  classes.append(str(Champions.CLASS_NAMES[hero]))
 line(body,("Materiais na coleção" if Grimoire.materials_owned(recipe,profile.data.collection) else "Faltam materiais")+" | "+(", ".join(classes) if not classes.is_empty() else "Nenhuma classe pode reunir os dois materiais"),15)
 line(body,Catalog.describe(card)+" | "+Catalog.fusion_rule(card),16)

func show_grimoire_card(id: String) -> void:
 if screen_mode not in ["grimoire","grimoire_card"] or not Catalog.DATA.has(id):
  return
 clear()
 screen_mode = "grimoire_card"
 var card: Dictionary = Catalog.DATA[id]
 action(root,"Voltar ao grimório [Esc]",show_grimoire)
 var body: VBoxContainer = menu_panel(root,card_type_color(card))
 line(body,str(card.name),30).modulate = card_type_color(card)
 add_display_card(body,id)
 line(body,"%s | %s | Nível da carta %d | %d EN" % [Catalog.RARITY_NAMES[Catalog.RARITY[id]],type_name(card),card.level,CardVisual.display_cost(card)],19)
 line(body,"Coleção: %d/%d cópias | %s" % [profile.data.collection.get(id,0),Catalog.copy_limit(id),str(Champions.CLASS_NAMES[Catalog.EXCLUSIVE[id]]) if Catalog.EXCLUSIVE.has(id) else "Universal"],18)
 if Catalog.EXCLUSIVE.has(id) and not profile.data.unlocked.has(Catalog.EXCLUSIVE[id]):
  line(body,"Campeão exclusivo ainda bloqueado. A carta pode ser adquirida na loja.",16).modulate = Color("e6b88a")
 line(body,Catalog.describe(card),19)
 line(body,"COMO OBTER",21).modulate = Color("d5b575")
 for source in Grimoire.sources(id,profile.data):
  line(body,source,17)
 var recipes: Array = Grimoire.related(id,grimoire_all_recipes)
 line(root,"RECEITAS RELACIONADAS | %d" % recipes.size(),22)
 if recipes.is_empty():
  line(root,"Nenhuma receita registrada para esta carta.",17)
 for recipe in recipes:
  add_grimoire_recipe(root,recipe)
 action(root,"Voltar ao grimório",show_grimoire)

func show_shop() -> void:
 clear()
 screen_mode = "card_shop"
 line(root,"LOJA DE CARTAS | %d ouro" % profile.data.gold,32)
 line(root,"Colecao compartilhada. Compra direta, sem sorteios.",18)
 action(root,"Consultar grimório",open_grimoire.bind("shop","all"))
 if not profile.error_message.is_empty():
  line(root,profile.error_message)
 add_filters(root,shop_filter,false)
 var ids: Array[String] = filtered_cards(shop_filter)
 shop_page = clampi(shop_page,0,page_limit(ids.size()))
 var grid = GridContainer.new()
 grid.columns = 3
 grid.add_theme_constant_override("h_separation",10)
 grid.add_theme_constant_override("v_separation",10)
 root.add_child(grid)
 for i in range(shop_page*PAGE_SIZE,mini(ids.size(),(shop_page+1)*PAGE_SIZE)):
  var id: String = ids[i]
  var owned: int = int(profile.data.collection.get(id,0))
  var body: VBoxContainer = market_card(grid,id)
  line(body,"Colecao %d/%d | %d ouro" % [owned,Catalog.copy_limit(id),Catalog.price(id)],17)
  var label_value: String = "Limite atingido" if owned>=Catalog.copy_limit(id) else ("Ouro insuficiente" if int(profile.data.gold)<Catalog.price(id) else "Comprar")
  action(body,label_value,purchase_card.bind(id),not profile.readable or owned>=Catalog.copy_limit(id) or int(profile.data.gold)<Catalog.price(id))
 add_pages(root,shop_page,ids.size(),false)
 action(root,"Voltar aos campeoes" if preparation_context.is_empty() else "Voltar ao confronto",return_from_preparation)

func purchase_card(id: String) -> void:
 clear()
 screen_mode = "card_purchase"
 line(root,"Confirmar compra",30)
 var body: VBoxContainer = market_card(root,id)
 line(body,"%d ouro | Saldo: %d | Apos compra: %d" % [Catalog.price(id),profile.data.gold,int(profile.data.gold)-Catalog.price(id)])
 action(root,"Confirmar compra",finish_purchase.bind(id))
 action(root,"Cancelar",show_shop)

func finish_purchase(id: String) -> void:
 if profile.buy_card(id):
  play_sfx("purchase")
 show_shop()

func open_deck_editor(slot: int) -> void:
 if slot<0 or slot>=2 or profile.data.slots[slot].is_empty():
  return
 editor_slot = slot
 var entry: Dictionary = profile.data.slots[slot]
 editor_identity = entry.id
 draft_deck = entry.deck.duplicate()
 deck_filter = "all" if preparation_review_topics().is_empty() else "tactical"
 deck_page = 0
 deck_recipes_open = false
 deck_analysis_open = false
 deck_search = ""
 deck_sort = "catalog"
 deck_opening_key = ""
 deck_opening_cache.clear()
 saved_opening_key = ""
 saved_opening_cache.clear()
 show_deck_editor()

func toggle_deck_analysis() -> void:
 deck_analysis_open = not deck_analysis_open
 show_deck_editor()

func opening_for_draft() -> Dictionary:
 var sorted_deck: Array = draft_deck.duplicate()
 sorted_deck.sort()
 var key: String = ",".join(sorted_deck)
 if key!=deck_opening_key:
  deck_opening_key = key
  deck_opening_cache = DeckAnalysis.opening(sorted_deck)
 return deck_opening_cache

func opening_for_saved(deck: Array) -> Dictionary:
 var sorted_deck: Array = deck.duplicate()
 sorted_deck.sort()
 var key: String = ",".join(sorted_deck)
 if key!=saved_opening_key or saved_opening_cache.is_empty():
  saved_opening_key = key
  saved_opening_cache = DeckAnalysis.opening(sorted_deck)
 return saved_opening_cache

func restore_saved_draft() -> void:
 if screen_mode!="deck_editor" or not profile.readable or editor_slot<0 or editor_slot>=profile.data.slots.size():
  return
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or str(entry.id)!=editor_identity:
  return
 draft_deck = entry.deck.duplicate()
 deck_page = 0
 show_deck_editor()

func add_deck_comparison(parent: Node,entry: Dictionary,stats: Dictionary) -> void:
 var changes: Dictionary = DeckAnalysis.deck_changes(entry.deck,draft_deck)
 var body: VBoxContainer = menu_panel(parent,Color("82b9ae"))
 body.name = "DeckComparison"
 line(body,"BARALHO SALVO × RASCUNHO",21)
 if changes.added.is_empty() and changes.removed.is_empty():
  line(body,"As cópias são iguais às do baralho salvo.",16)
  return
 for group in [["added","Adicionadas"],["removed","Removidas"]]:
  var names: Array[String] = []
  for item in changes[group[0]]:
   names.append("%s ×%d" % [Catalog.DATA[item.id].name,int(item.count)])
  line(body,"%s: %s" % [group[1],"Nenhuma" if names.is_empty() else ", ".join(names)],16)
 var saved: Dictionary = DeckAnalysis.overview(entry.deck,entry.attributes)
 line(body,"Cartas: %d → %d | Custo médio base: %.2f → %.2f EN" % [saved.total,stats.total,saved.average,stats.average],16)
 line(body,"Receitas distintas: %d → %d | Combos sem material: %d → %d" % [saved.recipes.size(),stats.recipes.size(),saved.orphan_copies,stats.orphan_copies],16)
 line(body,"Ataques/combos: %d → %d | Ações: %d → %d | Armadilhas: %d → %d" % [int(saved.attack)+int(saved.combo),int(stats.attack)+int(stats.combo),saved.action,stats.action,saved.reaction,stats.reaction],16)
 if entry.deck.size()==Catalog.DECK_SIZE and draft_deck.size()==Catalog.DECK_SIZE:
  var delta: Dictionary = DeckAnalysis.opening_delta(opening_for_saved(entry.deck),opening_for_draft())
  if not delta.is_empty():
   line(body,"MÃO INICIAL | Salvo → Rascunho",18)
   for item in [["Ataque com energia inicial","attack"],["Par compatível","pair"],["Par com energia inicial","affordable"]]:
    var values: Dictionary = delta[item[1]]
    var difference: float = float(values.delta)
    line(body,"%s: %.1f%% → %.1f%% (%+.1f p.p.)" % [item[0],values.saved,values.draft,difference],16)
   line(body,"Probabilidades exatas de mãos de cinco cartas, não estimativas de vitória. Os efeitos e condições das jogadas não são simulados.",14)
 else:
  line(body,"Complete as 20 cartas para comparar as probabilidades das mãos iniciais.",15)
 var undo: Button = action(body,"Restaurar baralho salvo",restore_saved_draft,not profile.readable)
 undo.name = "RestoreSavedDraft"

func add_deck_analysis(parent: Node,stats: Dictionary) -> void:
 var body: VBoxContainer = menu_panel(parent,Color("82b9ae"))
 body.name = "DeckAnalysis"
 line(body,"ANALISE ESTRATEGICA | Curva de energia",21)
 line(body,"Ataques simples %d | Combos obrigatorios %d | Acoes %d | Armadilhas %d" % [stats.attack,stats.combo,stats.action,stats.reaction],17)
 line(body,"Energia inicial %d | Capacidade %d | Custo medio %.2f (sem materiais)" % [stats.initial_energy,stats.cap,stats.average],16)
 for key in DeckAnalysis.GROUPS:
  var row = HBoxContainer.new()
  body.add_child(row)
  var title: Label = inline_line(row,key+" EN",15)
  title.custom_minimum_size.x = 75
  var bar = ProgressBar.new()
  bar.name = "Cost"+key
  bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  bar.custom_minimum_size.y = 15
  bar.max_value = maxi(1,int(stats.total))
  bar.value = int(stats.curve[key])
  bar.show_percentage = false
  row.add_child(bar)
  var count: Label = inline_line(row,str(stats.curve[key]),15)
  count.custom_minimum_size.x = 34
  count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
 line(body,"Receitas distintas: %d ataque | %d suporte | %d armadilha" % [stats.fusion_types.attack,stats.fusion_types.action,stats.fusion_types.reaction],17)
 line(body,"%d de %d receitas cabem no custo da energia inicial." % [stats.opening_cost_pairs,stats.recipes.size()],16)
 for id in stats.orphans:
  line(body,"Sem material: "+str(Catalog.DATA[id].name),15).modulate = Color("e6b88a")
 for recipe in stats.over_cap:
  line(body,"Acima da capacidade: %s (%d EN)" % [recipe.card.name,recipe.card.cost],15).modulate = Color("e6b88a")
 if int(stats.total)==Catalog.DECK_SIZE:
  var opening: Dictionary = opening_for_draft()
  if int(opening.hands)>0:
   line(body,"MAO INICIAL | 5 cartas sem reposicao",19)
   for item in [["Ataque com energia inicial","attack"],["Pelo menos um par compativel","pair"],["Par que cabe na energia inicial","affordable"]]:
    line(body,"%s: %.1f%%" % [item[0],DeckAnalysis.percentage(int(opening[item[1]]),int(opening.hands))],16)
   line(body,"Calculado sobre %d maos equiprovaveis, contando copias fisicas. Custo nao garante condicoes de suporte; efeitos e compras posteriores nao entram no calculo." % int(opening.hands),14)
 else:
  line(body,"Complete as 20 cartas para calcular as chances da mao inicial.",15)

func add_deck_search(parent: Node) -> void:
 var row = HBoxContainer.new()
 parent.add_child(row)
 deck_search_field = LineEdit.new()
 deck_search_field.name = "DeckSearch"
 deck_search_field.placeholder_text = "Buscar carta pelo nome"
 deck_search_field.text = deck_search
 deck_search_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 deck_search_field.custom_minimum_size = Vector2(100,44)
 deck_search_field.text_submitted.connect(apply_deck_search)
 row.add_child(deck_search_field)
 var search_button: Button = action(row,"Buscar",submit_deck_search)
 search_button.size_flags_horizontal = Control.SIZE_SHRINK_END
 var clear_button: Button = action(row,"Limpar",apply_deck_search.bind(""))
 clear_button.size_flags_horizontal = Control.SIZE_SHRINK_END
 var sort_row = HBoxContainer.new()
 parent.add_child(sort_row)
 inline_line(sort_row,"Ordenar:",14)
 var options = OptionButton.new()
 options.name = "DeckSort"
 options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 options.custom_minimum_size.y = 44
 for value in ["Catalogo","Nome","Menor custo","Maior custo"]:
  options.add_item(value)
 options.select(["catalog","name","cost_asc","cost_desc"].find(deck_sort))
 options.item_selected.connect(change_deck_sort)
 sort_row.add_child(options)

func submit_deck_search() -> void:
 if is_instance_valid(deck_search_field):
  apply_deck_search(deck_search_field.text)

func apply_deck_search(value: String) -> void:
 deck_search = value.strip_edges()
 deck_page = 0
 show_deck_editor()

func change_deck_sort(index: int) -> void:
 var orders: Array = ["catalog","name","cost_asc","cost_desc"]
 if index<0 or index>=orders.size():
  return
 deck_sort = str(orders[index])
 deck_page = 0
 show_deck_editor()

func deck_card_before(first: String,second: String) -> bool:
 var a: Dictionary = Catalog.DATA[first]
 var b: Dictionary = Catalog.DATA[second]
 if int(a.cost)!=int(b.cost):
  if deck_sort=="cost_asc":
   return int(a.cost)<int(b.cost)
  if deck_sort=="cost_desc":
   return int(a.cost)>int(b.cost)
 var order: int = str(a.name).naturalnocasecmp_to(str(b.name))
 return first<second if order==0 else order<0

func toggle_deck_recipes() -> void:
 deck_recipes_open = not deck_recipes_open
 show_deck_editor()

func claim_fusion_seal_for_editor() -> void:
 if screen_mode=="deck_editor" and profile.claim_fusion_seal():
  show_deck_editor()

func show_deck_editor() -> void:
 if editor_slot<0 or editor_slot>=2:
  show_selection()
  return
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or entry.id!=editor_identity:
  show_selection()
  return
 clear()
 screen_mode = "deck_editor"
 line(root,"BARALHO | "+str(Champions.CLASS_NAMES[entry["class"]]),30)
 if Catalog.STARTER_ACTIVATORS.any(func(id): return int(profile.data.collection.get(id,0))==0):
  action(root,"Resgatar cartas iniciadoras gratuitas",claim_fusion_seal_for_editor,not profile.readable)
 line(root,"Cada fusão requer a própria carta iniciadora e os dois materiais indicados.",16).modulate = Color("78c9f4")
 var stats: Dictionary = DeckAnalysis.overview(draft_deck,entry.attributes)
 line(root,"%d/20 | %d ataques (min. 6) | %d acoes | %d armadilhas | Custo medio %.1f EN" % [stats.total,int(stats.attack)+int(stats.combo),stats.action,stats.reaction,stats.average],20)
 if int(stats.orphan_copies)>0:
  line(root,"%d carta(s) de combo sem material compativel no baralho." % int(stats.orphan_copies),16).modulate = Color("e6b88a")
 if not profile.error_message.is_empty():
  line(root,profile.error_message)
 var controls = HBoxContainer.new()
 root.add_child(controls)
 action(controls,"Salvar baralho",commit_deck,not Catalog.valid_deck(draft_deck,entry["class"],profile.data.collection))
 action(controls,"Baralho inicial atualizado",restore_starter_draft)
 action(controls,"Descartar alteracoes",return_from_preparation)
 var recipes: Array = stats.recipes
 var tools_row = HBoxContainer.new()
 root.add_child(tools_row)
 action(tools_row,("Ocultar" if deck_analysis_open else "Analisar")+" estrategia",toggle_deck_analysis)
 action(tools_row,("Ocultar" if deck_recipes_open else "Ver")+" receitas (%d)" % recipes.size(),toggle_deck_recipes)
 action(tools_row,"Testar rascunho",open_training.bind(editor_slot,true),not Catalog.valid_deck(draft_deck,entry["class"],profile.data.collection))
 action(tools_row,"Grimório",open_grimoire.bind("editor",str(entry["class"])))
 if editor_story_step()>=0:
  var practice: Button = action(root,"Testar rascunho contra o confronto atual",open_training.bind(editor_slot,true,true),not Catalog.valid_deck(draft_deck,entry["class"],profile.data.collection))
  practice.name = "DraftStoryPractice"
 if entry["class"]=="mage":
  add_mage_balance_hint(root)
 if deck_analysis_open:
  add_deck_analysis(root,stats)
  add_deck_comparison(root,entry,stats)
 if deck_recipes_open:
  var recipe_panel: VBoxContainer = menu_panel(root,Color("b69a65"))
  line(recipe_panel,"FUSOES POSSIVEIS COM O BARALHO ATUAL",20)
  if recipes.is_empty():
   line(recipe_panel,"Nenhum par compativel. Adicione uma carta que combine com outra do baralho.",16)
  for entry_recipe in recipes:
   var result: Dictionary = entry_recipe.card
   var affordability: String = " | Acima da capacidade" if int(result.cost)>int(stats.cap) else (" | 3 EN iniciais" if int(result.cost)<=int(stats.initial_energy) else " | Requer acumular")
   line(recipe_panel,(str(Catalog.DATA[result.activation].name)+" + " if not str(result.get("activation","")).is_empty() else "")+"%s + %s = %s | %s | %d EN%s" % [Catalog.DATA[entry_recipe.first].name,Catalog.DATA[entry_recipe.second].name,result.name,Catalog.fusion_kind(result),result.cost,affordability],16).modulate = card_type_color(result)
   line(recipe_panel,Catalog.describe(result),14)
 var split = HBoxContainer.new()
 split.add_theme_constant_override("separation",12)
 root.add_child(split)
 var deck_body: VBoxContainer = menu_panel(split,Color("b69a65"))
 var deck_panel: Control = deck_body.get_parent() as Control
 deck_panel.custom_minimum_size.x = 380
 deck_panel.size_flags_stretch_ratio = 0.8
 line(deck_body,"CARTAS DO BARALHO",22)
 for id in Catalog.DATA:
  var count: int = draft_deck.count(id)
  if count==0:
   continue
  var row = HBoxContainer.new()
  deck_body.add_child(row)
  add_icon(row,id,24)
  var labels = VBoxContainer.new()
  labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  row.add_child(labels)
  var name_label: Label = line(labels,"%s x%d | %d EN" % [Catalog.DATA[id].name,count,Catalog.DATA[id].cost],17)
  name_label.modulate = card_type_color(Catalog.DATA[id])
  if DeckAnalysis.orphan(id,draft_deck):
   line(labels,"SEM MATERIAL",12).modulate = Color("e6b88a")
  var remove_button: Button = action(row,"−",remove_draft.bind(id))
  remove_button.size_flags_horizontal = Control.SIZE_SHRINK_END
  remove_button.custom_minimum_size.x = 48
 var collection: VBoxContainer = menu_panel(split,Color("637f9f"))
 var collection_panel: Control = collection.get_parent() as Control
 collection_panel.size_flags_stretch_ratio = 1.5
 line(collection,"COLECAO DISPONIVEL",22)
 if deck_filter=="tactical":
  line(collection,"Opções da sua coleção. Considere custo e materiais; nenhuma carta será trocada automaticamente.",16)
 add_filters(collection,deck_filter,true)
 add_deck_search(collection)
 var ids: Array[String] = filtered_cards(deck_filter,entry["class"],true)
 if ids.is_empty():
  line(collection,"Nenhuma carta encontrada. Troque o filtro ou limpe a busca.",16)
 deck_page = clampi(deck_page,0,page_limit(ids.size()))
 var grid = GridContainer.new()
 grid.columns = 2
 collection.add_child(grid)
 for i in range(deck_page*PAGE_SIZE,mini(ids.size(),(deck_page+1)*PAGE_SIZE)):
  var id: String = ids[i]
  var owned: int = int(profile.data.collection[id])
  var used: int = draft_deck.count(id)
  var body: VBoxContainer = market_card(grid,id)
  line(body,"%d/%d copias em uso | Limite %d" % [used,owned,Catalog.copy_limit(id)],16)
  if deck_filter=="tactical":
   var options: Array[String] = tactical_card_options(id)
   for option in options.slice(0,3):
    line(body,str(option),14).modulate = Color("82d8cc")
  var links: Array = DeckAnalysis.relations(id,draft_deck)
  if not links.is_empty():
   line(body,"SINERGIA | %d receita(s) com o baralho" % links.size(),14).modulate = Color("f0d39b")
   for i_link in range(mini(2,links.size())):
    var link: Dictionary = links[i_link]
    line(body,"%s = %s (%d EN)" % [Catalog.DATA[link.other].name,link.card.name,link.card.cost],14)
  elif Catalog.DATA[id].type=="combo":
   line(body,"Precisa de material compativel.",14).modulate = Color("e6b88a")
  action(body,"Adicionar",add_draft.bind(id),draft_deck.size()>=Catalog.DECK_SIZE or used>=mini(owned,Catalog.copy_limit(id)))
 add_pages(collection,deck_page,ids.size(),true)
 line(root,"O baralho anterior permanece intacto ate salvar.",18)

func remove_draft(id: String) -> void:
 draft_deck.erase(id)
 show_deck_editor()

func add_draft(id: String) -> void:
 if editor_slot<0 or editor_slot>=2 or draft_deck.size()>=Catalog.DECK_SIZE:
  return
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or entry.id!=editor_identity or not Catalog.allowed(id,entry["class"]):
  return
 if draft_deck.count(id)>=mini(int(profile.data.collection.get(id,0)),Catalog.copy_limit(id)):
  return
 draft_deck.append(id)
 show_deck_editor()

func commit_deck() -> void:
 if profile.save_deck(editor_slot,editor_identity,draft_deck):
  return_from_preparation()
 else:
  show_deck_editor()

func show_champion_shop() -> void:
 clear()
 line(root,"LOJA DE CAMPEOES | %d ouro" % profile.data.gold,32)
 line(root,"Desbloqueios permanentes, compartilhados entre os dois espacos.",18)
 if not profile.error_message.is_empty():
  line(root,profile.error_message)
 var grid = HBoxContainer.new()
 root.add_child(grid)
 for id in ["warrior","mage","hunter","samurai","renegade"]:
  var body: VBoxContainer = menu_panel(grid,Color("b69a65") if profile.data.unlocked.has(id) else Color("596473"))
  add_champion_preview(body,id,140)
  line(body,Champions.CLASS_NAMES[id],22)
  line(body,CLASS_HINTS[id],16)
  line(body,unlock_status(id),17)
  if not profile.data.unlocked.has(id) and Champions.CLASS_PRICES.has(id):
   action(body,"Comprar",confirm_champion_purchase.bind(id),not profile.readable or int(profile.data.gold)<int(Champions.CLASS_PRICES[id]))
  else:
   line(body,"Disponivel para criar" if profile.data.unlocked.has(id) else "Recompensa especial",16)
 action(root,"Voltar aos campeoes",show_selection)

func confirm_champion_purchase(id: String) -> void:
 clear()
 line(root,"Desbloquear "+str(Champions.CLASS_NAMES[id])+"?",30)
 line(root,"Preco: %d ouro. Nao ocupa um espaco ate criar o campeao." % Champions.CLASS_PRICES[id])
 action(root,"Confirmar compra",finish_champion_purchase.bind(id))
 action(root,"Cancelar",show_champion_shop)

func finish_champion_purchase(id: String) -> void:
 if profile.buy_champion(id):
  play_sfx("purchase")
 show_champion_shop()

func next_campaign_scene() -> void:
 if training_active or screen_mode!="combat" or not result_saved or game.winner!=0 or playback_busy or is_instance_valid(card_preview):
  return
 story_transition = str(Campaign.scene(campaign_index).after)
 if challenge_active and Campaign.is_chapter_end(campaign_index):
  show_challenge_end()
  return
 campaign_index += 1
 prepare_campaign_scene()

func retry_campaign_scene() -> void:
 if training_active or screen_mode!="combat" or not result_saved or game.winner!=1 or challenge_active or playback_busy or is_instance_valid(card_preview):
  return
 story_transition = "A derrota nao encerra a historia. Prepare-se para tentar novamente."
 prepare_campaign_scene()

# Layout de combate separado da apresentacao das cenas da historia.
func arena_pose(stage_size: Vector2,side: int) -> Dictionary:
 var ratio: float = clampf((stage_size.y-48.0)/170.0,0.60,1.18)*clampf(stage_size.x/850.0,0.68,1.0)
 return {"position":Vector2(stage_size.x*(0.28 if side==0 else 0.72),maxf(0.0,stage_size.y-20.0)),"ratio":ratio}

func position_combat_actors(stage: Control,actors: Array[AnimatedSprite2D]) -> void:
 for side in range(actors.size()):
  var actor: AnimatedSprite2D = actors[side]
  if not is_instance_valid(actor):
   continue
  var pose: Dictionary = arena_pose(stage.size,side)
  actor.position = pose.position
  var base_scale: Vector2 = actor.get_meta("arena_base_scale",actor.scale)
  actor.scale = base_scale*float(pose.ratio)

func add_arena(own: Dictionary,enemy: Dictionary) -> void:
 var arena = Control.new()
 arena.name = "CombatArena"
 arena_layer = arena
 arena.custom_minimum_size = Vector2(0,170)
 arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
 arena.clip_contents = true
 root.add_child(arena)
 add_stage_backdrop(arena,campaign_index)
 for side in range(2):
  var sprite = Actor.new()
  arena.add_child(sprite)
  var requested: String = combat_actor_id(side)
  sprite.configure(available_actor(requested),side==1)
  sprite.scale *= 0.60
  if side==1:
   style_enemy_actor(sprite)
  sprite.set_meta("arena_base_scale",sprite.scale)
  add_actor_shadow(sprite)
  sprite.act("death" if game.winner==1-side else "idle")
  arena_actors.append(sprite)
 arena.resized.connect(position_combat_actors.bind(arena,arena_actors.duplicate()))
 position_combat_actors(arena,arena_actors)
 # The status panels sit above the animated battlefield.
 update_boss_power_display(boss_power_shown)

func update_boss_power_display(used: bool) -> void:
 boss_power_shown = used
 if is_instance_valid(boss_power_label):
  boss_power_label.text = BossVisual.power_text(game.enemy_power,used)
  boss_power_label.tooltip_text = BossVisual.power_hint(game.enemy_power,used)
  boss_power_label.modulate = Color("8a93a3") if used else BossVisual.EFFECT_COLORS.get(str(game.enemy_power.get("effect","")),Color("e9c16e"))
 if is_instance_valid(boss_power_marker):
  boss_power_marker.modulate.a = 0.28 if used else 1.0
 if arena_actors.size()==2 and is_instance_valid(arena_actors[1]):
  BossVisual.set_consumed(arena_actors[1].get_node_or_null("BossSeal"),used)

func update_arena_health(side: int,hp: int) -> void:
 if side<arena_bars.size() and is_instance_valid(arena_bars[side]):
  arena_bars[side].value = float(hp)
 if side<arena_hp_texts.size() and is_instance_valid(arena_hp_texts[side]):
  var title: String = str(Champions.CLASS_NAMES[champion]) if side==0 else rival_name
  arena_hp_texts[side].text = "%s | %d/%d HP" % [title,hp,int(game.sides[side].max_hp)]

func update_arena_turn(side: int) -> void:
 if not is_instance_valid(arena_turn_label):
  return
 arena_turn_label.text = ("VITORIA" if game.winner==0 else "DERROTA") if game.winner!=-1 and not playback_busy else ("SEU TURNO" if side==0 else "INIMIGO")
 arena_turn_label.modulate = Color("e9d09c") if side==0 else Color("e3a7a1")

func available_actor(id: String) -> String:
 if Actor.source_kind(id)!="missing":
  return id
 return str({"hunter":"warrior","samurai":"warrior","eye":"wizard","goblin":"blood","mushroom":"blood","skeleton":"warrior"}.get(id,"warrior"))

func add_icon(parent: Node,id: String,side: int) -> void:
 var path: String = card_icon_path(id)
 if not ResourceLoader.exists(path):
  return
 var picture = TextureRect.new()
 picture.texture = load(path) as Texture2D
 picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 picture.custom_minimum_size = Vector2(side,side)
 parent.add_child(picture)

func sound_for(id: String) -> AudioStream:
 if sound_cache.has(id):
  return sound_cache[id]
 var path: String = "res://assets/duel/sfx/"+id+".wav"
 var stream: AudioStream
 if ResourceLoader.exists(path):
  stream = load(path) as AudioStream
 if stream==null:
  stream = DuelAudio.cue(id)
 sound_cache[id] = stream
 return stream

func play_sfx(id: String) -> void:
 if sfx_volume<=0 or DisplayServer.get_name()=="headless" or sfx_players.is_empty():
  return
 var stream: AudioStream = sound_for(id)
 if stream==null:
  return
 var voice: AudioStreamPlayer = null
 for candidate in sfx_players:
  if not candidate.playing:
   voice = candidate
   break
 if voice==null:
  voice = sfx_players[sfx_cursor]
  sfx_cursor = (sfx_cursor+1)%sfx_players.size()
  voice.stop()
 voice.stream = stream
 # Reserva margem para ate quatro vozes simultaneas.
 voice.volume_db = linear_to_db(float(sfx_volume)/100.0)-15.0
 voice.play()

# Partituras pequenas sintetizadas em uma thread de trabalho, sem bloquear
# o desenho da arena. Somente a thread principal cria e toca AudioStreamWAV.
func prime_music(id: String) -> void:
 if music_volume<=0 or DisplayServer.get_name()=="headless" or not id in DuelMusic.IDS or music_cache.has(id) or music_thread!=null:
  return
 music_build_id = id
 music_thread = Thread.new()
 var error: Error = music_thread.start(DuelMusic.render_pcm.bind(id))
 if error!=OK:
  music_thread = null
  music_cache[id] = null
  music_build_id = ""

func _process(_delta: float) -> void:
 if music_thread==null or music_thread.is_alive():
  return
 var id: String = music_build_id
 var result: Variant = music_thread.wait_to_finish()
 music_thread = null
 music_build_id = ""
 music_cache[id] = DuelMusic.stream_from_pcm(id,result) if result is PackedByteArray else null
 if not music_requested.is_empty():
  sync_music(music_requested)

func _exit_tree() -> void:
 # Thread deve ser coletada ao sair, mesmo se o jogador abandonar a cena.
 if music_thread!=null and music_thread.is_started():
  music_thread.wait_to_finish()
 music_thread = null

func sync_music(id: String) -> void:
 if not is_instance_valid(music_player):
  return
 if id.is_empty() or music_volume<=0 or DisplayServer.get_name()=="headless":
  music_requested = ""
  music_id = ""
  music_player.stop()
  return
 music_requested = id
 music_player.volume_db = linear_to_db(float(music_volume)/100.0)-12.0
 # Nao reinicia loops em cada render; fanfarras terminadas tambem nao repetem.
 if id==music_id:
  return
 music_player.stop()
 music_id = ""
 if not music_cache.has(id):
  prime_music(id)
  return
 var stream: AudioStream = music_cache[id]
 if stream==null:
  return
 music_player.stream = stream
 music_id = id
 music_player.play()

func sync_ambience(id: String) -> void:
 if not is_instance_valid(ambience_player):
  return
 if id.is_empty() or ambience_volume<=0 or DisplayServer.get_name()=="headless":
  ambience_player.stop()
  ambience_id = ""
  return
 ambience_player.volume_db = linear_to_db(float(ambience_volume)/100.0)-12.0
 if ambience_id==id and ambience_player.playing:
  return
 ambience_player.stop()
 var key: String = "ambience:"+id
 if not sound_cache.has(key):
  sound_cache[key] = DuelAudio.ambience(id)
 ambience_player.stream = sound_cache[key]
 ambience_id = id if ambience_player.stream!=null else ""
 if not ambience_id.is_empty():
  ambience_player.play()

func show_asset_credits() -> void:
 clear()
 line(root,"CREDITOS",32)
 line(root,"Card Rogue: seis conjuntos vetoriais de contingencia, editaveis, incluidos no repositorio.",16)
 line(root,"Card Rogue: efeitos sonoros e ambientes sintetizados por codigo original.",16)
 line(root,"Card Rogue: quatro temas instrumentais originais, partituras e MIDI no repositorio.",16)
 line(root,"LuizMelo: Huntress, Martial Hero 2 e Monsters Creatures Fantasy (CC0).")
 line(root,"https://luizmelo.itch.io/monsters-creatures-fantasy",16)
 line(root,"Matt Firth (shikashipx) e game-icons.net: Shikashi Fantasy Icons v2. Icones recortados para o jogo; CC BY.")
 line(root,"https://shikashipx.itch.io/shikashis-fantasy-icons-pack",16)
 line(root,"https://game-icons.net/ | https://creativecommons.org/licenses/by/3.0/ | https://creativecommons.org/licenses/by/4.0/",16)
 line(root,"PVFX Foundry 1.3 por Pixel VFX Studio: folhas renderizadas CC0 1.0.")
 line(root,"Chequered Ink: 400 Sounds Pack. Uso comercial autorizado; nao revender como assets proprios.")
 line(root,"https://ci.itch.io/400-sounds-pack",16)
 action(root,"Voltar",show_selection)

func menu_panel(parent: Node,edge: Color) -> VBoxContainer:
 var panel = PanelContainer.new()
 panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 panel.add_theme_stylebox_override("panel",card_style(Color("222b39"),edge))
 parent.add_child(panel)
 var body = VBoxContainer.new()
 body.add_theme_constant_override("separation",5)
 panel.add_child(body)
 return body

func unlock_status(id: String) -> String:
 if profile.data.unlocked.has(id):
  return "Desbloqueado"
 if Champions.CLASS_PRICES.has(id):
  return "%d ouro" % Champions.CLASS_PRICES[id]
 return "Venca a torre 3"

func add_champion_preview(parent: Node,id: String,height_value: int) -> void:
 var stage = Control.new()
 stage.custom_minimum_size.y = height_value
 stage.clip_contents = true
 parent.add_child(stage)
 var bg = ColorRect.new()
 bg.color = Color("171f2a")
 bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
 stage.add_child(bg)
 var actor = Actor.new()
 stage.add_child(actor)
 var asset_id: String = str({"warrior":"warrior","mage":"wizard","renegade":"demon","hunter":"hunter","samurai":"samurai"}[id])
 actor.configure(available_actor(asset_id),false)
 actor.scale *= 0.40
 stage.resized.connect(position_preview.bind(stage,actor))
 position_preview(stage,actor)

func position_preview(stage: Control,actor: AnimatedSprite2D) -> void:
 actor.position = Vector2(stage.size.x*0.5,stage.size.y-14.0)

func market_card(parent: Node,id: String) -> VBoxContainer:
 var c: Dictionary = Catalog.DATA[id]
 var body: VBoxContainer = menu_panel(parent,card_type_color(c))
 var heading: Label = line(body,str(c.name),20)
 heading.modulate = Color("f2ebdc")
 add_display_card(body,id)
 line(body,"%s | %s | %d EN" % [Catalog.RARITY_NAMES[Catalog.RARITY[id]],type_name(c),CardVisual.display_cost(c)],16).modulate = Color(RARITY_COLORS[Catalog.RARITY[id]])
 line(body,CardVisual.primary(c),18).modulate = card_type_color(c)
 line(body,Champions.CLASS_NAMES[Catalog.EXCLUSIVE[id]] if Catalog.EXCLUSIVE.has(id) else "Universal",15)
 line(body,base_description(id),16)
 var recipes: String = Catalog.extra_recipe_text(id)
 if not recipes.is_empty():
  var note: Label = line(body,"Fusoes: "+recipes,14)
  note.modulate = Color("cbbd99")
 return body

# Contexto restrito ao editor aberto a partir do resultado do confronto.
func preparation_review_topics() -> Array:
 if preparation_context.is_empty() or editor_slot!=int(preparation_context.get("slot",-1)) or editor_identity!=str(preparation_context.get("identity","")):
  return []
 if int(preparation_context.get("checkpoint",-1))!=int(profile.data.campaign_step):
  return []
 return preparation_context.get("review_topics",[])

func tactical_card_options(id: String) -> Array[String]:
 if editor_slot<0 or editor_slot>=profile.data.slots.size():
  return []
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or str(entry.id)!=editor_identity or not Catalog.allowed(id,entry["class"]) or int(profile.data.collection.get(id,0))<=0:
  return []
 var cap: int = DuelEngine.ENERGY_LIMIT+int(Champions.bonuses(entry.attributes).capacity)
 return DeckAnalysis.tactical_options(id,draft_deck,preparation_review_topics(),cap)

func filtered_cards(filter: String,hero: String = "",owned_only: bool = false) -> Array[String]:
 var result: Array[String] = []
 for id in Catalog.DATA:
  var card: Dictionary = Catalog.DATA[id]
  if not hero.is_empty() and not Catalog.allowed(id,hero):
   continue
  if owned_only and not profile.data.collection.has(id):
   continue
  if filter=="attack" and not Catalog.is_offensive(card):
   continue
  if filter=="action" and card.type!="action":
   continue
  if filter=="reaction" and card.type!="reaction":
   continue
  if filter=="exclusive" and not Catalog.EXCLUSIVE.has(id):
   continue
  if owned_only and filter=="tactical" and tactical_card_options(id).is_empty():
   continue
  if owned_only and not DeckAnalysis.matches(id,filter,draft_deck,profile.data.collection):
   continue
  if owned_only and not deck_search.is_empty() and not str(card.name).to_lower().contains(deck_search.to_lower()) and not str(id).contains(deck_search.to_lower()):
   continue
  result.append(id)
 if owned_only and deck_sort!="catalog":
  result.sort_custom(deck_card_before)
 return result

func add_filters(parent: Node,current: String,editor: bool) -> void:
 var row = HBoxContainer.new()
 parent.add_child(row)
 for id in ["all","attack","action","reaction","exclusive"]:
  var names: Dictionary = {"all":"Todas","attack":"Ataques","action":"Acoes","reaction":"Reacoes","exclusive":"Exclusivas"}
  var b: Button = action(row,names[id],set_filter.bind(id,editor),current==id)
  b.add_theme_font_size_override("font_size",15)
 if editor:
  var strategic = HBoxContainer.new()
  parent.add_child(strategic)
  for id in ["combo","synergy","cheap","expensive","free_copy"]:
   var names: Dictionary = {"combo":"Combos","synergy":"Sinergia","cheap":"0-1 EN","expensive":"4+ EN","free_copy":"Copias livres"}
   var button: Button = action(strategic,names[id],set_filter.bind(id,true),current==id)
   button.add_theme_font_size_override("font_size",14)
   button.clip_text = true
  if not preparation_review_topics().is_empty():
   var tactical_button: Button = action(parent,"Cartas úteis contra a última dificuldade",set_filter.bind("tactical",true),current=="tactical")
   tactical_button.name = "DeckTacticalFilter"

func set_filter(value: String,editor: bool) -> void:
 if editor:
  deck_filter = value
  deck_page = 0
  show_deck_editor()
 else:
  shop_filter = value
  shop_page = 0
  show_shop()

func page_limit(count: int) -> int:
 return maxi(0,ceili(float(count)/float(PAGE_SIZE))-1)

func add_pages(parent: Node,page: int,count: int,editor: bool) -> void:
 var row = HBoxContainer.new()
 parent.add_child(row)
 action(row,"Anterior",move_page.bind(-1,editor),page<=0)
 line(row,"%d/%d | %d cartas" % [page+1,page_limit(count)+1,count],16)
 action(row,"Proxima",move_page.bind(1,editor),page>=page_limit(count))

func move_page(delta: int,editor: bool) -> void:
 if editor:
  deck_page += delta
  show_deck_editor()
 else:
  shop_page += delta
  show_shop()

func challenge_progress() -> String:
 if not challenge_active:
  return ""
 match tower_number:
  1: return "Meta: ate 8 rodadas"
  2: return "Meta: >= 50% HP ao vencer"
  3: return "Meta: ate 2 reacoes"
 return ""

func show_missions() -> void:
 clear()
 line(root,"MISSOES E CONQUISTAS",32)
 line(root,"%d/%d resgatadas | %d disponiveis | Ouro: %d" % [profile.data.claimed_missions.size(),Missions.DATA.size(),Missions.ready_count(profile.data),profile.data.gold],20)
 line(root,"Metas permanentes da conta. Apagar um campeao nao apaga conquistas. Vitorias contabilizadas a partir da atualizacao 0.0.43.",17)
 if not profile.error_message.is_empty():
  line(root,profile.error_message,18)
 action(root,"Voltar aos campeoes",show_selection)
 var grid = GridContainer.new()
 grid.columns = 3
 grid.add_theme_constant_override("h_separation",10)
 grid.add_theme_constant_override("v_separation",10)
 root.add_child(grid)
 var ordered: Array = []
 for state in [0,1,2]:
  for id in Missions.DATA:
   var rank: int = 2 if profile.data.claimed_missions.has(id) else (0 if Missions.ready(profile.data,id) else 1)
   if rank==state:
    ordered.append(id)
 for id in ordered:
  var task: Dictionary = Missions.DATA[id]
  var claimed: bool = profile.data.claimed_missions.has(id)
  var ready: bool = Missions.ready(profile.data,id)
  var body: VBoxContainer = menu_panel(grid,Color("b69a65") if ready else (Color("659f83") if claimed else Color("596473")))
  line(body,str(task.name),22)
  line(body,str(Missions.METRICS[task.metric]),16)
  var value: int = mini(Missions.progress(profile.data,id),int(task.target))
  var meter = ProgressBar.new()
  meter.max_value = float(task.target)
  meter.value = float(value)
  meter.custom_minimum_size.y = 20
  meter.show_percentage = false
  body.add_child(meter)
  line(body,"%d/%d | %d ouro" % [value,task.target,task.gold],17)
  action(body,"Resgatada" if claimed else ("Resgatar" if ready else "Em progresso"),claim_mission_reward.bind(id),not ready or not profile.readable)
 action(root,"Voltar aos campeoes",show_selection)

func claim_mission_reward(id: String) -> void:
 if profile.claim_mission(id):
  play_sfx("purchase")
 show_missions()

func type_name(card: Dictionary) -> String:
 return CardVisual.category(card)

func card_type_color(card: Dictionary) -> Color:
 return CardVisual.color(card)

# Aplica somente uma troca, no rascunho, sem compra nem gravacao.
func add_mage_balance_hint(parent: Node) -> void:
 if draft_deck.count("burning_bolt")>=2 or not draft_deck.has("ward"):
  return
 var body: VBoxContainer = menu_panel(parent,Color("82b9ae"))
 body.name = "MageBalanceHint"
 line(body,"MAGO | Ajuste recomendado",20).modulate = Color("a7e3d3")
 line(body,"Trocar uma Barreira mágica por Chama persistente. No baralho inicial, a troca melhorou 30/128 para 53/128 vitórias em simulações IA contra IA.",16)
 line(body,"O resultado não garante vantagem no seu baralho personalizado.",14)
 var proposal: Array = Catalog.mage_balance_deck(draft_deck,profile.data.collection)
 if int(profile.data.collection.get("burning_bolt",0))<=draft_deck.count("burning_bolt"):
  line(body,"Falta uma cópia de Chama persistente. Disponível na loja por %d ouro; não será comprada automaticamente." % Catalog.price("burning_bolt"),16).modulate = Color("e6b88a")
 var button: Button = action(body,"Experimentar troca no rascunho",apply_mage_balance_hint,proposal.is_empty() or not profile.readable)
 button.name = "MageBalanceApply"

func apply_mage_balance_hint() -> void:
 if editor_slot<0 or editor_slot>=2 or not profile.readable:
  return
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or entry.id!=editor_identity or entry["class"]!="mage":
  return
 var proposal: Array = Catalog.mage_balance_deck(draft_deck,profile.data.collection)
 if proposal.is_empty():
  return
 draft_deck = proposal
 show_deck_editor()

func restore_starter_draft() -> void:
 if editor_slot<0 or editor_slot>=2:
  return
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or entry.id!=editor_identity:
  return
 draft_deck = Catalog.initial_deck(entry["class"],profile.data.collection)
 show_deck_editor()

func combat_actor_id(side: int) -> String:
 if side==0:
  return champion_actor(champion)
 if tower_number>0:
  return tower_enemy_actor(tower_route[tower_floor])
 return champion_actor(rival) if training_active else ("wizard" if rival=="mage" else "warrior")

func add_combat_hud(own: Dictionary,enemy: Dictionary) -> void:
 var row = HBoxContainer.new()
 row.name = "CombatResources"
 row.add_theme_constant_override("separation",8)
 root.add_child(row)
 for side in range(2):
  if side==1:
   var turn_panel = PanelContainer.new()
   turn_panel.name = "TurnPanel"
   turn_panel.custom_minimum_size.x = 130
   var turn_style: StyleBoxFlat = card_style(Color("322a20"),Color("d3b277"))
   turn_style.content_margin_top = 4
   turn_style.content_margin_bottom = 4
   turn_panel.add_theme_stylebox_override("panel",Presentation.skin("gold",turn_style))
   row.add_child(turn_panel)
   arena_turn_label = Label.new()
   arena_turn_label.name = "ArenaTurn"
   arena_turn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
   arena_turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
   arena_turn_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
   arena_turn_label.clip_text = true
   arena_turn_label.add_theme_font_size_override("font_size",16)
   turn_panel.add_child(arena_turn_label)
  var state: Dictionary = own if side==0 else enemy
  var panel = PanelContainer.new()
  panel.name = "PlayerResources" if side==0 else "EnemyResources"
  panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  var tint: Color = Color("82b9ae") if side==0 else Color("bf777c")
  var surface: StyleBoxFlat = card_style(Color("202b36") if side==0 else Color("292735"),tint.darkened(0.25))
  surface.content_margin_top = 4
  surface.content_margin_bottom = 4
  surface.set_border_width_all(1)
  panel.add_theme_stylebox_override("panel",Presentation.skin("frame",surface))
  row.add_child(panel)
  var inside = HBoxContainer.new()
  inside.add_theme_constant_override("separation",6)
  panel.add_child(inside)
  var portrait_texture: Texture2D = Presentation.portrait(combat_actor_id(side))
  if portrait_texture!=null:
   var portrait = TextureRect.new()
   portrait.name = "CombatPortrait"
   portrait.texture = portrait_texture
   portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
   portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
   portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
   portrait.custom_minimum_size = Vector2(42,42)
   portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
   inside.add_child(portrait)
  var group = VBoxContainer.new()
  group.name = "ArenaHealth%d" % side
  group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  group.add_theme_constant_override("separation",1)
  inside.add_child(group)
  var health_row = HBoxContainer.new()
  health_row.add_theme_constant_override("separation",5)
  group.add_child(health_row)
  var hp: Label = inline_line(health_row,"",14,true)
  hp.name = "HealthText"
  hp.custom_minimum_size.x = 155
  hp.size_flags_stretch_ratio = 1.5
  hp.modulate = Color("e1f0dc") if side==0 else Color("ffe1d5")
  hp.tooltip_text = str(Champions.CLASS_NAMES[champion]) if side==0 else rival_name+"\n"+rival_hint
  arena_hp_texts.append(hp)
  var bar = ProgressBar.new()
  bar.name = "HealthMeter"
  bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
  bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
  bar.custom_minimum_size = Vector2(55,12)
  bar.max_value = float(state.max_hp)
  bar.value = float(state.hp)
  bar.show_percentage = false
  var health_track = StyleBoxFlat.new()
  health_track.bg_color = Color("101720")
  health_track.border_color = Color("566071")
  health_track.set_border_width_all(1)
  health_track.set_corner_radius_all(3)
  bar.add_theme_stylebox_override("background",health_track)
  var health_fill = StyleBoxFlat.new()
  health_fill.bg_color = Color("72ab8d") if side==0 else Color("bf6967")
  health_fill.set_corner_radius_all(3)
  bar.add_theme_stylebox_override("fill",health_fill)
  health_row.add_child(bar)
  arena_bars.append(bar)
  if side==1 and not game.enemy_power.is_empty():
   boss_power_marker = BossVisual.threshold(bar,BossVisual.EFFECT_COLORS.get(str(game.enemy_power.effect),Color("e9c16e")))
  update_arena_health(side,int(state.hp))
  var hand_count: int = own.hand.size() if side==0 else int(enemy.hand_count)
  var counts: Label = inline_line(health_row,"Mão %d" % hand_count,12)
  counts.modulate = Color("aab8c9")
  counts.tooltip_text = "Quantidade pública de cartas na mão; identidades do rival permanecem ocultas."
  var energy_row = HBoxContainer.new()
  energy_row.add_theme_constant_override("separation",5)
  group.add_child(energy_row)
  var badge: Label = inline_line(energy_row,"",14,true)
  badge.name = "EnergyText"
  badge.modulate = Color("a4dded")
  badge.custom_minimum_size.x = 108
  energy_labels.append(badge)
  var meter = ProgressBar.new()
  meter.name = "EnergyMeter"
  meter.custom_minimum_size = Vector2(55,12)
  meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
  meter.show_percentage = false
  meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
  var track: StyleBoxFlat = card_style(Color("141d28"),Color("4b5b70"))
  track.set_border_width_all(1)
  track.set_corner_radius_all(3)
  track.content_margin_top = 1
  track.content_margin_bottom = 1
  meter.add_theme_stylebox_override("background",track)
  var fill = StyleBoxFlat.new()
  fill.bg_color = Color("63b6d6")
  fill.set_corner_radius_all(3)
  meter.add_theme_stylebox_override("fill",fill)
  energy_row.add_child(meter)
  energy_bars.append(meter)
  update_energy(side,int(state.energy))
  var labels: Array[String] = []
  for id in state.get("statuses",{}):
   labels.append("%s %dT" % [Catalog.STATUS_NAMES[id],state.statuses[id].remaining])
  if int(state.get("regen_ticks",0))>0:
   labels.append("Regeneração %dT" % int(state.regen_ticks))
  var status_label: Label = inline_line(energy_row," | ".join(labels) if not labels.is_empty() else "Sem efeitos",12,true)
  status_label.custom_minimum_size.x = 100
  status_label.name = "Effects"
  status_label.modulate = Color("f1c58e") if not labels.is_empty() else Color("aab8c9")
  status_label.tooltip_text = status_label.text
  status_labels.append(status_label)
 update_arena_turn(int(game.active))

func update_energy(side: int,value: int) -> void:
 if side<0 or side>=energy_labels.size() or not is_instance_valid(energy_labels[side]):
  return
 var cap: int = int(game.sides[side].cap)
 var shown: int = clampi(value,0,cap)
 var owner: String = "VOCÊ" if side==0 else "RIVAL"
 energy_labels[side].text = "%s | %d/%d EN" % [owner,shown,cap]
 energy_labels[side].tooltip_text = "%d de %d energia | +%d por turno" % [shown,cap,DuelEngine.ENERGY_GAIN]
 if side<energy_bars.size() and is_instance_valid(energy_bars[side]):
  energy_bars[side].max_value = float(cap)
  energy_bars[side].value = float(shown)

func status_vfx(id: String) -> String:
 return "fire" if id=="burn" else id

func fusion_visual(event: Dictionary) -> Dictionary:
 var material: String = str(event.get("material",""))
 if material.is_empty() or event.get("school")=="counter":
  return {}
 return FusionFX.profile(str(event.get("id","")),material)

func hit_vfx(event: Dictionary) -> String:
 var visual: Dictionary = fusion_visual(event)
 if not visual.is_empty():
  return str(visual.impact)
 var id: String = str(event.get("id",""))
 var mapping: Dictionary = {"fire":"fire","burning_bolt":"fire","venom_dart":"poison","bleeding_cut":"bleed","hunter_arrow":"arrow","renegade_fangs":"bleed","renegade_hunger":"bleed","siphon":"bleed","warrior_crush":"heavy","heavy":"heavy","shield_break":"heavy","arcane_barrage":"lightning","arcane_combo":"arcane","arcane":"arcane","ember_cut":"fire","toxic_combo":"poison","mage_emberstorm":"fire","renegade_reap":"bleed","hunter_venom":"poison","warrior_breaker":"heavy","samurai_tri_cut":"slash","warrior_hammerfall":"heavy","hunter_crippling_shot":"arrow","samurai_crosscut":"slash","renegade_bloodbrand":"bleed","warrior_execution":"heavy","warrior_rend_guard":"heavy","mage_channel":"arcane","mage_affliction":"lightning","hunter_finish":"arrow","hunter_opportunist":"arrow","samurai_breath":"slash","samurai_sever":"slash","warrior_iron_march":"heavy","mage_shattered_prism":"arcane","hunter_dawn_arrow":"arrow","hunter_venom_ambush":"poison","samurai_echo_blade":"slash","renegade_void_reap":"bleed","hunter_stalking_arrow":"arrow","warrior_iron_finish":"heavy","mage_arcane_harvest":"arcane","samurai_last_edge":"slash","renegade_blood_return":"bleed","open_path":"heavy"}
 return str(mapping.get(id,"counter" if event.get("school")=="counter" else ("arcane" if event.get("school")=="magic" else "slash")))

# Non-blocking layers (cast, sword arc, spark) coexist with the awaited impact.
func spawn_vfx(id: String,side: int,flipped: bool = false,size_factor: float = 1.0) -> AnimatedSprite2D:
 if not animate_motion or DisplayServer.get_name()=="headless" or arena_actors.size()!=2 or not is_instance_valid(arena_layer) or side<0 or side>1:
  return null
 var frames: SpriteFrames = cached_vfx(id)
 if frames==null:
  return null
 var fx = AnimatedSprite2D.new()
 fx.sprite_frames = frames
 fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 fx.flip_h = flipped
 fx.position = arena_actors[side].position-Vector2(0,45)
 var cell: float = float(frames.get_frame_texture("effect",0).get_width())
 fx.scale = Vector2.ONE*(clampf(arena_layer.size.y*0.52,74.0,160.0)/maxf(cell,1.0))*size_factor
 fx.z_index = 5
 arena_layer.add_child(fx)
 fx.animation_finished.connect(fx.queue_free,CONNECT_ONE_SHOT)
 fx.play("effect")
 return fx

func play_vfx(id: String,side: int,flipped: bool = false) -> void:
 var fx: AnimatedSprite2D = spawn_vfx(id,side,flipped)
 if fx==null:
  # Preserve the older optional asset pack as fallback for new effect aliases.
  var fallback: String = str({"dodge":"counter","cleanse":"heal","dispel":"counter"}.get(id,""))
  if not fallback.is_empty():
   fx = spawn_vfx(fallback,side,flipped)
 if fx==null:
  return
 var duration: float = float(fx.sprite_frames.get_frame_count("effect"))/24.0+0.05
 await get_tree().create_timer(duration).timeout
 if is_instance_valid(fx):
  fx.queue_free()

# Animacao curta, sem flash de tela; apenas cartas publicamente reveladas.
func show_fusion_reveal(id: String,material: String,side: int) -> void:
 if not animate_motion or DisplayServer.get_name()=="headless" or not is_instance_valid(arena_layer):
  return
 var first_path: String = card_icon_path(id)
 var second_path: String = card_icon_path(material)
 var first_texture: Texture2D = load(first_path) as Texture2D if ResourceLoader.exists(first_path) else null
 var second_texture: Texture2D = load(second_path) as Texture2D if ResourceLoader.exists(second_path) else null
 var stage: Node2D = FusionFX.make_stage(id,material,first_texture,second_texture,side)
 if not stage.has_node("ResultGlyph"):
  stage.free()
  return
 stage.position = Vector2(arena_layer.size.x*0.5,clampf(arena_layer.size.y*0.5,92.0,maxf(92.0,arena_layer.size.y-74.0)))
 stage.scale = Vector2.ONE*minf(1.0,arena_layer.size.x/408.0)
 arena_layer.add_child(stage)
 var first: Node2D = stage.get_node("BaseCard")
 var second: Node2D = stage.get_node("MaterialCard")
 var glyph: Node2D = stage.get_node("ResultGlyph")
 var merge = stage.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
 merge.tween_property(first,"position:x",-17.0,0.22)
 merge.tween_property(second,"position:x",17.0,0.22)
 merge.tween_property(first,"rotation",0.12,0.22)
 merge.tween_property(second,"rotation",-0.12,0.22)
 await merge.finished
 var resolve = stage.create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
 resolve.tween_property(first,"modulate:a",0.0,0.14)
 resolve.tween_property(second,"modulate:a",0.0,0.14)
 if stage.has_node("ActivationCard"):
  resolve.tween_property(stage.get_node("ActivationCard"),"modulate:a",0.0,0.14)
 resolve.tween_property(stage.get_node("Ingredients"),"modulate:a",0.0,0.14)
 resolve.tween_property(glyph,"modulate:a",1.0,0.20)
 resolve.tween_property(glyph,"scale",Vector2.ONE,0.20)
 resolve.tween_property(stage.get_node("Result"),"modulate:a",1.0,0.20)
 resolve.tween_property(stage.get_node("Cost"),"modulate:a",1.0,0.20)
 await resolve.finished
 spawn_vfx("fusion_glow",side,false,1.0)
 await pause_visual(0.38)
 var fade = stage.create_tween()
 fade.tween_property(stage,"modulate:a",0.0,0.15)
 await fade.finished
 if is_instance_valid(stage):
  stage.queue_free()

func reveal_public_card(id: String,side: int,material: String = "",animate_fusion: bool = true) -> void:
 if not material.is_empty() and animate_fusion:
  var combined: Dictionary = Catalog.fuse_cards(id,material)
  if not combined.is_empty():
   play_sfx(DuelAudio.fusion_cue(str(combined.type)))
 if not animate_motion or DisplayServer.get_name()=="headless" or not is_instance_valid(arena_layer):
  return
 if not material.is_empty() and animate_fusion:
  await show_fusion_reveal(id,material,side)
  return
 var c: Dictionary = Catalog.DATA[id] if material.is_empty() else Catalog.fuse_cards(id,material)
 var panel = PanelContainer.new()
 panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var reveal_width: float = 236.0 if material.is_empty() else 380.0
 panel.position = Vector2(maxf(0.0,arena_layer.size.x*0.5-reveal_width*0.5),26)
 panel.custom_minimum_size = Vector2(reveal_width,100)
 panel.add_theme_stylebox_override("panel",card_style(Color("18202c"),card_type_color(c)))
 arena_layer.add_child(panel)
 var content = VBoxContainer.new()
 panel.add_child(content)
 var label_value: Label = line(content,("VOCE" if side==0 else "INIMIGO")+" | "+type_name(c),14)
 label_value.modulate = card_type_color(c)
 if material.is_empty():
  add_card_art(content,id,32)
  line(content,"%s | %d EN" % [c.name,c.cost],15)
 else:
  var pair = HBoxContainer.new()
  content.add_child(pair)
  for part in [id,material]:
   var column = VBoxContainer.new()
   column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
   pair.add_child(column)
   add_card_art(column,part,30)
   inline_line(column,str(Catalog.DATA[part].name),12,true)
  inline_line(content,"%s | %s | %d EN" % [Catalog.fusion_kind(c),c.name,c.cost],14,true).modulate = Color("f0d39b")
 await pause_visual(0.40)
 panel.queue_free()

func champion_actor(id: String) -> String:
 return str({"mage":"wizard","renegade":"demon","hunter":"hunter","samurai":"samurai","warrior":"warrior"}[id])

func tower_enemy_actor(id: String) -> String:
 if Campaign.scene(campaign_index).has("actor"):
  return str(Campaign.scene(campaign_index).actor)
 return str({"blood":"blood","demon":"demon","sentinel":"warrior","acolyte":"wizard","hunter":"hunter","eye":"eye","goblin":"goblin","mushroom":"mushroom","skeleton":"skeleton","boss":"warrior" if tower_number==1 else ("wizard" if tower_number==2 else "demon")}[id])

func show_story() -> void:
 clear()
 screen_mode = "story"
 prime_music(DuelMusic.track_for(Campaign.rank(campaign_index),-1))
 var scene: Dictionary = Campaign.scene(campaign_index)
 if scene.is_empty():
  show_campaign_end()
  return
 var title_row = HBoxContainer.new()
 root.add_child(title_row)
 var chapter_label: Label = inline_line(title_row,"CAPITULO %d | %s" % [tower_number,Campaign.CHAPTERS[tower_number-1]],24,true)
 chapter_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 inline_line(title_row,"Duelo %d/%d" % [campaign_index+1,Campaign.TOTAL],18)
 var track = HBoxContainer.new()
 root.add_child(track)
 for i in range(Campaign.CHAPTERS.size()):
  var segment = ColorRect.new()
  segment.custom_minimum_size.y = 8
  segment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  segment.color = Color("71c8ab") if i<tower_number-1 else (Color("e0b76b") if i==tower_number-1 else Color("303d51"))
  track.add_child(segment)
 var stage = Control.new()
 stage.custom_minimum_size.y = 252
 stage.clip_contents = true
 root.add_child(stage)
 add_stage_backdrop(stage,campaign_index)
 var actors: Array[AnimatedSprite2D] = []
 for side in range(2):
  var actor = Actor.new()
  stage.add_child(actor)
  actor.configure(available_actor(champion_actor(champion) if side==0 else tower_enemy_actor(tower_route[tower_floor])),side==1)
  actor.scale *= 0.65
  if side==1:
   style_enemy_actor(actor)
  add_actor_shadow(actor)
  actors.append(actor)
 stage.resized.connect(position_story_actors.bind(stage,actors))
 position_story_actors(stage,actors)
 add_boss_banner(stage,campaign_index)
 var accent: Color = Campaign.accent(campaign_index)
 line(root,Campaign.location(campaign_index),17).modulate = accent
 var encounter_row = HBoxContainer.new()
 encounter_row.add_theme_constant_override("separation",12)
 root.add_child(encounter_row)
 var body: VBoxContainer = menu_panel(encounter_row,accent)
 (body.get_parent() as Control).size_flags_stretch_ratio = 1.6
 if not story_transition.is_empty():
  line(body,"ANTERIORMENTE",15).modulate = accent
  line(body,story_transition,17).modulate = Color("b3bacb")
 line(body,str(scene.title),26).modulate = accent
 line(body,str(scene.intro),20)
 var tactics: VBoxContainer = menu_panel(encounter_row,Color("596473"))
 var enemy_data: Dictionary = Tower.story_encounter(campaign_index,tower_level)
 line(tactics,Campaign.rank(campaign_index),15).modulate = accent
 line(tactics,str(enemy_data.name),24)
 line(tactics,str(enemy_data.hint),18).modulate = Color("b3bacb")
 var encounter_preview: Dictionary = Tower.public_preview(enemy_data)
 if not encounter_preview.is_empty():
  var enemy_life: Label = line(tactics,"Vida inicial: %d HP" % int(encounter_preview.hp),18)
  enemy_life.name = "StoryEnemyHP"
  var tactical_tip: Label = line(tactics,str(encounter_preview.tip),17)
  tactical_tip.name = "StoryTacticalTip"
  tactical_tip.modulate = Color("b3bacb")
 if not enemy_data.power.is_empty():
  line(tactics,"PODER ESPECIAL",15).modulate = Color("e9c16e")
  line(tactics,Campaign.power_description(enemy_data.power),18)
 if challenge_active:
  line(tactics,"Desafio: "+str(Champions.CHALLENGE_RULES[tower_number]),18)
 elif not campaign_replay and Campaign.CHAPTER_CARD_REWARDS.has(campaign_index):
  var reward_id: String = Campaign.CHAPTER_CARD_REWARDS[campaign_index]
  line(tactics,"Primeira vitoria: "+str(Catalog.DATA[reward_id].name),17).modulate = Color("71c8ab")
 var entry: Dictionary = profile.data.slots[selected_slot]
 var points: int = Champions.available(entry)
 var preparation: VBoxContainer = menu_panel(root,Color("82b9ae"))
 preparation.name = "StoryChampionPreparation"
 var summary = HBoxContainer.new()
 preparation.add_child(summary)
 var bonuses: Dictionary = Champions.bonuses(entry.attributes)
 var readiness: Label = inline_line(summary,"%s | Nível %d | %d HP iniciais" % [Champions.CLASS_NAMES[entry["class"]],tower_level,int(Champions.BASE_HP[entry["class"]])+int(bonuses.hp)],17,true)
 readiness.name = "StoryChampionHP"
 var free_points: Label = inline_line(summary,"%d pontos livres" % points,16)
 free_points.name = "StoryAttributePoints"
 free_points.modulate = Color("a8e5ad") if points>0 else Color("aab8c9")
 var evolution: Button = action(summary,"Evoluir campeão",open_story_preparation.bind("attributes"),not profile.readable)
 evolution.name = "StoryEvolve"
 evolution.size_flags_stretch_ratio = 0.6
 evolution.add_theme_font_size_override("font_size",16)
 evolution.clip_text = true
 if points>0:
  evolution.add_theme_stylebox_override("normal",card_style(Color("31483f"),Color("82b9ae")))
 var controls = HBoxContainer.new()
 root.add_child(controls)
 action(controls,"Iniciar duelo",begin_encounter.bind(selected_slot)).custom_minimum_size.y = 56
 var edit_button: Button = action(controls,"Preparar baralho",open_story_preparation.bind("editor"),not profile.readable)
 edit_button.name = "StoryPrepareDeck"
 var shop_button: Button = action(controls,"Loja de cartas",open_story_preparation.bind("shop"),not profile.readable)
 shop_button.name = "StoryPrepareShop"
 var practice_button: Button = action(controls,"Treinar confronto",open_story_preparation.bind("training"),not profile.readable)
 practice_button.name = "StoryPractice"
 action(controls,"Voltar aos campeoes",show_selection)
 for button in controls.get_children():
  if button is Button:
   button.clip_text = true
   button.add_theme_font_size_override("font_size",16)

func position_story_actors(stage: Control,actors: Array[AnimatedSprite2D]) -> void:
 if actors.size()!=2:
  return
 actors[0].position = Vector2(stage.size.x*0.23,stage.size.y-18.0)
 actors[1].position = Vector2(stage.size.x*0.77,stage.size.y-18.0)

func show_campaign_end() -> void:
 clear()
 screen_mode = "ending"
 line(root,"A PRIMEIRA COROA | EPILOGO",36).modulate = Campaign.accent(Campaign.TOTAL-1)
 var stage = Control.new()
 stage.custom_minimum_size.y = 184
 stage.clip_contents = true
 root.add_child(stage)
 add_stage_backdrop(stage,0)
 var body: VBoxContainer = menu_panel(root,Campaign.accent(Campaign.TOTAL-1))
 line(body,str(Campaign.SCENES[-1].after),22)
 for paragraph in Campaign.EPILOGUE:
  line(body,str(paragraph),19)
 line(root,"%d confrontos | %d capitulos | Renegado desbloqueado" % [Campaign.TOTAL,Campaign.CHAPTERS.size()],20)
 var progress = ProgressBar.new()
 progress.max_value = Campaign.TOTAL
 progress.value = Campaign.TOTAL
 progress.custom_minimum_size.y = 24
 root.add_child(progress)
 line(root,"Seus campeoes, cartas, ouro e conquistas continuam disponiveis. A campanha pode ser jogada novamente.",20)
 var controls = HBoxContainer.new()
 root.add_child(controls)
 if Campaign.next_challenge(profile.data.challenges)>0:
  action(controls,"Desafios extras",start_challenge.bind(selected_slot))
 action(controls,"Voltar aos campeoes",show_selection)

func show_challenge_end() -> void:
 clear()
 line(root,"DESAFIO CONCLUIDO" if challenge_valid else "META NAO ATINGIDA",32)
 line(root,story_transition,20)
 if challenge_valid:
  line(root,"; ".join(reward_messages),20)
 else:
  line(root,"Voce ainda recebeu os premios normais dos duelos.",20)
 action(root,"Voltar aos campeoes",show_selection)

func confirm_abandon() -> void:
 if playback_busy or is_instance_valid(abandon_dialog):
  return
 var dialog = ConfirmationDialog.new()
 abandon_dialog = dialog
 dialog.title = "Sair do duelo?"
 dialog.dialog_text = "Este treino sera encerrado. Seu baralho e progresso continuam intactos." if training_active else "O duelo atual sera encerrado. Vitorias da campanha ja salvas permanecem. Desafios extras reiniciam."
 add_child(dialog)
 if training_active:
  dialog.confirmed.connect(exit_training)
 else:
  dialog.confirmed.connect(show_selection)
 dialog.confirmed.connect(close_abandon)
 dialog.canceled.connect(close_abandon)
 dialog.popup_centered(Vector2i(520,180))

# A ajuda ocupa o mesmo espaço dos controles existentes; não cria uma linha
# extra no duelo nem força uma carta ou muda a ordem do baralho.
func tutorial_auto_active() -> bool:
 return not training_active and tower_number>0 and Tutorial.auto_active(tutorial_enabled,campaign_index,challenge_active,campaign_replay,tutorial_progress)

func refresh_tutorial_hint() -> void:
 if not is_instance_valid(tutorial_button) or not is_instance_valid(hand_scroll):
  return
 tutorial_hint = Tutorial.next_hint(game,tutorial_progress)
 var automatic: bool = tutorial_auto_active()
 tutorial_button.text = "Dica: "+str(tutorial_hint.short) if automatic else "Como jogar"
 tutorial_button.tooltip_text = str(tutorial_hint.text)
 var hand: Node = hand_scroll.get_child(0)
 var recommended_index: int = int(tutorial_hint.index)
 if int(tutorial_hint.partner)>=0 and Catalog.requires_fusion_seal(str(tutorial_hint.get("id","")),str(tutorial_hint.get("material",""))):
  recommended_index = Catalog.activation_index(game.sides[0].hand,int(tutorial_hint.index),int(tutorial_hint.partner))
 for i in range(hand.get_child_count()):
  var tile: Node = hand.get_child(i)
  if not (tile is Button) or not tile.has_meta("tutorial_style"):
   continue
  var recommended: bool = automatic and i==recommended_index
  tile.set_meta("tutorial_recommended",recommended)
  var original: StyleBoxFlat = tile.get_meta("tutorial_style")
  var style: StyleBoxFlat = original
  var footer: Label = tile.get_node("CardFace/Footer")
  footer.text = str(tile.get_meta("tutorial_footer"))
  tile.tooltip_text = str(tile.get_meta("tutorial_tooltip"))
  if recommended:
   style = original.duplicate() as StyleBoxFlat
   style.border_color = Color("82d8cc")
   style.set_border_width_all(3)
   footer.text = "DICA | FUSAO" if int(tutorial_hint.partner)>=0 else "DICA | VER"
   tile.tooltip_text += "\n"+str(tutorial_hint.text)
  tile.add_theme_stylebox_override("normal",style)

func show_tutorial_help() -> void:
 if screen_mode!="combat" or playback_busy or game.sides.size()!=2 or game.winner!=-1 or is_instance_valid(abandon_dialog) or is_instance_valid(card_preview):
  return
 refresh_tutorial_hint()
 var hint: Dictionary = tutorial_hint.duplicate(true)
 lock_preview_buttons(root)
 var overlay = ColorRect.new()
 overlay.color = Color(0.035,0.045,0.07,0.94)
 overlay.mouse_filter = Control.MOUSE_FILTER_STOP
 overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card_preview = overlay
 add_child(overlay)
 var panel = PanelContainer.new()
 panel.name = "TutorialPanel"
 panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 var half_width: float = minf(470.0,maxf(120.0,size.x*0.5-20.0))
 var half_height: float = minf(310.0,maxf(100.0,size.y*0.5-16.0))
 panel.offset_left = -half_width
 panel.offset_right = half_width
 panel.offset_top = -half_height
 panel.offset_bottom = half_height
 panel.add_theme_stylebox_override("panel",card_style(Color("23353b"),Color("82d8cc")))
 overlay.add_child(panel)
 var body = VBoxContainer.new()
 body.add_theme_constant_override("separation",8)
 panel.add_child(body)
 line(body,"GUIA DO DUELO | %d/%d praticadas" % [Tutorial.completed(tutorial_progress),Tutorial.LESSONS.size()],24).modulate = Color("a7e3d3")
 var scroll = ScrollContainer.new()
 scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 body.add_child(scroll)
 var details = VBoxContainer.new()
 details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 scroll.add_child(details)
 line(details,str(hint.short),20).modulate = Color("f0d39b")
 line(details,str(hint.text),18)
 line(details,"Você pode ignorar a sugestão e escolher qualquer jogada válida.",16).modulate = Color("b9c6d0")
 for lesson in Tutorial.LESSONS:
  var done: bool = bool(tutorial_progress.get(lesson[0],false))
  line(details,("PRATICADO | " if done else "A PRATICAR | ")+str(lesson[1]),16).modulate = Color("89d4b4") if done else Color("c0c9d9")
  line(details,str(lesson[2]),16)
 var buttons = HBoxContainer.new()
 body.add_child(buttons)
 if int(hint.index)>=0:
  action(buttons,"Ver combinação" if int(hint.partner)>=0 else "Ver carta",show_tutorial_example.bind(hint))
 action(buttons,"Fechar [Esc]",close_preview).grab_focus()

func show_tutorial_example(hint: Dictionary) -> void:
 if not is_instance_valid(card_preview) or not card_preview.has_node("TutorialPanel") or playback_busy:
  return
 var index: int = int(hint.get("index",-1))
 var partner: int = int(hint.get("partner",-1))
 if not game.hand_reason(0,index).is_empty() or str(game.sides[0].hand[index])!=str(hint.get("id","")):
  close_preview()
  return
 if partner>=0 and (not game.fusion_reason(0,index,partner).is_empty() or str(game.sides[0].hand[partner])!=str(hint.get("material",""))):
  close_preview()
  return
 close_preview()
 if partner>=0 and Catalog.requires_fusion_seal(str(hint.id),str(hint.material)):
  var activation: int = Catalog.activation_index(game.sides[0].hand,index,partner)
  show_card_preview(activation,str(game.sides[0].hand[activation]))
  select_seal_recipe(index,partner)
 else:
  show_card_preview(index,str(hint.id))
  if partner>=0:
   select_fusion_material(partner)

func reset_tutorial() -> void:
 tutorial_progress.clear()
 show_new_guide()

func show_new_guide() -> void:
 clear()
 line(root,"COMO JOGAR",32)
 line(root,"Escolha um campeao e prepare 20 cartas. A historia conduz voce por %d duelos em %d capitulos, sem escolher adversarios." % [Campaign.TOTAL,Campaign.CHAPTERS.size()],22)
 line(root,"Cada vitoria salva o proximo encontro. Se perder, tente novamente ou volte para melhorar seu baralho.",20)
 line(root,"Energia: comece com 3, recupere +3 por turno, acumule ate 9 mais atributos. Cada carta tem custo.",20)
 for lesson in Tutorial.LESSONS:
  var learned: bool = bool(tutorial_progress.get(lesson[0],false))
  line(root,str(lesson[1])+(" | Praticado" if learned else ""),20).modulate = Color("a7e3d3")
  line(root,str(lesson[2]),17)
 line(root,"Efeitos como veneno causam dano nos proximos turnos. A ajuda fica disponivel durante todos os duelos.",18)
 action(root,"Reiniciar progresso das dicas",reset_tutorial)
 line(root,"Vitorias concedem XP e ouro; o nivel maximo e 25. Compre cartas e desbloqueie campeoes com ouro do jogo.",20)
 action(root,"Voltar",show_selection)

func show_new_settings() -> void:
 clear()
 line(root,"CONFIGURACOES",32)
 line(root,"Animacoes e efeitos visuais",22)
 action(root,"Ligadas" if animate_motion else "Desligadas",toggle_new_motion)
 line(root,"Dicas automaticas nos primeiros 10 duelos",20)
 action(root,"Ativadas" if tutorial_enabled else "Desativadas",toggle_tutorial)
 line(root,"Volume dos efeitos: %d%%" % sfx_volume,22)
 var buttons = HBoxContainer.new()
 root.add_child(buttons)
 action(buttons,"-10%",adjust_new_volume.bind(-10),sfx_volume<=0)
 action(buttons,"+10%",adjust_new_volume.bind(10),sfx_volume>=100)
 line(root,"Volume ambiente: %d%%" % ambience_volume,22)
 var ambient_buttons = HBoxContainer.new()
 root.add_child(ambient_buttons)
 action(ambient_buttons,"-10%",adjust_ambience_volume.bind(-10),ambience_volume<=0)
 action(ambient_buttons,"+10%",adjust_ambience_volume.bind(10),ambience_volume>=100)
 action(ambient_buttons,"Ouvir ambiente",preview_ambience,ambience_volume<=0)
 action(ambient_buttons,"Parar ambiente",stop_ambience_preview)
 line(root,"Ambiente de pedra, forja ou magia durante os duelos. Volume independente dos efeitos.",16)
 line(root,"Volume da musica: %d%%" % music_volume,22)
 var music_buttons = HBoxContainer.new()
 root.add_child(music_buttons)
 action(music_buttons,"-10%",adjust_music_volume.bind(-10),music_volume<=0)
 action(music_buttons,"+10%",adjust_music_volume.bind(10),music_volume>=100)
 action(music_buttons,"Combate",preview_music.bind("battle"),music_volume<=0)
 action(music_buttons,"Chefe",preview_music.bind("boss"),music_volume<=0)
 action(music_buttons,"Vitoria",preview_music.bind("victory"),music_volume<=0)
 action(music_buttons,"Derrota",preview_music.bind("defeat"),music_volume<=0)
 action(root,"Parar musica",stop_music_preview)
 action(root,"Voltar",show_selection)

func toggle_tutorial() -> void:
 tutorial_enabled = not tutorial_enabled
 save_new_settings()
 show_new_settings()

func toggle_new_motion() -> void:
 animate_motion = not animate_motion
 save_new_settings()
 show_new_settings()

func adjust_new_volume(delta: int) -> void:
 sfx_volume = clampi(sfx_volume+delta,0,100)
 if sfx_volume==0:
  for voice in sfx_players:
   voice.stop()
 save_new_settings()
 play_sfx("purchase")
 show_new_settings()

func adjust_ambience_volume(delta: int) -> void:
 ambience_volume = clampi(ambience_volume+delta,0,100)
 save_new_settings()
 show_new_settings()

func preview_ambience() -> void:
 sync_ambience("stone")

func stop_ambience_preview() -> void:
 sync_ambience("")

func adjust_music_volume(delta: int) -> void:
 music_volume = clampi(music_volume+delta,0,100)
 save_new_settings()
 show_new_settings()

func preview_music(id: String) -> void:
 sync_music("")
 sync_music(id)

func stop_music_preview() -> void:
 sync_music("")

func save_new_settings() -> void:
 var config = ConfigFile.new()
 config.load("user://settings.cfg")
 config.set_value("video","card_motion",animate_motion)
 config.set_value("game","tutorial",tutorial_enabled)
 config.set_value("audio","effects",sfx_volume)
 config.set_value("audio","ambience",ambience_volume)
 config.set_value("audio","music",music_volume)
 config.save("user://settings.cfg")

func scroll_hand(direction: int) -> void:
 if is_instance_valid(hand_scroll) and not playback_busy and not is_instance_valid(card_preview) and not is_instance_valid(abandon_dialog):
  hand_scroll.scroll_horizontal += direction*int(HAND_CARD_SIZE.x+HAND_CARD_GAP)

func update_health(side: int,hp: int) -> void:
 update_arena_health(side,hp)

func close_abandon() -> void:
 if is_instance_valid(abandon_dialog):
  abandon_dialog.queue_free()
 abandon_dialog = null

func _notification(what: int) -> void:
 if what==NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
  if is_instance_valid(abandon_dialog):
   close_abandon()
  else:
   leave()

func cached_vfx(id: String) -> SpriteFrames:
 if vfx_cache.has(id):
  return vfx_cache[id]
 var path: String = "res://assets/duel/vfx/"+id+".png"
 if not ResourceLoader.exists(path):
  vfx_cache[id] = null
  return null
 var texture = load(path) as Texture2D
 if texture==null or texture.get_height()<=0 or texture.get_width()<texture.get_height() or texture.get_width()%texture.get_height()!=0:
  vfx_cache[id] = null
  return null
 var cell: int = texture.get_height()
 var count: int = floori(float(texture.get_width())/float(cell))
 if count<=0:
  return null
 var frames = SpriteFrames.new()
 frames.add_animation("effect")
 frames.set_animation_loop("effect",id.begins_with("flight_"))
 frames.set_animation_speed("effect",24.0)
 for i in range(count):
  var frame_texture = AtlasTexture.new()
  frame_texture.atlas = texture
  frame_texture.region = Rect2(i*cell,0,cell,cell)
  frames.add_frame("effect",frame_texture)
 vfx_cache[id] = frames
 return frames

# Mantem a proporcao do cenario e o piso junto aos pes dos personagens.
func add_stage_backdrop(stage: Control,step: int) -> void:
 var backdrop = TextureRect.new()
 backdrop.texture = ARENAS[Campaign.arena(step)]
 backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 backdrop.stretch_mode = TextureRect.STRETCH_SCALE
 backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
 stage.add_child(backdrop)
 stage.resized.connect(fit_stage_backdrop.bind(stage,backdrop))
 fit_stage_backdrop(stage,backdrop)

func fit_stage_backdrop(stage: Control,backdrop: TextureRect) -> void:
 if backdrop.texture==null:
  return
 var source: Vector2 = backdrop.texture.get_size()
 if source.x<=0.0 or source.y<=0.0:
  return
 var fit: float = maxf(stage.size.x/source.x,stage.size.y/source.y)
 backdrop.size = source*fit
 backdrop.position = Vector2((stage.size.x-backdrop.size.x)*0.5,stage.size.y-backdrop.size.y)

func style_enemy_actor(actor: AnimatedSprite2D) -> void:
 if tower_number<=0:
  return
 if campaign_index>=Campaign.PROLOGUE_TOTAL:
  actor.modulate = Color.WHITE.lerp(Campaign.accent(campaign_index),0.24)
 var visual: Dictionary = BossVisual.profile(campaign_index)
 if visual.is_empty():
  return
 actor.scale *= 1.13 if visual.rank=="CHEFE" else 1.06
 actor.modulate = actor.modulate.lerp(visual.accent,0.16)
 BossVisual.decorate(actor,campaign_index)

func add_chapter_crest(parent: Node,visual: Dictionary,side: int) -> TextureRect:
 var icon = TextureRect.new()
 icon.name = "ChapterCrest"
 icon.custom_minimum_size = Vector2(side,side)
 icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var path: String = str(visual.crest)
 if ResourceLoader.exists(path):
  icon.texture = load(path) as Texture2D
 parent.add_child(icon)
 return icon

func add_boss_banner(stage: Control,step: int) -> void:
 var visual: Dictionary = BossVisual.profile(step)
 if visual.is_empty():
  return
 var panel = PanelContainer.new()
 panel.name = "BossIntroduction"
 panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 panel.z_index = 3
 panel.add_theme_stylebox_override("panel",card_style(Color(0.09,0.12,0.17,0.93),visual.accent))
 stage.add_child(panel)
 panel.set_anchor_and_offset(SIDE_LEFT,0.18,0.0)
 panel.set_anchor_and_offset(SIDE_RIGHT,0.82,0.0)
 panel.offset_top = 6
 var row = HBoxContainer.new()
 row.mouse_filter = Control.MOUSE_FILTER_IGNORE
 panel.add_child(row)
 add_chapter_crest(row,visual,42)
 var words = VBoxContainer.new()
 words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 words.add_theme_constant_override("separation",0)
 words.mouse_filter = Control.MOUSE_FILTER_IGNORE
 row.add_child(words)
 var title: Label = inline_line(words,str(visual.rank)+" | "+Campaign.CHAPTERS[int(visual.chapter)-1],17,true)
 title.modulate = visual.accent
 title.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var power: Dictionary = visual.power
 if not power.is_empty():
  var subtitle: Label = inline_line(words,str(power.name)+" | "+str(visual.effect_label)+" | HP <= 50%",13,true)
  subtitle.modulate = visual.power_color
  subtitle.tooltip_text = Campaign.power_description(power)
  subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE

func add_actor_shadow(actor: AnimatedSprite2D) -> void:
 var shadow = Polygon2D.new()
 var points = PackedVector2Array()
 var horizontal: float = 29.0/maxf(absf(actor.scale.x),0.01)
 var vertical: float = 5.0/maxf(absf(actor.scale.y),0.01)
 for i in range(16):
  var angle: float = TAU*float(i)/16.0
  points.append(Vector2(cos(angle)*horizontal,sin(angle)*vertical))
 shadow.polygon = points
 shadow.color = Color(0.02,0.025,0.04,0.45)
 shadow.show_behind_parent = true
 actor.add_child(shadow)
