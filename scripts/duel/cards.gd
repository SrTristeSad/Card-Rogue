extends RefCounted
# Catalogo experimental independente do combate legado.
# Valores sao provisórios ate testes de partidas.
const FUSION_SEAL = "fusion_seal" # ID legado: agora somente Investida cortante.
const FUSION_ACTIVATORS = {"strike+heavy":"fusion_seal","action_focus+heavy":"fusion_focused_charge","action_focus+fire":"fusion_concentrated_flame","flame_enchantment+heavy":"fusion_flaming_sword","guard+riposte":"fusion_vengeful_defense","guard+renewal":"fusion_restoring_guard","ward+mana_echo":"fusion_absorbing_barrier","action_heal+guard":"fusion_medicinal_guard","action_mana+ward":"fusion_reserve_barrier","action_heal+action_mana":"fusion_reinvigoration","action_heal+action_mend":"fusion_intensive_treatment","action_draw+action_focus":"fusion_focused_preparation"}
const STARTER_ACTIVATORS = ["fusion_seal","fusion_concentrated_flame"]
const DATA = {
 "fusion_seal":{"name":"Investida cortante","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["strike","heavy"]},
 "fusion_focused_charge":{"name":"Investida concentrada","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["action_focus","heavy"]},
 "fusion_concentrated_flame":{"name":"Chama concentrada","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["action_focus","fire"]},
 "fusion_flaming_sword":{"name":"Espada flamejante","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["flame_enchantment","heavy"]},
 "fusion_vengeful_defense":{"name":"Defesa vingativa","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["guard","riposte"]},
 "fusion_restoring_guard":{"name":"Guarda restauradora","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["guard","renewal"]},
 "fusion_absorbing_barrier":{"name":"Barreira absorvente","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["ward","mana_echo"]},
 "fusion_medicinal_guard":{"name":"Guarda medicinal","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["action_heal","guard"]},
 "fusion_reserve_barrier":{"name":"Barreira de reserva","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["action_mana","ward"]},
 "fusion_reinvigoration":{"name":"Revigoramento","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["action_heal","action_mana"]},
 "fusion_intensive_treatment":{"name":"Tratamento intensivo","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["action_heal","action_mend"]},
 "fusion_focused_preparation":{"name":"Preparacao concentrada","type":"action","level":1,"cost":0,"effect":"fusion","value":0,"fusion_activator":true,"fusion_materials":["action_draw","action_focus"]},
 "strike":{"name":"Golpe","type":"attack","level":1,"cost":1,"hits":[7],"school":"physical","combo_part_of":["double_cut","samurai_flurry","renegade_hunger","samurai_edge","toxic_combo","samurai_tri_cut","samurai_crosscut","samurai_last_edge","hunter_venom_ambush","samurai_echo_blade"]},
 "heavy":{"name":"Investida","type":"attack","level":2,"cost":2,"hits":[13],"school":"physical","combo_part_of":["double_cut","samurai_flurry","renegade_hunger","samurai_edge","samurai_tri_cut","samurai_crosscut","samurai_last_edge","samurai_echo_blade"]},
 "double_cut":{"name":"Corte combinado","type":"combo","level":3,"cost":2,"hits":[10],"school":"physical","combo_parts":["strike","heavy","precision_cut","bleeding_cut"]},
 "arcane":{"name":"Raio arcano","type":"attack","level":1,"cost":1,"hits":[7],"school":"magic","combo_part_of":["arcane_combo","arcane_barrage","mage_emberstorm","mage_arcane_harvest","mage_shattered_prism","renegade_void_reap"]},
 "fire":{"name":"Chama intensa","type":"attack","level":2,"cost":3,"hits":[18],"school":"magic","combo_part_of":["arcane_combo","arcane_barrage","mage_emberstorm","mage_arcane_harvest","mage_shattered_prism","renegade_void_reap"]},
 "arcane_combo":{"name":"Explosao arcana","type":"combo","level":3,"cost":2,"hits":[9],"school":"magic","combo_parts":["arcane","fire","burning_bolt"]},
 "guard":{"name":"Guarda rapida","type":"reaction","level":1,"cost":1,"duration":1,"trigger":"attack","effect":"shield","value":8},
 "riposte":{"name":"Contra-ataque","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"attack","effect":"counter","value":9},
 "dodge":{"name":"Esquiva","type":"reaction","level":2,"cost":2,"duration":1,"trigger":"heavy","effect":"cancel","value":0},
 "ward":{"name":"Barreira magica","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"magic","effect":"shield","value":16},
 "ambush":{"name":"Emboscada","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"combo","effect":"counter","value":17},
 "renewal":{"name":"Folego de emergencia","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"attack","effect":"heal","value":8},
 "vengeance":{"name":"Vinganca","type":"reaction","level":3,"cost":4,"duration":0,"trigger":"low_hp","effect":"counter","value":22},
 "precision_cut":{"name":"Corte preciso","type":"attack","level":2,"cost":2,"hits":[14],"school":"physical","combo_part_of":["double_cut","samurai_flurry","samurai_edge","toxic_combo","samurai_tri_cut","samurai_crosscut","samurai_last_edge","hunter_venom_ambush","samurai_echo_blade"]},
 "arcane_barrage":{"name":"Rajada arcana","type":"combo","level":3,"cost":3,"hits":[13],"school":"magic","combo_parts":["arcane","fire","burning_bolt","mage_channel","mage_affliction"]},
 "iron_guard":{"name":"Guarda de ferro","type":"reaction","level":2,"cost":3,"duration":2,"trigger":"attack","effect":"shield","value":18},
 "hunter_snare":{"name":"Laco da cacadora","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"heavy","effect":"counter","value":18},
 "blood_oath":{"name":"Pacto de sangue","type":"reaction","level":3,"cost":4,"duration":0,"trigger":"low_hp","effect":"heal","value":20},
 "samurai_flurry":{"name":"Duas laminas","type":"combo","level":3,"cost":2,"hits":[12],"school":"physical","combo_parts":["strike","precision_cut","heavy","samurai_breath"]},
 "warrior_bastion":{"name":"Bastiao","type":"reaction","level":3,"cost":4,"duration":2,"trigger":"attack","effect":"shield","value":24},
 "last_stand":{"name":"Ultima resistencia","type":"reaction","level":3,"cost":5,"duration":0,"trigger":"low_hp","effect":"shield","value":30},
 "shield_break":{"name":"Quebra-guarda","type":"attack","level":2,"cost":3,"hits":[12],"school":"physical","pierce":8},
 "mana_echo":{"name":"Eco de mana","type":"reaction","level":1,"cost":1,"duration":2,"trigger":"magic","effect":"energy","value":3},
 "light_trap":{"name":"Armadilha de abertura","type":"reaction","level":1,"cost":1,"duration":2,"trigger":"light","effect":"counter","value":8},
 "physical_ward":{"name":"Escudo fisico","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"physical","effect":"shield","value":14},
 "siphon":{"name":"Toque vampirico","type":"attack","level":2,"cost":3,"hits":[10],"school":"magic","lifesteal":50,"combo_part_of":["renegade_hunger","renegade_void_reap"]},
 "warrior_crush":{"name":"Martelo de guerra","type":"attack","level":2,"cost":3,"hits":[15],"school":"physical","pierce":10},
 "warrior_parry":{"name":"Aparar e preparar","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"physical","effect":"energy","value":4},
 "mage_surge":{"name":"Recarga arcana","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"magic","effect":"energy","value":5},
 "mage_seal":{"name":"Selo de silencio","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"magic","effect":"drain_energy","value":3},
 "renegade_fangs":{"name":"Presas da noite","type":"attack","level":2,"cost":3,"hits":[12],"school":"physical","lifesteal":50,"combo_part_of":["renegade_hunger","renegade_void_reap"]},
 "renegade_hunger":{"name":"Fome insaciavel","type":"combo","level":3,"cost":3,"hits":[10],"school":"physical","lifesteal":50,"combo_parts":["siphon","renegade_fangs","strike","heavy","bleeding_cut"]},
 "hunter_arrow":{"name":"Flecha perfurante","type":"attack","level":1,"cost":2,"hits":[8],"school":"physical","pierce":9,"combo_part_of":["hunter_venom_ambush"]},
 "hunter_disarm":{"name":"Armadilha de exaustao","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"heavy","effect":"drain_energy","value":4},
 "samurai_edge":{"name":"Corte de abertura","type":"combo","level":2,"cost":2,"hits":[8],"school":"physical","pierce":5,"combo_parts":["strike","precision_cut","heavy","samurai_breath"]},
 "samurai_patience":{"name":"Postura de espera","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"light","effect":"counter","value":15},
 "action_heal":{"name":"Curativo","type":"action","level":1,"cost":1,"effect":"heal","value":5},
 "action_draw":{"name":"Preparacao","type":"action","level":1,"cost":1,"effect":"draw","value":2},
 "action_focus":{"name":"Concentracao","type":"action","level":1,"cost":1,"effect":"focus","value":4},
 "burning_bolt":{"name":"Chama persistente","type":"attack","level":2,"cost":3,"hits":[12],"school":"magic","status":"burn","tick_damage":3,"ticks":2,"combo_part_of":["arcane_combo","arcane_barrage","mage_emberstorm","mage_arcane_harvest"]},
 "venom_dart":{"name":"Dardo venenoso","type":"attack","level":2,"cost":3,"hits":[9],"school":"physical","status":"poison","tick_damage":4,"ticks":2,"combo_part_of":["toxic_combo","hunter_venom_ambush"]},
 "bleeding_cut":{"name":"Corte sangrento","type":"attack","level":2,"cost":3,"hits":[11],"school":"physical","status":"bleed","tick_damage":3,"ticks":2,"combo_part_of":["double_cut","renegade_hunger","toxic_combo"]},
 "action_cleanse":{"name":"Purificacao","type":"action","level":1,"cost":1,"effect":"cleanse","value":1},
 "action_mana":{"name":"Reserva de mana","type":"action","level":1,"cost":1,"effect":"energy","value":2},
 "action_mend":{"name":"Tratamento","type":"action","level":2,"cost":2,"effect":"heal","value":11},
 "ember_cut":{"name":"Lamina em brasa","type":"attack","level":2,"cost":3,"hits":[10],"school":"physical","status":"burn","tick_damage":4,"ticks":2},
 "toxic_combo":{"name":"Duplo ferrao","type":"combo","level":2,"cost":2,"hits":[7],"school":"physical","status":"poison","tick_damage":3,"ticks":2,"combo_parts":["venom_dart","strike","precision_cut","bleeding_cut"]},
 "warrior_rally":{"name":"Grito de batalha","type":"action","level":2,"cost":2,"effect":"focus","value":9},
 "warrior_breaker":{"name":"Ruptura de armadura","type":"attack","level":3,"cost":4,"hits":[18],"school":"physical","pierce":14},
 "mage_purify":{"name":"Circulo purificador","type":"action","level":2,"cost":2,"effect":"cleanse","value":3},
 "mage_emberstorm":{"name":"Tempestade de brasas","type":"combo","level":3,"cost":3,"hits":[10],"school":"magic","status":"burn","tick_damage":5,"ticks":2,"combo_parts":["fire","burning_bolt","arcane","mage_channel"]},
 "renegade_ritual":{"name":"Rito de recuperacao","type":"action","level":2,"cost":2,"effect":"heal","value":14},
 "renegade_reap":{"name":"Ceifa rubra","type":"attack","level":3,"cost":4,"hits":[16],"school":"physical","lifesteal":50,"status":"bleed","tick_damage":3,"ticks":2,"combo_part_of":["renegade_void_reap"]},
 "hunter_antidote":{"name":"Antidoto de campo","type":"action","level":1,"cost":1,"effect":"cleanse","value":2},
 "hunter_venom":{"name":"Flecha de peconha","type":"attack","level":2,"cost":3,"hits":[8],"school":"physical","pierce":5,"status":"poison","tick_damage":5,"ticks":2},
 "samurai_meditation":{"name":"Meditacao da lamina","type":"action","level":2,"cost":2,"effect":"focus","value":8},
 "samurai_tri_cut":{"name":"Tres cortes","type":"combo","level":3,"cost":2,"hits":[8],"school":"physical","pierce":6,"combo_parts":["strike","precision_cut","samurai_breath","heavy","samurai_sever"]},
 "action_disarm":{"name":"Desarmar armadilha","type":"action","level":2,"cost":2,"effect":"dispel","value":1},
 "soften_blow":{"name":"Amortecer golpe","type":"reaction","level":1,"cost":1,"duration":1,"trigger":"attack","effect":"weaken","value":5},
 "combo_breaker":{"name":"Quebrar ritmo","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"combo","effect":"weaken","value":12},
 "magic_rebound":{"name":"Rebote arcano","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"magic","effect":"counter","value":13},
 "emergency_guard":{"name":"Defesa de emergencia","type":"reaction","level":2,"cost":2,"duration":0,"trigger":"low_hp","effect":"shield","value":16},
 "warrior_wall":{"name":"Muralha de escudos","type":"reaction","level":3,"cost":4,"duration":3,"trigger":"physical","effect":"shield","value":28},
 "warrior_deflect":{"name":"Desviar impacto","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"heavy","effect":"weaken","value":11},
 "mage_nullify":{"name":"Anular encantamento","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"magic","effect":"weaken","value":12},
 "mage_unbind":{"name":"Dissolver runas","type":"action","level":3,"cost":3,"effect":"dispel","value":2},
 "renegade_reflex":{"name":"Reflexo sombrio","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"physical","effect":"counter","value":15},
 "renegade_resolve":{"name":"Vontade inabalavel","type":"reaction","level":3,"cost":3,"duration":0,"trigger":"low_hp","effect":"heal","value":16},
 "hunter_tripwire":{"name":"Fio de tropeço","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"combo","effect":"weaken","value":14},
 "hunter_discover":{"name":"Rastrear armadilha","type":"action","level":1,"cost":1,"effect":"dispel","value":1},
 "samurai_flow":{"name":"Fluxo defensivo","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"physical","effect":"weaken","value":10},
 "samurai_return":{"name":"Retorno da lamina","type":"reaction","level":3,"cost":4,"duration":3,"trigger":"combo","effect":"counter","value":23},
 "warrior_hammerfall":{"name":"Impacto sísmico","type":"attack","level":2,"cost":3,"hits":[13],"school":"physical","pierce":12},
 "warrior_second_wind":{"name":"Segundo fôlego","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"heavy","effect":"heal","value":12},
 "mage_frost_seal":{"name":"Selo de gelo","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"combo","effect":"cancel","value":0},
 "mage_astral_reading":{"name":"Leitura astral","type":"action","level":2,"cost":2,"effect":"draw","value":3},
 "hunter_crippling_shot":{"name":"Flecha serrilhada","type":"attack","level":2,"cost":3,"hits":[10],"school":"physical","status":"bleed","tick_damage":4,"ticks":3},
 "hunter_reserve":{"name":"Reserva de caça","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"combo","effect":"energy","value":4},
 "samurai_crosscut":{"name":"Corte cruzado","type":"combo","level":3,"cost":2,"hits":[8],"school":"physical","pierce":9,"combo_parts":["heavy","strike","precision_cut","samurai_sever"]},
 "samurai_stillness":{"name":"Imobilidade","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"light","effect":"shield","value":17},
 "renegade_bloodbrand":{"name":"Marca rubra","type":"attack","level":3,"cost":5,"hits":[14],"school":"magic","lifesteal":75,"status":"bleed","tick_damage":4,"ticks":3},
 "renegade_dark_bargain":{"name":"Barganha sombria","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"magic","effect":"heal","value":13},
 "quick_study":{"name":"Estudo rápido","type":"action","level":1,"cost":0,"effect":"draw","value":1},
 "silent_guard":{"name":"Guarda silenciosa","type":"reaction","level":2,"cost":2,"duration":3,"trigger":"light","effect":"drain_energy","value":3},
 "warrior_execution":{"name":"Golpe decisivo","type":"attack","level":2,"cost":3,"hits":[12],"school":"physical","execute_bonus":9},
 "warrior_rend_guard":{"name":"Ruptura de formação","type":"attack","level":2,"cost":4,"hits":[15],"school":"physical","rupture":1},
 "mage_channel":{"name":"Canalização arcana","type":"attack","level":2,"cost":3,"hits":[10],"school":"magic","energy_on_hit":2,"combo_part_of":["arcane_barrage","mage_emberstorm","mage_arcane_harvest","mage_shattered_prism"]},
 "mage_affliction":{"name":"Ressonância maligna","type":"attack","level":2,"cost":3,"hits":[12],"school":"magic","status_bonus":8,"combo_part_of":["arcane_barrage","mage_shattered_prism"]},
 "hunter_finish":{"name":"Última flecha","type":"attack","level":2,"cost":3,"hits":[11],"school":"physical","execute_bonus":10},
 "hunter_opportunist":{"name":"Caçada oportunista","type":"attack","level":2,"cost":3,"hits":[11],"school":"physical","status_bonus":9,"combo_part_of":["hunter_venom_ambush"]},
 "samurai_breath":{"name":"Lâmina do fôlego","type":"attack","level":2,"cost":3,"hits":[11],"school":"physical","energy_on_hit":2,"combo_part_of":["samurai_flurry","samurai_edge","samurai_tri_cut","samurai_echo_blade"]},
 "samurai_sever":{"name":"Corte do selo","type":"attack","level":2,"cost":4,"hits":[16],"school":"physical","rupture":1,"combo_part_of":["samurai_tri_cut","samurai_crosscut","samurai_last_edge","samurai_echo_blade"]},
 "renegade_sacrifice":{"name":"Oferta rubra","type":"action","level":2,"cost":1,"effect":"sacrifice","value":3,"hp_cost":8},
 "renegade_regeneration":{"name":"Sangue renovado","type":"action","level":2,"cost":3,"effect":"regen","value":5,"ticks":3},
 "field_regeneration":{"name":"Ervas restauradoras","type":"action","level":2,"cost":2,"effect":"regen","value":3,"ticks":3},
 "desperate_reserve":{"name":"Reserva desesperada","type":"action","level":2,"cost":1,"effect":"sacrifice","value":2,"hp_cost":5},
 "warrior_iron_finish":{"name":"Sentença de ferro","type":"attack","level":2,"cost":4,"hits":[17],"school":"physical","execute_bonus":8,"pierce":6},
 "warrior_hold_line":{"name":"Sustentar a linha","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"combo","effect":"weaken","value":19},
 "mage_arcane_harvest":{"name":"Colheita arcana","type":"combo","level":3,"cost":2,"hits":[12],"school":"magic","energy_on_hit":2,"combo_parts":["arcane","fire","mage_channel","burning_bolt"]},
 "mage_ward_cleanse":{"name":"Dissipar maldição","type":"action","level":2,"cost":1,"effect":"cleanse","value":2},
 "hunter_stalking_arrow":{"name":"Flecha de perseguição","type":"attack","level":2,"cost":2,"hits":[7],"school":"physical","status_bonus":7},
 "hunter_bitter_trap":{"name":"Armadilha de desgaste","type":"reaction","level":2,"cost":2,"duration":2,"trigger":"physical","effect":"drain_energy","value":3},
 "samurai_last_edge":{"name":"Último corte","type":"combo","level":3,"cost":2,"hits":[10],"school":"physical","execute_bonus":8,"combo_parts":["strike","heavy","precision_cut","samurai_sever"]},
 "samurai_quiet_step":{"name":"Passo silencioso","type":"reaction","level":2,"cost":1,"duration":1,"trigger":"combo","effect":"weaken","value":9},
 "renegade_blood_return":{"name":"Retorno do sangue","type":"attack","level":2,"cost":4,"hits":[14],"school":"physical","lifesteal":50,"energy_on_hit":1},
 "renegade_flesh_bargain":{"name":"Pacto da carne","type":"action","level":2,"cost":0,"effect":"sacrifice","value":3,"hp_cost":11},
 "field_salve":{"name":"Pomada medicinal","type":"action","level":2,"cost":1,"effect":"regen","value":2,"ticks":3},
 "open_path":{"name":"Abrir caminho","type":"attack","level":2,"cost":3,"hits":[9],"school":"physical","rupture":1},
 "warrior_crown_bastion":{"name":"Bastião da coroa","type":"reaction","level":3,"cost":4,"duration":2,"trigger":"attack","effect":"weaken","value":22},
 "warrior_iron_march":{"name":"Marcha de ferro","type":"attack","level":2,"cost":3,"hits":[12],"school":"physical","pierce":7,"energy_on_hit":1},
 "mage_shattered_prism":{"name":"Prisma estilhaçado","type":"combo","level":3,"cost":3,"hits":[10],"school":"magic","rupture":2,"combo_parts":["arcane","fire","mage_affliction","mage_channel"]},
 "mage_restoring_seal":{"name":"Selo restaurador","type":"reaction","level":2,"cost":3,"duration":3,"trigger":"magic","effect":"heal","value":15},
 "hunter_dawn_arrow":{"name":"Flecha da alvorada","type":"attack","level":2,"cost":2,"hits":[8],"school":"physical","pierce":4,"execute_bonus":5},
 "hunter_venom_ambush":{"name":"Emboscada venenosa","type":"combo","level":3,"cost":2,"hits":[7],"school":"physical","status":"poison","tick_damage":4,"ticks":3,"combo_parts":["hunter_arrow","venom_dart","precision_cut","strike","hunter_opportunist"]},
 "samurai_steel_discipline":{"name":"Disciplina do aço","type":"action","level":2,"cost":1,"effect":"focus","value":6},
 "samurai_echo_blade":{"name":"Lâmina dos ecos","type":"combo","level":3,"cost":2,"hits":[8],"school":"physical","status_bonus":6,"combo_parts":["strike","precision_cut","samurai_breath","heavy","samurai_sever"]},
 "renegade_last_blood":{"name":"Sangue da última hora","type":"reaction","level":2,"cost":2,"duration":0,"trigger":"low_hp","effect":"energy","value":5},
 "renegade_void_reap":{"name":"Ceifa do vazio","type":"combo","level":3,"cost":3,"hits":[9],"school":"magic","lifesteal":50,"status_bonus":5,"combo_parts":["arcane","siphon","fire","renegade_reap","renegade_fangs"]},
 "watchful_guard":{"name":"Vigília","type":"reaction","level":2,"cost":1,"duration":1,"trigger":"heavy","effect":"weaken","value":8},
 "restoring_ritual":{"name":"Ritual de cura","type":"action","level":2,"cost":3,"effect":"heal","value":17},
 "flame_enchantment":{"name":"Encantamento flamejante","type":"action","level":2,"cost":1,"effect":"focus","value":3}
}


const STATUS_NAMES = {"burn":"Queimadura","poison":"Veneno","bleed":"Sangramento"}
const DECK_SIZE = 20
const RARITY = {"fusion_seal":"common","fusion_focused_charge":"common","fusion_concentrated_flame":"common","fusion_flaming_sword":"common","fusion_vengeful_defense":"common","fusion_restoring_guard":"common","fusion_absorbing_barrier":"common","fusion_medicinal_guard":"common","fusion_reserve_barrier":"common","fusion_reinvigoration":"common","fusion_intensive_treatment":"common","fusion_focused_preparation":"common","strike":"common","heavy":"common","arcane":"common","fire":"common","guard":"common","double_cut":"rare","arcane_combo":"rare","riposte":"uncommon","dodge":"uncommon","ward":"uncommon","ambush":"rare","renewal":"uncommon","vengeance":"legendary","precision_cut":"uncommon","arcane_barrage":"epic","iron_guard":"rare","hunter_snare":"rare","blood_oath":"epic","samurai_flurry":"epic","warrior_bastion":"epic","last_stand":"legendary","shield_break":"rare","mana_echo":"uncommon","light_trap":"uncommon","physical_ward":"uncommon","siphon":"rare","warrior_crush":"rare","warrior_parry":"rare","mage_surge":"rare","mage_seal":"rare","renegade_fangs":"rare","renegade_hunger":"epic","hunter_arrow":"uncommon","hunter_disarm":"rare","samurai_edge":"rare","samurai_patience":"rare","action_heal":"common","action_draw":"common","action_focus":"common","burning_bolt":"uncommon","venom_dart":"uncommon","bleeding_cut":"uncommon","action_cleanse":"uncommon","action_mana":"uncommon","action_mend":"uncommon","ember_cut":"rare","toxic_combo":"rare","warrior_rally":"rare","warrior_breaker":"epic","mage_purify":"rare","mage_emberstorm":"epic","renegade_ritual":"rare","renegade_reap":"epic","hunter_antidote":"rare","hunter_venom":"rare","samurai_meditation":"rare","samurai_tri_cut":"epic","action_disarm":"rare","soften_blow":"uncommon","combo_breaker":"rare","magic_rebound":"rare","emergency_guard":"rare","warrior_wall":"epic","warrior_deflect":"rare","mage_nullify":"rare","mage_unbind":"epic","renegade_reflex":"rare","renegade_resolve":"epic","hunter_tripwire":"rare","hunter_discover":"rare","samurai_flow":"rare","samurai_return":"epic","warrior_hammerfall":"rare","warrior_second_wind":"rare","mage_frost_seal":"rare","mage_astral_reading":"rare","hunter_crippling_shot":"rare","hunter_reserve":"rare","samurai_crosscut":"epic","samurai_stillness":"rare","renegade_bloodbrand":"epic","renegade_dark_bargain":"rare","quick_study":"uncommon","silent_guard":"rare","warrior_execution":"rare","warrior_rend_guard":"rare","mage_channel":"rare","mage_affliction":"rare","hunter_finish":"rare","hunter_opportunist":"rare","samurai_breath":"rare","samurai_sever":"rare","renegade_sacrifice":"rare","renegade_regeneration":"rare","field_regeneration":"uncommon","desperate_reserve":"uncommon","warrior_iron_finish":"rare","warrior_hold_line":"rare","mage_arcane_harvest":"rare","mage_ward_cleanse":"rare","hunter_stalking_arrow":"rare","hunter_bitter_trap":"rare","samurai_last_edge":"rare","samurai_quiet_step":"rare","renegade_blood_return":"rare","renegade_flesh_bargain":"rare","field_salve":"uncommon","open_path":"uncommon","warrior_crown_bastion":"epic","warrior_iron_march":"rare","mage_shattered_prism":"epic","mage_restoring_seal":"rare","hunter_dawn_arrow":"rare","hunter_venom_ambush":"epic","samurai_steel_discipline":"rare","samurai_echo_blade":"epic","renegade_last_blood":"rare","renegade_void_reap":"epic","watchful_guard":"uncommon","restoring_ritual":"rare","flame_enchantment":"uncommon"}
const EXCLUSIVE = {"arcane_barrage":"mage","hunter_snare":"hunter","blood_oath":"renegade","samurai_flurry":"samurai","warrior_bastion":"warrior","warrior_crush":"warrior","warrior_parry":"warrior","mage_surge":"mage","mage_seal":"mage","renegade_fangs":"renegade","renegade_hunger":"renegade","hunter_arrow":"hunter","hunter_disarm":"hunter","samurai_edge":"samurai","samurai_patience":"samurai","warrior_rally":"warrior","warrior_breaker":"warrior","mage_purify":"mage","mage_emberstorm":"mage","renegade_ritual":"renegade","renegade_reap":"renegade","hunter_antidote":"hunter","hunter_venom":"hunter","samurai_meditation":"samurai","samurai_tri_cut":"samurai","warrior_wall":"warrior","warrior_deflect":"warrior","mage_nullify":"mage","mage_unbind":"mage","renegade_reflex":"renegade","renegade_resolve":"renegade","hunter_tripwire":"hunter","hunter_discover":"hunter","samurai_flow":"samurai","samurai_return":"samurai","warrior_hammerfall":"warrior","warrior_second_wind":"warrior","mage_frost_seal":"mage","mage_astral_reading":"mage","hunter_crippling_shot":"hunter","hunter_reserve":"hunter","samurai_crosscut":"samurai","samurai_stillness":"samurai","renegade_bloodbrand":"renegade","renegade_dark_bargain":"renegade","warrior_execution":"warrior","warrior_rend_guard":"warrior","mage_channel":"mage","mage_affliction":"mage","hunter_finish":"hunter","hunter_opportunist":"hunter","samurai_breath":"samurai","samurai_sever":"samurai","renegade_sacrifice":"renegade","renegade_regeneration":"renegade","warrior_iron_finish":"warrior","warrior_hold_line":"warrior","mage_arcane_harvest":"mage","mage_ward_cleanse":"mage","hunter_stalking_arrow":"hunter","hunter_bitter_trap":"hunter","samurai_last_edge":"samurai","samurai_quiet_step":"samurai","renegade_blood_return":"renegade","renegade_flesh_bargain":"renegade","warrior_crown_bastion":"warrior","warrior_iron_march":"warrior","mage_shattered_prism":"mage","mage_restoring_seal":"mage","hunter_dawn_arrow":"hunter","hunter_venom_ambush":"hunter","samurai_steel_discipline":"samurai","samurai_echo_blade":"samurai","renegade_last_blood":"renegade","renegade_void_reap":"renegade"}
const PRICES = {"common":100,"uncommon":250,"rare":500,"epic":1000,"legendary":2500}
const COPY_LIMITS = {"common":3,"uncommon":3,"rare":2,"epic":2,"legendary":1}
const RARITY_NAMES = {"common":"Comum","uncommon":"Incomum","rare":"Rara","epic":"Epica","legendary":"Lendaria"}
const DECKS = {"warrior":["strike","strike","strike","bleeding_cut","heavy","heavy","double_cut","double_cut","action_focus","guard","guard","action_heal","renewal","action_draw","riposte","dodge","dodge","vengeance","ambush","ward"],"mage":["arcane","arcane","arcane","burning_bolt","fire","fire","arcane_combo","arcane_combo","action_focus","guard","action_heal","renewal","ward","ward","action_draw","riposte","ambush","ambush","dodge","dodge"],"renegade":["strike","strike","bleeding_cut","heavy","arcane","arcane","fire","fire","double_cut","double_cut","action_focus","guard","action_heal","renewal","action_draw","riposte","ambush","ambush","vengeance","dodge"],"hunter":["strike","strike","strike","venom_dart","heavy","double_cut","double_cut","arcane","arcane","action_focus","guard","action_heal","renewal","ambush","ambush","action_draw","riposte","dodge","dodge","vengeance"],"samurai":["strike","strike","strike","bleeding_cut","heavy","heavy","double_cut","double_cut","action_focus","guard","action_heal","renewal","action_draw","riposte","dodge","dodge","ambush","ambush","vengeance","ward"]}

static func copy_limit(id: String) -> int:
 return int(COPY_LIMITS[RARITY[id]])

static func price(id: String) -> int:
 return int(PRICES[RARITY[id]])

static func allowed(id: String, hero: String) -> bool:
 return DATA.has(id) and (not EXCLUSIVE.has(id) or EXCLUSIVE[id]==hero)

# Colecao inicial compartilhada: o maior numero de copias necessario
# em qualquer baralho inicial, nunca a soma de todos os baralhos.
static func starter_collection() -> Dictionary:
 # Piso historico para validar perfis anteriores, sem exigir novas copias.
 var result: Dictionary = {}
 for deck in DECKS.values():
  for id in deck:
   result[id] = maxi(int(result.get(id,0)),deck.count(id))
 return result

# A troca foi testada em 128 partidas pareadas. Mantemos DECKS como
# referencia historica da auditoria e fallback para colecoes antigas.
static func mage_balance_deck(deck: Array,collection: Dictionary) -> Array:
 var result: Array = deck.duplicate()
 var index: int = result.find("ward")
 if index<0 or result.count("burning_bolt")>=2:
  return []
 result[index] = "burning_bolt"
 if not valid_deck(result,"mage",collection):
  return []
 return result

static func new_account_collection() -> Dictionary:
 var result: Dictionary = starter_collection()
 result["burning_bolt"] = maxi(2,int(result.get("burning_bolt",0)))
 for id in STARTER_ACTIVATORS:
  result[id] = 1
 return result

static func initial_deck(hero: String,collection: Dictionary) -> Array:
 if not DECKS.has(hero):
  return []
 var result: Array = DECKS[hero].duplicate()
 if hero=="mage":
  var improved: Array = mage_balance_deck(result,collection)
  if not improved.is_empty():
   result = improved
 # A referencia historica e os saves antigos permanecem validos.
 # Troca uma copia redundante, sem remover nenhuma abertura especifica.
 var starter_id: String = starter_activator(hero)
 if int(collection.get(starter_id,0))>0:
  var replace_id: String = str({"warrior":"guard","mage":"arcane","renegade":"ambush","hunter":"dodge","samurai":"dodge"}[hero])
  var position: int = result.rfind(replace_id)
  if position>=0:
   var candidate: Array = result.duplicate()
   candidate[position] = starter_id
   if valid_deck(candidate,hero,collection):
    result = candidate
 return result

static func valid_deck(deck: Variant, hero: String, collection: Dictionary) -> bool:
 if not deck is Array or deck.size()!=DECK_SIZE or not DECKS.has(hero):
  return false
 var attacks: int = 0
 for id in deck:
  if not id is String or not allowed(id,hero):
   return false
  if deck.count(id)>mini(copy_limit(id),int(collection.get(id,0))):
   return false
  if is_offensive(DATA[id]):
   attacks += 1
 return attacks>=6

# Descricao compartilhada por loja, mao e inspecao; usa carta efetiva quando fornecida.
static func is_offensive(card: Dictionary) -> bool:
 return card.type=="attack" or card.type=="combo"

const FUSION_BONUS = 2
# Receitas adicionais sao simetricas. Os IDs de origem continuam nas maos,
# nos montes e no descarte; o resultado nao entra na colecao.
const EXTRA_FUSIONS = {"strike+heavy":{"name":"Investida cortante","type":"combo","hits":[22],"school":"physical"},"action_focus+heavy":{"name":"Investida concentrada","type":"combo","hits":[19],"school":"physical"},"action_focus+fire":{"name":"Chama concentrada","type":"combo","hits":[24],"school":"magic"},"flame_enchantment+heavy":{"name":"Espada flamejante","type":"combo","hits":[18],"school":"physical","status":"burn","tick_damage":4,"ticks":2},"guard+riposte":{"name":"Defesa vingativa","type":"reaction","trigger":"attack","duration":1,"effect":"shield","value":8,"fusion_effects":[{"effect":"shield","value":8},{"effect":"counter","value":9}]},"guard+renewal":{"name":"Guarda restauradora","type":"reaction","trigger":"attack","duration":1,"effect":"shield","value":8,"fusion_effects":[{"effect":"shield","value":8},{"effect":"heal","value":8}]},"ward+mana_echo":{"name":"Barreira absorvente","type":"reaction","trigger":"magic","duration":2,"effect":"shield","value":16,"fusion_effects":[{"effect":"shield","value":16},{"effect":"energy","value":3}]},"action_heal+guard":{"name":"Guarda medicinal","type":"reaction","trigger":"attack","duration":1,"effect":"shield","value":8,"fusion_effects":[{"effect":"shield","value":8},{"effect":"heal","value":5}]},"action_mana+ward":{"name":"Barreira de reserva","type":"reaction","trigger":"magic","duration":3,"effect":"shield","value":16,"fusion_effects":[{"effect":"shield","value":16},{"effect":"energy","value":2}]},"action_heal+action_mana":{"name":"Revigoramento","type":"action","effect":"heal","value":5,"fusion_effects":[{"effect":"heal","value":5},{"effect":"energy","value":2}]},"action_heal+action_mend":{"name":"Tratamento intensivo","type":"action","effect":"heal","value":16,"fusion_effects":[{"effect":"heal","value":16}]},"action_draw+action_focus":{"name":"Preparacao concentrada","type":"action","effect":"draw","value":2,"fusion_effects":[{"effect":"draw","value":2},{"effect":"focus","value":4}]}}

static func extra_recipe(first: String,second: String) -> Dictionary:
 return EXTRA_FUSIONS.get(first+"+"+second,EXTRA_FUSIONS.get(second+"+"+first,{}))

# Can_fuse descreve a receita, nao autoriza sua execucao sem o iniciador.
static func starter_activator(hero: String) -> String:
 return "fusion_concentrated_flame" if hero=="mage" else FUSION_SEAL

static func is_fusion_activator(id: String) -> bool:
 return DATA.has(id) and bool(DATA[id].get("fusion_activator",false))

static func fusion_activator_id(first: String,second: String) -> String:
 return str(FUSION_ACTIVATORS.get(first+"+"+second,FUSION_ACTIVATORS.get(second+"+"+first,"")))

static func requires_fusion_seal(first: String,second: String) -> bool:
 return not fusion_activator_id(first,second).is_empty()

static func activation_index(hand: Array,first: int,second: int,requested: int = -1) -> int:
 if first<0 or second<0 or first>=hand.size() or second>=hand.size() or first==second:
  return -1
 var required: String = fusion_activator_id(str(hand[first]),str(hand[second]))
 if required.is_empty():
  return -1
 if requested!=-1:
  return requested if requested>=0 and requested<hand.size() and requested!=first and requested!=second and hand[requested]==required else -1
 return hand.find(required)

static func can_fuse(first: String,second: String) -> bool:
 if not DATA.has(first) or not DATA.has(second):
  return false
 return not extra_recipe(first,second).is_empty() or (DATA[first].type=="combo" and second in DATA[first].combo_parts)

static func extra_recipe_text(id: String) -> String:
 var names: Array[String] = []
 for key in EXTRA_FUSIONS:
  var parts: PackedStringArray = str(key).split("+")
  if id in parts:
   var other: String = parts[1] if parts[0]==id else parts[0]
   names.append(str(DATA[FUSION_ACTIVATORS[key]].name)+" + "+str(DATA[other].name)+" = "+str(EXTRA_FUSIONS[key].name))
 return " / ".join(names)

static func effect_list(card: Dictionary) -> Array:
 return card.get("fusion_effects",[card])

static func field_card(entry: Dictionary) -> Dictionary:
 var material: String = str(entry.get("material",""))
 return DATA[entry.id].duplicate(true) if material.is_empty() else fuse_cards(str(entry.id),material)

static func combo_partners(hand: Array,index: int,energy: int = -1) -> Array:
 var result: Array = []
 if index<0 or index>=hand.size():
  return result
 var starter: Dictionary = DATA[hand[index]]
 for i in range(hand.size()):
  if i!=index and can_fuse(str(hand[index]),str(hand[i])):
   if requires_fusion_seal(str(hand[index]),str(hand[i])) and activation_index(hand,index,i)<0:
    continue
   if energy<0 or int(starter.cost)+int(DATA[hand[i]].cost)<=energy:
    result.append(i)
 return result

# Lista receitas distintas, independentemente da ordem e das copias no baralho.
# A orientacao do par respeita as aberturas que exigem material.
static func deck_fusions(deck: Array) -> Array:
 var ids: Array[String] = []
 for id in deck:
  if DATA.has(id) and not ids.has(str(id)):
   ids.append(str(id))
 var result: Array = []
 for i in range(ids.size()):
  for j in range(i+1,ids.size()):
   var first: String = ids[i]
   var second: String = ids[j]
   if not can_fuse(first,second):
    var temporary: String = first
    first = second
    second = temporary
   if can_fuse(first,second) and (not requires_fusion_seal(first,second) or fusion_activator_id(first,second) in deck):
    result.append({"first":first,"second":second,"card":fuse_cards(first,second)})
 return result

static func fusion_kind(card: Dictionary) -> String:
 if card.type=="reaction":
  return "ARMADILHA"
 if card.type=="action":
  return "SUPORTE"
 return "ATAQUE"

static func fusion_rule(card: Dictionary) -> String:
 var prefix: String = "Consome o iniciador específico e os dois materiais. " if not str(card.get("activation","")).is_empty() else "Consome a abertura e o material. "
 match card.type:
  "reaction": return prefix+"Ocupa 1 espaço de armadilha; revela ao ativar."
  "action": return prefix+"Usa 1 ação de suporte; preserva o ataque."
 return prefix+"Usa o único ataque do turno."

static func combo_names(ids: Array) -> String:
 var names: Array[String] = []
 for id in ids:
  names.append(str(DATA[id].name))
 return " / ".join(names)

static func attack_statuses(card: Dictionary) -> Array:
 if card.has("fusion_statuses"):
  return card.fusion_statuses
 if card.has("status"):
  return [{"id":card.status,"damage":card.tick_damage,"ticks":card.ticks}]
 return []

# Uma unica jogada, com a escola da abertura e os efeitos de ambas.
static func fuse_cards(starter_id: String,material_id: String) -> Dictionary:
 if not DATA.has(starter_id) or not DATA.has(material_id):
  return {}
 var starter: Dictionary = DATA[starter_id]
 var material: Dictionary = DATA[material_id]
 var recipe: Dictionary = extra_recipe(starter_id,material_id)
 if not recipe.is_empty():
  var fused: Dictionary = recipe.duplicate(true)
  fused.cost = int(starter.cost)+int(material.cost)
  fused.level = maxi(int(starter.level),int(material.level))
  fused.fusion_material = material_id
  fused.activation = fusion_activator_id(starter_id,material_id)
  return fused
 if starter.type!="combo" or material_id not in starter.combo_parts:
  return {}
 var result: Dictionary = starter.duplicate(true)
 result.erase("combo_parts")
 result["fusion_material"] = material_id
 result.name = str(starter.name)+" + "+str(material.name)
 result.cost = int(starter.cost)+int(material.cost)
 result.level = maxi(int(starter.level),int(material.level))
 result.hits = [int(starter.hits[0])+int(material.hits[0])+FUSION_BONUS]
 for key in ["pierce","execute_bonus","status_bonus","energy_on_hit","rupture"]:
  var amount: int = int(starter.get(key,0))+int(material.get(key,0))
  if amount>0:
   result[key] = amount
 var steal: int = maxi(int(starter.get("lifesteal",0)),int(material.get("lifesteal",0)))
 if steal>0:
  result.lifesteal = steal
 var merged: Dictionary = {}
 for source in [starter,material]:
  for effect in attack_statuses(source):
   var status_id: String = str(effect.id)
   var old: Dictionary = merged.get(status_id,{})
   merged[status_id] = {"id":status_id,"damage":maxi(int(effect.damage),int(old.get("damage",0))),"ticks":maxi(int(effect.ticks),int(old.get("ticks",0)))}
 for key in ["status","tick_damage","ticks"]:
  result.erase(key)
 result["fusion_statuses"] = merged.values()
 return result

static func effect_text(card: Dictionary) -> String:
 if card.get("fusion_activator",false):
  return "Ativa uma fusão com 2 materiais"
 if card.has("fusion_effects"):
  var labels: Array[String] = []
  for item in card.fusion_effects:
   var single: Dictionary = item.duplicate()
   single.type = card.type
   labels.append(effect_text(single))
  return " + ".join(labels)
 if card.type=="action":
  var action_labels: Dictionary = {"heal":"Cura","draw":"Compra cartas","focus":"Proximo ataque +","cleanse":"Remove efeitos negativos","energy":"Recupera energia","dispel":"Descarta reacoes inimigas"}
  if card.effect=="regen":
   return "Regenera %d HP por %d turnos" % [card.value,card.ticks]
  if card.effect=="sacrifice":
   return "Sacrifica %d HP; recupera %d energia" % [card.hp_cost,card.value]
  return str(action_labels[card.effect])+" "+str(card.value)
 if card.type=="reaction":
  var labels: Dictionary = {"shield":"Bloqueio","counter":"Contra-ataque","heal":"Cura","cancel":"Esquiva","energy":"Recupera energia","drain_energy":"Retira energia inimiga","weaken":"Reduz dano do ataque"}
  return str(labels[card.effect])+(" "+str(card.value) if card.effect!="cancel" else "")
 var hits: Array[String] = []
 for hit in card.hits:
  hits.append(str(hit))
 var result: String = "Dano "+" + ".join(hits)
 if card.has("combo_parts"):
  result += " base | Requer material"
 elif card.has("fusion_material"):
  result += " | Fusao (+%d incluso)" % FUSION_BONUS
 if card.has("execute_bonus"):
  result += " | +%d se alvo com HP <= 1/3" % int(card.execute_bonus)
 if card.has("status_bonus"):
  result += " | +%d contra alvo afetado" % int(card.status_bonus)
 if card.has("energy_on_hit"):
  result += " | +%d energia ao causar dano" % int(card.energy_on_hit)
 if card.has("rupture"):
  result += " | Remove %d reacao restante ao causar dano" % int(card.rupture)
 return result

static func describe(card: Dictionary) -> String:
 if card.get("fusion_activator",false):
  return "Carta iniciadora: "+str(card.name)+". Exige "+combo_names(card.fusion_materials)+". Consome esta carta e os dois materiais. Custo total: %d EN. %s" % [int(DATA[card.fusion_materials[0]].cost)+int(DATA[card.fusion_materials[1]].cost),effect_text(fuse_cards(str(card.fusion_materials[0]),str(card.fusion_materials[1])))]
 var result: String = effect_text(card)
 if not str(card.get("activation","")).is_empty():
  result = "Requer "+str(DATA[card.activation].name)+" | "+result
 if card.type=="action":
  if card.effect=="cleanse":
   result += " (maior dano restante primeiro)"
  elif card.effect=="dispel":
   result += " (mais antigas primeiro; sem ativar)"
  return result+" | Imediata, nao gasta ataque. Limite 1 acao por turno."
 if card.type=="reaction":
  var triggers: Dictionary = {"attack":"qualquer ataque","heavy":"ataque nivel 2+","light":"ataque nivel 1","physical":"ataque fisico","magic":"ataque magico","combo":"combo","low_hp":"ataque com HP <= 1/3"}
  var duration: String = "ate ativar" if int(card.duration)==0 else "%d turno(s)" % int(card.duration)
  if card.effect=="weaken":
   result += " (total do ataque, antes do bloqueio)"
  return result+" | "+str(triggers[card.trigger])+" | "+duration+(" | 1 espaço, 3 cartas" if not str(card.get("activation","")).is_empty() else (" | 1 espaço, 2 cartas" if card.has("fusion_material") else ""))
 result += " | "+("Magico" if card.school=="magic" else "Fisico")
 if int(card.get("pierce",0))>0:
  result += " | Ignora ate %d de bloqueio" % int(card.pierce)
 if int(card.get("lifesteal",0))>0:
  result += " | Cura %d%% do dano real" % int(card.lifesteal)
 for effect in attack_statuses(card):
  result += " | "+str(STATUS_NAMES[effect.id])+": %d dano por %d turnos" % [effect.damage,effect.ticks]
 if card.has("combo_parts"):
  result += "\nCombine com UMA carta da mao: "+combo_names(card.combo_parts)+". Ambas sao descartadas. Custos e efeitos combinados em um unico ataque (+%d dano)." % FUSION_BONUS
 elif card.has("combo_part_of"):
  result += "\nMaterial de: "+combo_names(card.combo_part_of)+". Tambem funciona como ataque normal."
 return result

# Prioriza a maior perda de HP futura; empate resolvido por ID.
static func cleanse_order(statuses: Dictionary,limit: int) -> Array:
 var keys: Array = statuses.keys()
 keys.sort_custom(func(a,b):
  var damage_a: int = int(statuses[a].damage)*int(statuses[a].remaining)
  var damage_b: int = int(statuses[b].damage)*int(statuses[b].remaining)
  return str(a)<str(b) if damage_a==damage_b else damage_a>damage_b
 )
 return keys.slice(0,mini(maxi(0,limit),keys.size()))
