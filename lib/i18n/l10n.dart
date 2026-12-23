enum AppLang { en, es, mixed }

/// Textos en inglés y español.
/// `t` = títulos y etiquetas (en modo mixto salen en inglés).
/// `d` = descripciones y ayudas (en modo mixto salen en español).
class L {
  static AppLang lang = AppLang.mixed;

  static String t(String key) {
    final v = _s[key];
    if (v == null) return key;
    return lang == AppLang.es ? v[1] : v[0];
  }

  static String d(String key) {
    final v = _s[key];
    if (v == null) return key;
    return lang == AppLang.en ? v[0] : v[1];
  }

  /// Nombre legible de un campo del historial.
  static String fieldLabel(String id) {
    final i = id.indexOf(':');
    if (i < 0) return t('f_$id');
    final p = id.substring(0, i);
    final k = id.substring(i + 1);
    switch (p) {
      case 'score':
        return '${t('ab_$k')} (${t('score')})';
      case 'ovr':
        return '${t('manual')}: ${_ovrName(k)}';
      case 'saveProf':
        return '${t('saves')}: ${t('ab_$k')}';
      case 'skillProf':
        return '${t('sk_$k')} (${t('proficiency')})';
      case 'slots':
        return '${t('lu_slots')} $k';
      case 'cls':
        // cls:<id>:name | subclass | level | cast (multiclase)
        return switch (k.substring(k.lastIndexOf(':') + 1)) {
          'name' => t('f_className'),
          'subclass' => t('f_subclass'),
          'level' => t('f_class_level'),
          'cast' => t('f_castAbility'),
          _ => id,
        };
    }
    return id;
  }

  static String _ovrName(String k) {
    if (k.startsWith('mod:')) return t('ab_${k.substring(4)}');
    if (k.startsWith('save:')) return '${t('saves')} ${t('ab_${k.substring(5)}')}';
    if (k.startsWith('skill:')) return t('sk_${k.substring(6)}');
    return t('f_$k');
  }
}

const Map<String, List<String>> _s = {
  // Personajes (varios por móvil)
  'characters': ['Characters', 'Personajes'],
  'welcome': ['Welcome', 'Bienvenido'],
  'welcome_d': [
    'There are no characters yet. Create one or import a file someone shared with you.',
    'Todavía no hay personajes. Crea uno o importa un archivo que te hayan compartido.'
  ],
  'blank_sheet': ['Blank sheet', 'Hoja en blanco'],
  'blank_sheet_d': ['Fill everything in by hand.', 'Lo rellenas todo a mano.'],
  'new_character': ['New character', 'Personaje nuevo'],
  'unnamed': ['Unnamed', 'Sin nombre'],
  'delete_character': ['Delete character', 'Borrar personaje'],
  'delete_character_d': [
    'The sheet, its history and its rolls will be deleted from this phone. Export it first if you want a copy. This cannot be undone.',
    'Se borrarán de este móvil la hoja, su historial y sus tiradas. Expórtala antes si quieres una copia. No se puede deshacer.'
  ],
  // Pestañas
  'tab_sheet': ['Sheet', 'Hoja'],
  'tab_combat': ['Combat', 'Combate'],
  'tab_gear': ['Gear', 'Equipo'],
  'tab_dice': ['Dice', 'Dados'],
  'tab_history': ['History', 'Historial'],
  // Atributos
  'ab_str': ['Strength', 'Fuerza'],
  'ab_dex': ['Dexterity', 'Destreza'],
  'ab_con': ['Constitution', 'Constitución'],
  'ab_int': ['Intelligence', 'Inteligencia'],
  'ab_wis': ['Wisdom', 'Sabiduría'],
  'ab_cha': ['Charisma', 'Carisma'],
  'abbr_str': ['STR', 'FUE'],
  'abbr_dex': ['DEX', 'DES'],
  'abbr_con': ['CON', 'CON'],
  'abbr_int': ['INT', 'INT'],
  'abbr_wis': ['WIS', 'SAB'],
  'abbr_cha': ['CHA', 'CAR'],
  'abbr_prof': ['PROF', 'COMP'],
  'base': ['base', 'base'],
  // Habilidades
  'sk_acrobatics': ['Acrobatics', 'Acrobacias'],
  'sk_animal_handling': ['Animal Handling', 'Trato con animales'],
  'sk_arcana': ['Arcana', 'Arcanos'],
  'sk_athletics': ['Athletics', 'Atletismo'],
  'sk_deception': ['Deception', 'Engaño'],
  'sk_history': ['History', 'Historia'],
  'sk_insight': ['Insight', 'Perspicacia'],
  'sk_intimidation': ['Intimidation', 'Intimidación'],
  'sk_investigation': ['Investigation', 'Investigación'],
  'sk_medicine': ['Medicine', 'Medicina'],
  'sk_nature': ['Nature', 'Naturaleza'],
  'sk_perception': ['Perception', 'Percepción'],
  'sk_performance': ['Performance', 'Interpretación'],
  'sk_persuasion': ['Persuasion', 'Persuasión'],
  'sk_religion': ['Religion', 'Religión'],
  'sk_sleight_of_hand': ['Sleight of Hand', 'Juego de manos'],
  'sk_stealth': ['Stealth', 'Sigilo'],
  'sk_survival': ['Survival', 'Supervivencia'],
  // Campos
  'f_name': ['Name', 'Nombre'],
  'f_className': ['Class', 'Clase'],
  'f_subclass': ['Subclass', 'Subclase'],
  'f_race': ['Race', 'Raza'],
  'f_background': ['Background', 'Trasfondo'],
  'f_alignment': ['Alignment', 'Alineamiento'],
  'f_level': ['Level', 'Nivel'],
  'f_xp': ['Experience', 'Experiencia'],
  'f_maxHp': ['Max HP', 'PV máximos'],
  'f_hp': ['HP', 'PV'],
  'f_tempHp': ['Temp HP', 'PV temporales'],
  'f_speed': ['Speed', 'Velocidad'],
  'f_hitDice': ['Hit Dice', 'Dados de golpe'],
  'f_acFormula': ['AC formula', 'Fórmula de CA'],
  'f_notes': ['Notes', 'Notas'],
  // Hechizos
  'tab_spells': ['Spells', 'Hechizos'],
  'spellcasting': ['Spellcasting', 'Lanzamiento'],
  'cast_ability': ['Casting ability', 'Característica'],
  'spell_attack': ['Spell attack', 'Ataque de hechizo'],
  'spell_dc': ['Spell save DC', 'CD de hechizos'],
  'spell_slots': ['Spell slots', 'Espacios de hechizo'],
  'slots_hint': [
    'Tap a slot to spend it, tap a spent one to get it back.',
    'Toca un espacio para gastarlo; toca uno gastado para recuperarlo.'
  ],
  'edit_slots': ['Edit slots', 'Editar espacios'],
  'slots_auto': ['Automatic', 'Automático'],
  'slots_auto_d': [
    'From class, subclass and level (SRD table). Changing a number by hand turns it off.',
    'Según clase, subclase y nivel (tabla del SRD). Cambiar un número a mano lo apaga.'
  ],
  'slots_auto_none': [
    'The class has no slot table (write it in English or Spanish, e.g. Wizard / Mago). Enter them by hand.',
    'La clase no tiene tabla de espacios (escríbela en inglés o español, p. ej. Wizard / Mago). Escríbelos a mano.'
  ],
  'slots_level': ['Slots of level', 'Espacios de nivel'],
  'long_rest': ['Long rest', 'Descanso largo'],
  'cantrips': ['Cantrips', 'Trucos'],
  'prepared': ['Prepared', 'Preparados'],
  'spellbook': ['Spellbook', 'Libro de hechizos'],
  'no_spells': [
    'No spells yet. Tap + to browse the catalog or write your own.',
    'Aún no hay hechizos. Toca + para abrir el catálogo o escribir el tuyo.'
  ],
  'add_spell': ['Add spell', 'Añadir hechizo'],
  'new_spell': ['New spell', 'Hechizo nuevo'],
  'edit_spell': ['Edit spell', 'Editar hechizo'],
  'catalog': ['Spell catalog', 'Catálogo de hechizos'],
  'search': ['Search', 'Buscar'],
  'any': ['Any', 'Cualquiera'],
  'f_class': ['Class', 'Clase'],
  'f_level_short': ['Level', 'Nivel'],
  'f_school': ['School', 'Escuela'],
  'cantrip': ['Cantrip', 'Truco'],
  'level_n': ['Level', 'Nivel'],
  'cast_time': ['Casting Time', 'Tiempo de lanzamiento'],
  'range': ['Range', 'Alcance'],
  'components': ['Components', 'Componentes'],
  'duration': ['Duration', 'Duración'],
  'at_higher': ['At higher levels.', 'A niveles superiores.'],
  'concentration': ['Concentration', 'Concentración'],
  'ritual': ['Ritual', 'Ritual'],
  'remove_spell': ['Remove from sheet', 'Quitar de la hoja'],
  'already_added': ['Already on your sheet', 'Ya está en tu hoja'],
  'spell_damage': ['Damage dice', 'Dados de daño'],
  'spell_material': ['Materials', 'Materiales'],
  'spell_desc': ['Description', 'Descripción'],
  'spell_higher': ['At higher levels', 'A niveles superiores'],
  'spell_name': ['Name', 'Nombre'],
  'spells_roll': ['Spells', 'Hechizos'],
  'total': ['Total', 'Total'],
  'version': ['Version', 'Versión'],
  'version_dev': ['Development build', 'Compilación de desarrollo'],
  'save_vs': ['save', 'salvación'],
  'dc': ['DC', 'CD'],
  'if_hurt': ['if hurt', 'si está herido'],
  // Tipos de daño
  'dt_acid': ['Acid', 'Ácido'],
  'dt_bludgeoning': ['Bludgeoning', 'Contundente'],
  'dt_cold': ['Cold', 'Frío'],
  'dt_fire': ['Fire', 'Fuego'],
  'dt_force': ['Force', 'Fuerza'],
  'dt_lightning': ['Lightning', 'Relámpago'],
  'dt_necrotic': ['Necrotic', 'Necrótico'],
  'dt_piercing': ['Piercing', 'Perforante'],
  'dt_poison': ['Poison', 'Veneno'],
  'dt_psychic': ['Psychic', 'Psíquico'],
  'dt_radiant': ['Radiant', 'Radiante'],
  'dt_slashing': ['Slashing', 'Cortante'],
  'dt_thunder': ['Thunder', 'Trueno'],
  'see_card': ['See card', 'Ver carta'],
  'beam': ['Beam', 'Rayo'],
  'beams': ['beams', 'rayos'],
  'hit': ['Hit', 'Impacta'],
  'deck_hide': ['Hide cards', 'Ocultar cartas'],
  'deck_show': ['Show cards', 'Mostrar cartas'],
  'roll_hits': ['Damage (%s hits)', 'Daño (%s impactos)'],
  'cast_slot': ['Level %s slot', 'Espacio de nivel %s'],
  'up_targets': ['+%s targets', '+%s objetivos'],
  'up_target': ['+1 target', '+1 objetivo'],
  'up_projectiles': ['+%s (total %t)', '+%s (en total %t)'],
  'tr_working': ['Translating automatically…', 'Traduciendo automáticamente…'],
  'tr_retry': ['Retry', 'Reintentar'],
  'tr_failed': [
    'Could not translate (the Spanish model downloads once, with internet). Showing the English text.',
    'No se pudo traducir (el modelo de español se descarga una vez, con internet). Se muestra el texto en inglés.'
  ],
  'tr_auto': [
    'Automatic translation. You can correct it by editing the spell.',
    'Traducción automática. Puedes corregirla editando el hechizo.'
  ],
  'tr_section': ['Spanish translation', 'Traducción al español'],
  'tr_section_d': [
    'What you write here is shown in Spanish and Mixed modes. Effects by level are always calculated from the English text.',
    'Lo que escribas aquí se muestra en los modos Español y Mixto. Los efectos por nivel se calculan siempre con el texto en inglés.'
  ],
  'scaled_at': ['scaled to level', 'escalado a nivel'],
  'srd_note': [
    'Spell text: SRD 5.1 (CC-BY-4.0), in English. You can edit any spell.',
    'Texto de hechizos: SRD 5.1 (CC-BY-4.0), en inglés. Puedes editar cualquiera.'
  ],
  'school_abjuration': ['Abjuration', 'Abjuración'],
  'school_conjuration': ['Conjuration', 'Conjuración'],
  'school_divination': ['Divination', 'Adivinación'],
  'school_enchantment': ['Enchantment', 'Encantamiento'],
  'school_evocation': ['Evocation', 'Evocación'],
  'school_illusion': ['Illusion', 'Ilusión'],
  'school_necromancy': ['Necromancy', 'Nigromancia'],
  'school_transmutation': ['Transmutation', 'Transmutación'],
  'class_artificer': ['Artificer', 'Artífice'],
  'wd_error': ['Could not reach wikidot', 'No se pudo conectar con wikidot'],
  'wd_done': ['Spells downloaded', 'Hechizos descargados'],
  'wd_import': ['Import from wikidot', 'Importar de wikidot'],
  'wd_name_or_link': ['Spell name or link', 'Nombre o enlace del hechizo'],
  'wd_refresh': ['Update list from wikidot', 'Actualizar lista de wikidot'],
  'wd_get_all': ['All 2014 spells', 'Todos los hechizos de 2014'],
  'wd_get_all_hint': [
    'Download the full list from dnd5e.wikidot.com (needs internet once).',
    'Descarga la lista completa de dnd5e.wikidot.com (necesita internet una vez).'
  ],
  'wd_download': ['Download', 'Descargar'],
  // Elecciones de clase (Fase 3, bloque 3)
  'class_choices': ['Class choices', 'Elecciones de clase'],
  'class_choice': ['Class choice', 'Elección de clase'],
  'ck_pact': ['Pact Boon', 'Pacto'],
  'ck_invocation': ['Invocations', 'Invocaciones'],
  'ck_metamagic': ['Metamagic', 'Metamagia'],
  'ck_maneuver': ['Maneuvers', 'Maniobras'],
  'ck_style': ['Fighting Style', 'Estilo de combate'],
  'ck_expertise': ['Expertise', 'Pericias'],
  'ck_asi': ['Ability Score Improvement or feat', 'Mejora de característica o dote'],
  'ck_other': ['Other choices', 'Otras elecciones'],
  'ch_add_kind': ['Add a type of choice', 'Añadir un tipo de elección'],
  'ch_need_class': [
    'Write your class (in English, as on wikidot) to see how many choices you get.',
    'Escribe tu clase (en inglés, como en wikidot) para ver cuántas elecciones te tocan.'
  ],
  'ch_get_d': [
    'Download your class and subclass from dnd5e.wikidot.com to see how many choices you get and the options as cards (needs internet once).',
    'Baja tu clase y subclase de dnd5e.wikidot.com para ver cuántas elecciones te tocan y las opciones como cartas (necesita internet una vez).'
  ],
  'ch_get': ['Download from wikidot', 'Bajar de wikidot'],
  'ch_auto': ['Automatic', 'Automático'],
  'jack': ['Jack of All Trades', 'Aprendiz de todo'],
  'jack_d': [
    'Half proficiency (rounded down) on checks without proficiency, initiative included',
    'Media competencia (hacia abajo) en pruebas sin competencia, iniciativa incluida'
  ],
  'athlete': ['Remarkable Athlete', 'Atleta notable'],
  'athlete_d': [
    'Half proficiency (rounded up) on STR, DEX and CON checks without proficiency',
    'Media competencia (hacia arriba) en pruebas de FUE, DES y CON sin competencia'
  ],
  'ch_pre_level': ['level %s', 'nivel %s'],
  'ch_pre_pact': ['Pact of the %s', 'Pacto %s'],
  'ch_pre_spell': ['knowing %s', 'conocer %s'],
  'ch_pre_unmet': ['Prerequisite not met', 'Requisito sin cumplir'],
  'ch_prereq': ['Prerequisite', 'Requisito'],
  'ch_no_text': ['No text. Edit the card to write it.', 'Sin texto. Edita la carta para escribirlo.'],
  'ch_asi': ['Ability Score Improvement', 'Mejora de característica'],
  'ch_asi_hint': ['e.g. STR +2 or STR +1, DEX +1', 'p. ej. FUE +2 o FUE +1, DES +1'],
  'ch_level': ['Level gained', 'Nivel en que se ganó'],
  'ch_detail': ['What you picked', 'Lo elegido'],
  'ch_text': ['Text', 'Texto'],
  'ch_note': ['Note', 'Nota'],
  'ch_remove': ['Remove', 'Quitar'],
  'ch_edit': ['Edit', 'Editar'],
  'ch_choose': ['Choose', 'Elegir'],
  'ch_manual': ['Write by hand', 'Escribir a mano'],
  'ch_no_prof': [
    'Expertise: drag a skill you are proficient in. Its circle on the sheet shows the same.',
    'Pericias: arrastra una habilidad en la que tengas competencia. Su círculo en la Hoja muestra lo mismo.'
  ],
  'ch_slots': ['Number of choices', 'Número de elecciones'],
  'ch_slots_hint': ['0 = from your class', '0 = según tu clase'],
  'ch_missing': ['%s left to choose', 'Faltan %s por elegir'],
  'ch_extra': ['%s more than your class gives (that is fine if your DM allows it)', '%s más de las que da tu clase (vale si tu DM lo permite)'],
  'ch_search': ['Search', 'Buscar'],
  'ch_deck_empty': [
    'No options downloaded. Tap an empty slot to write one by hand.',
    'No hay opciones bajadas. Toca un hueco vacío para escribir una a mano.'
  ],
  'ch_deck_hint': [
    'Long-press and drag a card to a slot to choose it; drag it back here to remove it. Tap to read it.',
    'Mantén pulsada una carta y arrástrala a un hueco para elegirla; devuélvela aquí para quitarla. Tócala para leerla.'
  ],
  'bulk_spells': ['Download all wikidot spells', 'Bajar todos los hechizos de wikidot'],
  'bulk_d': [
    'Downloads every spell page from dnd5e.wikidot.com and translates them to Spanish on the phone, so they all work offline. It takes a while: keep the app open. The first time, the Spanish model (~30 MB) is downloaded. If you cancel or it fails, it resumes where it stopped.',
    'Baja todas las páginas de hechizos de dnd5e.wikidot.com y las traduce al español en el móvil, para que funcionen sin conexión. Tarda un rato: deja la app abierta. La primera vez se baja el modelo de español (~30 MB). Si cancelas o falla, retoma donde se quedó.'
  ],
  'bulk_list': ['Downloading the spell list...', 'Bajando la lista de hechizos...'],
  'bulk_downloading': ['Downloading spells: %a of %b', 'Bajando hechizos: %a de %b'],
  'bulk_translating': ['Translating spells: %a of %b', 'Traduciendo hechizos: %a de %b'],
  'bulk_counts': ['%a of %b downloaded, %c translated', '%a de %b bajados, %c traducidos'],
  'bulk_none': ['Nothing downloaded yet', 'Todavía no se bajó nada'],
  'bulk_done': ['All done.', 'Terminado.'],
  'bulk_cancelled': ['Cancelled. You can resume later.', 'Cancelado. Puedes retomarlo luego.'],
  'bulk_failed': ['%s spells could not be read (they are retried next time).', 'No se pudieron leer %s hechizos (se reintentan la próxima vez).'],
  'bulk_error': [
    'Stopped: no connection to wikidot or the translator is not available. You can resume later.',
    'Se detuvo: sin conexión con wikidot o el traductor no está disponible. Puedes retomarlo luego.'
  ],
  'bulk_start': ['Start', 'Empezar'],
  'bulk_resume': ['Resume', 'Retomar'],
  'bulk_hide': ['Hide', 'Ocultar'],
  'pick_from_list': ['Pick from wikidot', 'Elegir de wikidot'],
  'wd_options_get': [
    'Download the names of classes, subclasses, races and backgrounds from dnd5e.wikidot.com (needs internet once; then they stay on the phone).',
    'Descarga los nombres de clases, subclases, razas y trasfondos de dnd5e.wikidot.com (necesita internet una vez; luego quedan en el móvil).'
  ],
  'wd_subclass_need_class': [
    'Write or pick the class first.',
    'Escribe o elige primero la clase.'
  ],
  'wd_subclass_none': [
    'No subclasses found for "%s". Write the class in English as on wikidot (e.g. Warlock), or write the subclass by hand.',
    'No hay subclases para "%s". Escribe la clase en inglés como en wikidot (p. ej. Warlock) o escribe la subclase a mano.'
  ],
  'wd_names_note': [
    'Names in English, as on wikidot. You can still edit the text by hand.',
    'Nombres en inglés, como en wikidot. Puedes seguir editando el texto a mano.'
  ],
  'wd_note': [
    'List from dnd5e.wikidot.com. Each spell downloads when you open it and then works offline',
    'Lista de dnd5e.wikidot.com. Cada hechizo se descarga al abrirlo y luego funciona sin conexión'
  ],
  'added_to_grimoire': ['added to your grimoire', 'añadido a tu grimorio'],
  'view_cards': ['Cards', 'Cartas'],
  'view_list': ['List', 'Lista'],
  'grimoire': ['Grimoire', 'Grimorio'],
  'grimoire_hint': [
    'Long-press a card and drag it to a slot to prepare it. Drag it back here to unprepare.',
    'Mantén pulsada una carta y arrástrala a un hueco para prepararla. Arrástrala aquí para quitarla.'
  ],
  'hand': ['Prepared spells', 'Hechizos preparados'],
  'card_slots': ['Card slots', 'Huecos de carta'],
  'cantrip_slots': ['Cantrip slots', 'Huecos de trucos'],
  'prepared_slots': ['Spell slots (cards)', 'Huecos de hechizos'],
  'empty_grimoire': [
    'Your grimoire is empty. Open the catalog to add spells.',
    'Tu grimorio está vacío. Abre el catálogo para añadir hechizos.'
  ],
  'prepare': ['Prepare', 'Preparar'],
  'unprepare': ['Unprepare', 'Quitar de preparados'],
  'pick_spell': ['Choose a spell', 'Elige un hechizo'],
  'only_cantrips': ['Only cantrips go here.', 'Aquí solo van trucos.'],
  'no_cantrips_here': [
    'Cantrips go in the cantrip slots.',
    'Los trucos van en los huecos de trucos.'
  ],
  'slots_full': ['No free slots', 'No quedan huecos libres'],
  'class_bard': ['Bard', 'Bardo'],
  'class_cleric': ['Cleric', 'Clérigo'],
  'class_druid': ['Druid', 'Druida'],
  'class_paladin': ['Paladin', 'Paladín'],
  'class_ranger': ['Ranger', 'Explorador'],
  'class_sorcerer': ['Sorcerer', 'Hechicero'],
  'class_warlock': ['Warlock', 'Brujo'],
  'class_wizard': ['Wizard', 'Mago'],
  'lore': ['Notebook', 'Libreta'],
  'lore_hint': [
    'Write your character\'s lore, story and notes here. It saves automatically.',
    'Escribe aquí la historia, el lore y los apuntes de tu personaje. Se guarda solo.'
  ],
  'lore_first': ['Notes', 'Notas'],
  'lore_page': ['Page %s', 'Página %s'],
  'lore_add': ['New page', 'Página nueva'],
  'lore_rename': ['Rename page', 'Renombrar página'],
  'lore_delete': ['Delete page', 'Borrar página'],
  'lore_delete_q': ['Delete this page and its text?', '¿Borrar esta página y su texto?'],
  'show_more': ['Show more', 'Ver más'],
  'show_less': ['Show less', 'Ver menos'],
  'f_inspiration': ['Inspiration', 'Inspiración'],
  'f_ac': ['Armor Class', 'Clase de armadura'],
  'f_init': ['Initiative', 'Iniciativa'],
  'f_pb': ['Proficiency bonus', 'Bonificador de competencia'],
  'f_passive': ['Passive Perception', 'Percepción pasiva'],
  // Genérico
  'identity': ['Character', 'Personaje'],
  'abilities': ['Abilities', 'Atributos'],
  'saves': ['Saving Throws', 'Tiradas de salvación'],
  'skills': ['Skills', 'Habilidades'],
  'score': ['Score', 'Valor'],
  'manual': ['Manual', 'Manual'],
  'manual_mod': ['Manual modifier', 'Modificador manual'],
  'manual_bonus': ['Manual bonus', 'Bonificador manual'],
  'auto_hint': ['empty = automatic', 'vacío = automático'],
  'proficiency': ['Proficiency', 'Competencia'],
  'prof_none': ['Not proficient', 'Sin competencia'],
  'expertise': ['Expertise', 'Pericia'],
  'hist_from': ['From', 'Desde'],
  'hist_to': ['To', 'Hasta'],
  'hist_clear_filter': ['Clear filter', 'Quitar filtro'],
  'hist_none_filtered': ['No changes in this range.', 'No hay cambios en este rango.'],
  'proficiency_lvl': ['Proficiency (0 none, 1 prof., 2 expertise)', 'Competencia (0 ninguna, 1 competente, 2 pericia)'],
  'save': ['Save', 'Guardar'],
  'cancel': ['Cancel', 'Cancelar'],
  'delete': ['Delete', 'Eliminar'],
  'add': ['Add', 'Añadir'],
  'edit': ['Edit', 'Editar'],
  'ok': ['OK', 'Aceptar'],
  'reason_title': ['Reason for the change', 'Razón del cambio'],
  'reason': ['Reason', 'Razón'],
  'reason_hint': ['Optional. It is saved in the history.', 'Opcional. Se guarda en el historial.'],
  'creating_title': ['Sheet in creation', 'Hoja en creación'],
  'creating_d': [
    'Changes do not ask for a reason while you build the sheet. Tap "Finish creation" when the character is ready.',
    'Los cambios no piden razón mientras armas la hoja. Pulsa "Terminar creación" cuando el personaje esté listo.'
  ],
  'finish_creation': ['Finish creation', 'Terminar creación'],
  'undo': ['Undo', 'Deshacer'],
  'undo_reason': ['Undone from history', 'Deshecho desde el historial'],
  'added': ['Added', 'Añadido'],
  'removed': ['Removed', 'Eliminado'],
  'edited': ['Edited', 'Editado'],
  'item': ['Item', 'Objeto'],
  'feature': ['Feature', 'Rasgo'],
  'attack': ['Attack', 'Ataque'],
  'attacks': ['Attacks', 'Ataques'],
  'damage': ['Damage', 'Daño'],
  'nat20': ['Natural 20!', '¡20 natural!'],
  'nat1': ['Natural 1', '1 natural'],
  'nat20_damage': ['Natural 20 damage', 'Daño con 20 natural'],
  'roll': ['Roll', 'Tirar'],
  'reroll': ['Reroll', 'Repetir tirada'],
  'reroll_all': ['Reroll all', 'Repetir todas'],
  'apply': ['Apply', 'Aplicar'],
  'roll_abilities': ['Roll abilities', 'Tirar atributos'],
  'roll_abilities_d': [
    'Roll 6 values, tap one to reroll it and assign each to an ability. Only the scores change; manual modifiers stay.',
    'Tira 6 valores, toca uno para repetirlo y asigna cada uno a un atributo. Solo cambian las puntuaciones; los modificadores manuales se mantienen.'
  ],
  'formula': ['Formula', 'Fórmula'],
  'formula_hint': ['e.g. 2d6+3 or 1d8+STR', 'ej. 2d6+3 o 1d8+FUE'],
  'ac_formula_hint': ['e.g. 16 + STR', 'ej. 16 + FUE'],
  'build_formula': ['Build with blocks', 'Construir con bloques'],
  'fb_hint': [
    'Add blocks. Tap a block to switch + / −; the x removes it. It is saved as text, so you can still write it by hand.',
    'Añade bloques. Toca un bloque para cambiar + / −; la x lo quita. Se guarda como texto, así que también puedes escribirlo a mano.'
  ],
  'fb_unreadable': [
    'The current formula has text that cannot be shown as blocks. Applying replaces it:',
    'La fórmula actual tiene texto que no se puede mostrar en bloques. Al aplicar se sustituye:'
  ],
  'fb_dice': ['Dice', 'Dados'],
  'fb_ability': ['Ability modifier', 'Modificador de atributo'],
  'fb_prof': ['Proficiency', 'Competencia'],
  'fb_number': ['Number', 'Número'],
  'fb_max': ['max.', 'máx.'],
  'fb_max_field': ['Maximum (optional)', 'Máximo (opcional)'],
  'fb_max_hint': [
    'e.g. medium armor: Dex modifier max 2',
    'ej. armadura intermedia: modificador de Destreza máx. 2'
  ],
  'fb_result': ['Result with this character', 'Resultado con este personaje'],
  'item_ac_formula': ['Armor class (AC)', 'Clase de armadura (CA)'],
  'item_ac_hint': [
    'Counts for the AC if the character has no AC formula. 10 or more = armor (the best one counts); less = bonus that adds (shield 2).',
    'Cuenta para la CA si el personaje no tiene fórmula de CA. 10 o más = armadura (cuenta la mejor); menos = extra que se suma (escudo 2).'
  ],
  'ac_from_armor': ['from armor', 'por armadura'],
  'item_suggest_get': ['Download wikidot suggestions', 'Descargar sugerencias de wikidot'],
  'item_suggest_hint': [
    'Type in English for wikidot suggestions (weapons, armor, magic items). Picking one only fills empty fields.',
    'Escribe en inglés para ver sugerencias de wikidot (armas, armaduras, objetos mágicos). Al elegir una solo se rellenan los campos vacíos.'
  ],
  'invalid_formula': ['Invalid formula', 'Fórmula no válida'],
  'advantage': ['Advantage', 'Ventaja'],
  'disadvantage': ['Disadvantage', 'Desventaja'],
  'normal': ['Normal', 'Normal'],
  'dice_log': ['Roll log', 'Historial de tiradas'],
  'clear': ['Clear', 'Borrar'],
  'no_history': ['No changes recorded yet.', 'Aún no hay cambios registrados.'],
  'no_rolls': ['No rolls yet.', 'Aún no hay tiradas.'],
  'no_weapons': ['Add a weapon to see its attacks here.', 'Añade un arma para ver sus ataques aquí.'],
  'no_items': ['No items yet.', 'Aún no hay objetos.'],
  'no_features': ['No features yet.', 'Aún no hay rasgos.'],
  'count': ['Dice', 'Dados'],
  'modifier': ['Modifier', 'Modificador'],
  'custom_formula': ['Custom formula', 'Fórmula personalizada'],
  'current': ['Current', 'Actual'],
  'temp': ['Temp', 'Temp'],
  'hp_note': ['Tap the numbers to edit max HP and hit dice.', 'Toca los números para editar PV máximos y dados de golpe.'],
  // Ajustes
  'settings': ['Settings', 'Ajustes'],
  'language': ['Language', 'Idioma'],
  'palette': ['Light mode colors', 'Colores del modo claro'],
  'palette_d': ['Dark mode keeps its colors.', 'El modo oscuro mantiene sus colores.'],
  'pal_classic': ['Classic', 'Clásico'],
  'pal_parchment': ['Parchment', 'Pergamino'],
  'pal_forest': ['Forest', 'Bosque'],
  'pal_sea': ['Sea', 'Mar'],
  'pal_arcane': ['Arcane', 'Arcano'],
  'pal_ash': ['Ash', 'Ceniza'],
  'lang_en': ['English', 'Inglés'],
  'lang_es': ['Spanish', 'Español'],
  'lang_mixed': ['Mixed', 'Mixto'],
  'lang_mixed_d': ['Titles in English, descriptions in Spanish.', 'Títulos en inglés, descripciones en español.'],
  'lang_en_d': ['Everything in English.', 'Todo en inglés.'],
  'lang_es_d': ['Everything in Spanish.', 'Todo en español.'],
  'log_hp': ['Log HP changes', 'Registrar cambios de PV'],
  'log_hp_d': ['Also record HP and temp HP changes in the history.', 'Registra también los cambios de PV y PV temporales en el historial.'],
  'haptics': ['Vibration on rolls', 'Vibración al tirar'],
  'export': ['Share character file', 'Compartir archivo del personaje'],
  'export_d': ['Sends a .json file you can import on another phone.', 'Envía un archivo .json que se puede importar en otro móvil.'],
  'import': ['Import from file', 'Importar desde archivo'],
  'copy_json': ['Copy as text', 'Copiar como texto'],
  'paste_json': ['Import from pasted text', 'Importar desde texto pegado'],
  'import_confirm': ['Replace the current character?', '¿Reemplazar el personaje actual?'],
  'import_confirm_d': ['The current sheet and its history will be overwritten.', 'Se sobrescribirán la hoja actual y su historial.'],
  'import_ok': ['Character imported', 'Personaje importado'],
  'import_fail': ['Invalid file', 'Archivo no válido'],
  'copied': ['Copied', 'Copiado'],
  'paste_here': ['Paste the character JSON here', 'Pega aquí el JSON del personaje'],
  // Objetos
  'item_new': ['New item', 'Nuevo objeto'],
  'item_edit': ['Edit item', 'Editar objeto'],
  'kind': ['Type', 'Tipo'],
  'k_weapon': ['Weapon', 'Arma'],
  'k_armor': ['Armor', 'Armadura'],
  'k_gear': ['Gear', 'Equipo'],
  'k_magic': ['Magic item', 'Objeto mágico'],
  'k_other': ['Other', 'Otro'],
  'quantity': ['Quantity', 'Cantidad'],
  'description': ['Description', 'Descripción'],
  'damage_formula': ['Damage formula', 'Fórmula de daño'],
  'attack_formula': ['Attack formula', 'Fórmula de ataque'],
  'attack_hint': ['e.g. CHA + PROF', 'ej. CAR + COMP'],
  'nat20_field': ['Fixed damage on natural 20 (optional)', 'Daño fijo con 20 natural (opcional)'],
  'special_notes': ['Special rules', 'Reglas especiales'],
  'equipped': ['Equipped', 'Equipado'],
  'features': ['Features', 'Rasgos'],
  'items': ['Items', 'Objetos'],
  'name_required': ['Name is required', 'El nombre es obligatorio'],
  // Tiradas y modo edición
  'edit_mode': ['Edit mode', 'Modo edición'],
  'edit_mode_on': ['Edit mode: tap a value to change it.', 'Modo edición: toca un valor para cambiarlo.'],
  'edit_mode_exit': ['Done', 'Listo'],
  'roll_hint': [
    'Tap a value with 🎲 to roll a d20. To change values, tap ✏️ in the top bar.',
    'Toca un valor con 🎲 para tirar un d20. Para cambiar valores, toca ✏️ en la barra de arriba.'
  ],
  'close': ['Close', 'Cerrar'],
  'roll_again': ['Roll again', 'Tirar otra vez'],
  'rolled': ['Rolled', 'Tirada'],
  'animations': ['Dice roll animation', 'Animación de dados'],
  'animations_d': ['The die spins before showing the result.', 'El dado gira antes de mostrar el resultado.'],
  'quick_rolls': ['Quick rolls', 'Tiradas rápidas'],
  'free_dice': ['Free dice', 'Dados libres'],
  'save_short': ['save', 'salv.'],
  'attacks_in_combat': [
    'Weapon and spell attacks are on the Combat tab.',
    'Los ataques de armas y hechizos están en la pestaña Combate.'
  ],
  'mode_hint': [
    'Advantage or disadvantage applies to every d20 roll on this tab.',
    'La ventaja o desventaja se aplica a todas las tiradas de d20 de esta pestaña.'
  ],
  'add_weapon': ['Add weapon', 'Añadir arma'],
  'weapon_new': ['New weapon', 'Nueva arma'],
  'tap_to_edit': ['Tap to edit. Rolls are in the Dice tab.', 'Toca para editar. Las tiradas están en la pestaña Dados.'],
  'migr_weapons': [
    'Correction: weapons attack with Strength and add it to damage.',
    'Corrección: las armas atacan con Fuerza y la suman al daño.'
  ],
  // Creador paso a paso
  'creator': ['Step-by-step creator', 'Creador paso a paso'],
  'creator_d': [
    'Builds the sheet with wikidot data. Each step proposes changes: only the checked ones are applied. You can skip any step and fill it in by hand.',
    'Arma la hoja con datos de wikidot. Cada paso propone cambios: solo se aplican los marcados. Puedes saltar cualquier paso y rellenarlo a mano.'
  ],
  'creator_new_d': [
    'Race, class, abilities, background, equipment and HP with wikidot data.',
    'Raza, clase, atributos, trasfondo, equipo y PV con datos de wikidot.'
  ],
  'cr_step': ['Step %n of %t', 'Paso %n de %t'],
  'cr_race': ['Race', 'Raza'],
  'cr_class': ['Class and level', 'Clase y nivel'],
  'cr_abilities': ['Abilities', 'Atributos'],
  'cr_background': ['Background', 'Trasfondo'],
  'cr_skills': ['Skills', 'Habilidades'],
  'cr_choices': ['Class choices', 'Elecciones de clase'],
  'cr_spells': ['Spells', 'Hechizos'],
  'cr_equipment': ['Starting equipment', 'Equipo inicial'],
  'cr_hp': ['Hit points', 'Puntos de golpe'],
  'cr_summary': ['Summary', 'Resumen'],
  'cr_pick_race': ['Choose race', 'Elegir raza'],
  'cr_pick_class': ['Choose class', 'Elegir clase'],
  'cr_pick_background': ['Choose background', 'Elegir trasfondo'],
  'cr_version': ['Version', 'Versión'],
  'cr_asi_note': [
    'Ability increases are added in the Abilities step.',
    'Los aumentos de atributos se suman en el paso de Atributos.'
  ],
  'cr_proposals': ['What it adds', 'Qué añade'],
  'cr_proposals_d': [
    'Only the checked ones are applied. Values that would replace something already written start unchecked.',
    'Solo se aplica lo marcado. Lo que sustituiría algo ya escrito sale sin marcar.'
  ],
  'cr_before': ['Now on the sheet: %s', 'Ahora en la hoja: %s'],
  'cr_already': ['Already on the sheet', 'Ya está en la hoja'],
  'cr_apply_next': ['Apply and continue', 'Aplicar y seguir'],
  'cr_skip': ['Skip', 'Saltar'],
  'cr_back': ['Back', 'Atrás'],
  'cr_no_data': [
    'Nothing to propose here yet. Choose the earlier steps or fill it in by hand.',
    'Aún no hay nada que proponer. Elige los pasos anteriores o rellénalo a mano.'
  ],
  'cr_subclass_at': ['Subclass (level %n)', 'Subclase (nivel %n)'],
  'cr_subclass_later': [
    'Your level is lower: you can leave it for later.',
    'Tu nivel es menor: puedes dejarla para más adelante.'
  ],
  'cr_no_subclass': ['No subclass', 'Sin subclase'],
  'cr_abilities_d': [
    'Write or roll the base scores. The race increases are added if checked.',
    'Escribe o tira las puntuaciones base. Los aumentos de raza se suman si están marcados.'
  ],
  'cr_abilities_manual': [
    'Increases "of your choice" are not added: write them in the base. Manual modifiers are not changed.',
    'Los aumentos "a elegir" no se suman solos: escríbelos en la base. Los modificadores manuales no se tocan.'
  ],
  'cr_base': ['Base', 'Base'],
  'cr_race_bonus': ['Race', 'Raza'],
  'cr_total': ['Total', 'Total'],
  'cr_bg_skills_later': ['You choose them in the Skills step.', 'Se eligen en el paso de Habilidades.'],
  'cr_skills_d': [
    'Check the skills you choose. The counter is only a guide.',
    'Marca las habilidades que eliges. El contador es solo una guía.'
  ],
  'cr_choose_n': ['choose %n', 'elige %n'],
  'cr_class_skills': ['Class', 'Clase'],
  'cr_bg_skills': ['Background', 'Trasfondo'],
  'cr_choices_d': [
    'Choose your class options here or later on the Sheet. Long-press a card and drag it to a slot.',
    'Elige las opciones de tu clase aquí o más tarde en la Hoja. Mantén pulsada una carta y arrástrala a un hueco.'
  ],
  'cr_spells_d': [
    'Add spells from the catalog (it opens filtered by your class). Spell slots are calculated automatically.',
    'Añade hechizos desde el catálogo (se abre filtrado por tu clase). Los espacios se calculan solos.'
  ],
  'cr_open_catalog': ['Open catalog', 'Abrir catálogo'],
  'cr_spell_count': ['Spells on the sheet: %n', 'Hechizos en la hoja: %n'],
  'cr_equipment_d': [
    'Choose one option of each line. Everything is added as items you can edit.',
    'Elige una opción de cada línea. Todo se añade como objetos que puedes editar.'
  ],
  'cr_class_eq': ['Class equipment', 'Equipo de la clase'],
  'cr_bg_eq': ['Background equipment', 'Equipo del trasfondo'],
  'cr_none': ['None', 'Ninguno'],
  'cr_items_get': ['Download weapon and armor data', 'Descargar datos de armas y armaduras'],
  'cr_items_d': [
    'With the wikidot list, weapons and armor get their damage and AC.',
    'Con la lista de wikidot, las armas y armaduras llevan su daño y CA.'
  ],
  'cr_hp_average': ['Average', 'Media'],
  'cr_hp_d': [
    'Level 1: full hit die. Each other level: average or roll, plus the Constitution modifier (%s).',
    'Nivel 1: dado de golpe entero. Cada nivel más: media o tirada, más el modificador de Constitución (%s).'
  ],
  'cr_hp_need_class': [
    'Choose a class first, or write the max HP by hand.',
    'Elige antes una clase, o escribe los PV máximos a mano.'
  ],
  'cr_rolls': ['Rolls: %s', 'Tiradas: %s'],
  'cr_summary_d': [
    'Check the sheet. Everything can still be edited on each tab.',
    'Revisa la hoja. Todo se puede seguir editando en cada pestaña.'
  ],
  // Guía
  'guide': ['Guide', 'Guía'],
  'guide_open_d': ['What each part of the app does, by section.', 'Qué hace cada parte de la app, por secciones.'],
  'guide_skip': ['Skip', 'Saltar'],
  'guide_next': ['Next', 'Siguiente'],
  'guide_start': ['Start', 'Empezar'],
  'guide_welcome': ['Welcome', 'Bienvenida'],
  'guide_welcome_d': [
    'DND Sheet Helper is a living character sheet for D&D 5e (2014). Everything can be written by hand: the app calculates values for you, but any value can be overwritten if your DM rules otherwise.\n\nSwipe to see what each part does. You can read this guide again any time in Settings > Guide.',
    'DND Sheet Helper es una hoja de personaje viva para D&D 5e (2014). Todo se puede escribir a mano: la app calcula los valores por ti, pero cualquiera se puede sobrescribir si tu DM decide otra cosa.\n\nDesliza para ver qué hace cada parte. Puedes volver a leer esta guía cuando quieras en Ajustes > Guía.'
  ],
  'guide_characters': ['Characters', 'Personajes'],
  'guide_characters_d': [
    'You can keep several characters. Tap the name at the top (or the people icon) to switch, create or delete one.\n\nA new character can start from the step-by-step creator, a blank sheet, or a file another player shared with you. To share yours, use Settings > Share character file.',
    'Puedes tener varios personajes. Toca el nombre de arriba (o el icono de personas) para cambiar, crear o borrar uno.\n\nUn personaje nuevo puede empezar con el creador paso a paso, con una hoja en blanco o con un archivo que te pasó otro jugador. Para compartir el tuyo, usa Ajustes > Compartir archivo del personaje.'
  ],
  'guide_creator': ['Step-by-step creator', 'Creador paso a paso'],
  'guide_creator_d': [
    'The creator guides you through race, class and level, abilities, background, skills, class choices, spells, starting equipment and hit points, with data from wikidot.\n\nEach step shows what it would add, with a checkbox. Only what you check is applied, and anything that would replace something you already wrote starts unchecked. You can skip any step.\n\nWhile the sheet is "in creation", changes do not ask for a reason. Tap "Finish creation" when the character is ready.',
    'El creador te guía por raza, clase y nivel, atributos, trasfondo, habilidades, elecciones de clase, hechizos, equipo inicial y puntos de golpe, con datos de wikidot.\n\nCada paso muestra lo que añadiría, con una casilla. Solo se aplica lo que marcas, y lo que sustituiría algo que ya escribiste sale sin marcar. Puedes saltar cualquier paso.\n\nMientras la hoja está "en creación", los cambios no piden razón. Pulsa "Terminar creación" cuando el personaje esté listo.'
  ],
  'guide_levelup': ['Level up', 'Subir de nivel'],
  'guide_levelup_d': [
    'When your character gains a level, tap "Level up" on the Sheet (on the name card).\n\nChoose average or roll for the hit points (plus Constitution); you can also write the number. Then check what to apply: level, hit dice, new class and subclass features, the subclass if it is time to choose it, and cantrips and spells known. Anything you wrote by hand starts unchecked.\n\nEvery change goes to the history with the same reason. At the end you can choose your new class options (invocations, feats...) as cards.',
    'Cuando tu personaje sube de nivel, toca "Subir de nivel" en la Hoja (en la tarjeta del nombre).\n\nElige media o tirada para los puntos de golpe (más la Constitución); también puedes escribir el número. Después marca lo que se aplica: nivel, dados de golpe, rasgos nuevos de la clase y la subclase, la subclase si toca elegirla, y trucos y hechizos conocidos. Lo que escribiste a mano sale sin marcar.\n\nCada cambio va al historial con la misma razón. Al final puedes elegir tus nuevas opciones de clase (invocaciones, dotes...) como cartas.'
  ],
  'guide_sheet': ['Sheet', 'Hoja'],
  'guide_sheet_d': [
    'Identity, abilities, saving throws and skills. Tap anything to edit it. Each ability and skill has a manual value that replaces the calculation.\n\nTap the circle of a skill to cycle none → proficient → expertise.\n\nClass choices (invocations, pact, maneuvers, feats...) are cards: long-press a card and drag it to a slot.\n\nAt the bottom there is a free notebook for your lore and notes.',
    'Identidad, atributos, salvaciones y habilidades. Toca cualquier cosa para editarla. Cada atributo y habilidad tiene un valor manual que sustituye al cálculo.\n\nToca el círculo de una habilidad para pasar de ninguna → competente → pericia.\n\nLas elecciones de clase (invocaciones, pacto, maniobras, dotes...) son cartas: mantén pulsada una carta y arrástrala a un hueco.\n\nAbajo tienes una libreta libre para tu historia y tus notas.'
  ],
  'guide_combat': ['Combat', 'Combate'],
  'guide_combat_d': [
    'Everything you need in a fight: AC, initiative, hit points, speed and the spell slots you have left.\n\nEach weapon has its attack and damage buttons; each prepared spell, its attack and damage rolls, scaled to the slot you use. Choose advantage or disadvantage at the top.\n\n"Long rest" recovers the spell slots.',
    'Todo lo que necesitas para pelear: CA, iniciativa, puntos de golpe, velocidad y los espacios de conjuro que te quedan.\n\nCada arma tiene sus botones de ataque y daño; cada hechizo preparado, sus tiradas de ataque y daño, escaladas al espacio que usas. Elige ventaja o desventaja arriba.\n\n"Descanso largo" recupera los espacios.'
  ],
  'guide_spells': ['Spells', 'Hechizos'],
  'guide_spells_d': [
    'Your spells as cards. Long-press a spell from the grimoire and drag it to a slot to prepare it; drop it on another card to swap them. Tap a card to see it big.\n\nTap the slot circles to spend or recover them. "Edit slots" lets you set them by hand or leave them automatic for your class.\n\nThe + button opens the catalog: the SRD comes with the app and wikidot spells are downloaded when you need them.',
    'Tus hechizos como cartas. Mantén pulsado un hechizo del grimorio y arrástralo a un hueco para prepararlo; suéltalo sobre otra carta para intercambiarlas. Toca una carta para verla en grande.\n\nToca los círculos de espacios para gastarlos o recuperarlos. "Editar espacios" deja ponerlos a mano o en automático según tu clase.\n\nEl botón + abre el catálogo: el SRD viene con la app y los hechizos de wikidot se bajan cuando los necesitas.'
  ],
  'guide_gear': ['Gear', 'Equipo'],
  'guide_gear_d': [
    'Your items. Weapons appear in Combat with their attacks, and armor counts for your AC.\n\nWhile you type a name in English, wikidot suggestions appear; picking one only fills empty fields.\n\nThe wrench button builds formulas with blocks (dice, ability, proficiency, numbers), but you can always write them by hand, like 1d6 + STR.',
    'Tus objetos. Las armas salen en Combate con sus ataques y las armaduras cuentan para tu CA.\n\nAl escribir un nombre en inglés salen sugerencias de wikidot; al elegir una solo se rellenan los campos vacíos.\n\nEl botón de la llave arma fórmulas con bloques (dados, atributo, competencia, números), pero siempre puedes escribirlas a mano, como 1d6 + FUE.'
  ],
  'guide_dice': ['Dice', 'Dados'],
  'guide_dice_d': [
    'Quick rolls for initiative, abilities, saving throws and skills, plus free dice (d4 to d100) with quantity, modifier or a written formula.\n\nThe result appears with an animated die; you can turn the animation off in Settings. All rolls are kept in the roll log.',
    'Tiradas rápidas de iniciativa, atributos, salvaciones y habilidades, y dados libres (d4 a d100) con cantidad, modificador o una fórmula escrita.\n\nEl resultado sale con un dado animado; puedes apagar la animación en Ajustes. Todas las tiradas quedan en el historial de tiradas.'
  ],
  'guide_history': ['History', 'Historial'],
  'guide_history_d': [
    'Important changes (level, abilities, items, features, choices) are saved with the reason you gave. You can filter by date and undo any change.\n\nHit point changes are not saved unless you turn it on in Settings.',
    'Los cambios importantes (nivel, atributos, objetos, rasgos, elecciones) se guardan con la razón que diste. Puedes filtrar por fecha y deshacer cualquier cambio.\n\nLos cambios de PV no se guardan salvo que lo actives en Ajustes.'
  ],
  'guide_wikidot': ['wikidot and translation', 'wikidot y traducción'],
  'guide_wikidot_d': [
    'Classes, races, backgrounds, spells and items come from dnd5e.wikidot.com. The app downloads each page the first time you need it and keeps it on the phone, so you need a connection only that first time.\n\nIn Spanish, SRD spells come already translated. Other spells are translated on the phone with Google ML Kit, and you can correct any translation by editing the spell. Rules are always read from the English text.',
    'Las clases, razas, trasfondos, hechizos y objetos vienen de dnd5e.wikidot.com. La app baja cada página la primera vez que la necesitas y la guarda en el móvil, así que solo necesitas conexión esa primera vez.\n\nEn español, los hechizos del SRD vienen ya traducidos. Los demás se traducen en el móvil con Google ML Kit, y puedes corregir cualquier traducción editando el hechizo. Las reglas siempre se leen del texto en inglés.'
  ],
  'guide_settings': ['Settings', 'Ajustes'],
  'guide_settings_d': [
    'Language (English, Spanish or mixed: titles in English, descriptions in Spanish), light mode colors, dice animation and vibration, sharing and importing characters, downloading all wikidot spells at once, and this guide.',
    'Idioma (inglés, español o mixto: títulos en inglés y descripciones en español), colores del modo claro, animación y vibración de los dados, compartir e importar personajes, bajar de una vez todos los hechizos de wikidot y esta guía.'
  ],
  // Subir de nivel
  'level_up': ['Level up', 'Subir de nivel'],
  'lu_from_to': ['Level %a → %b', 'Nivel %a → %b'],
  'lu_download': ['Download the class from wikidot', 'Bajar la clase de wikidot'],
  'lu_need_data': [
    'To see the new features, subclass and choices. Without it, only the level, hit dice and HP change.',
    'Para ver los rasgos nuevos, la subclase y las elecciones. Sin ella, solo cambian el nivel, los dados de golpe y los PV.'
  ],
  'lu_hp_d': [
    'Average or roll of the hit die (d%d), plus the Constitution modifier (%s). Minimum 1.',
    'Media o tirada del dado de golpe (d%d), más el modificador de Constitución (%s). Mínimo 1.'
  ],
  'lu_hp_manual': [
    'The hit die is unknown: write the HP you gain by hand.',
    'No se sabe el dado de golpe: escribe a mano los PV que ganas.'
  ],
  'lu_hp_gain': ['HP gained', 'PV ganados'],
  'lu_hp_total': ['Max HP: %a → %b (current HP goes up the same)', 'PV máximos: %a → %b (los PV actuales suben lo mismo)'],
  'lu_pb': ['Proficiency bonus: %a → %b', 'Bonificador de competencia: %a → %b'],
  'lu_pb_manual': [
    'The proficiency bonus is written by hand (%s): it does not change.',
    'El bonificador de competencia está escrito a mano (%s): no cambia.'
  ],
  'lu_proposals_d': [
    'Only the checked ones are applied. What was written by hand (slots, hit dice...) starts unchecked.',
    'Solo se aplica lo marcado. Lo que estaba escrito a mano (espacios, dados de golpe...) sale sin marcar.'
  ],
  'lu_no_features': ['No new features at this level.', 'No hay rasgos nuevos en este nivel.'],
  'lu_reason_default': ['Level up to %n', 'Subida a nivel %n'],
  'lu_applied': ['Now at level %n', 'Ahora en nivel %n'],
  'lu_new_choices': ['New class choices', 'Elecciones de clase nuevas'],
  'lu_no_choices': ['No new class choices at this level.', 'No hay elecciones de clase nuevas en este nivel.'],
  'lu_done': ['Done', 'Listo'],
  'lu_slots': ['Spell slots, level', 'Espacios de nivel'],
  'f_castAbility': ['Casting ability', 'Característica de lanzamiento'],
  'f_cantripSlots': ['Cantrip slots', 'Huecos de trucos'],
  'f_preparedSlots': ['Spell slots (cards)', 'Huecos de hechizos'],
  // Multiclase
  'classes': ['Classes', 'Clases'],
  'add_class': ['Add class', 'Añadir clase'],
  'remove_class_q': ['Remove the class %s?', '¿Quitar la clase %s?'],
  'f_class_level': ['Class level', 'Nivel de clase'],
  'f_char_level': ['Character level', 'Nivel del personaje'],
  'class_n': ['Class %n', 'Clase %n'],
  'f_pactSlots': ['Pact slots', 'Espacios de pacto'],
  'f_pactLevel': ['Pact slot level', 'Nivel de los espacios de pacto'],
  'pact': ['Pact', 'Pacto'],
  'spell_class': ['Class', 'Clase'],
  'lu_which_class': ['Class that levels up', 'Clase que sube'],
  'lu_new_class': ['New class', 'Clase nueva'],
  'lu_mc_profs': ['Multiclass proficiencies', 'Competencias de multiclase'],
  'lu_mc_need': ['Write the class name.', 'Escribe el nombre de la clase.'],
  'lu_class_from_to': ['%c: level %a → %b', '%c: nivel %a → %b'],
  'lu_reason_class': ['%c level %n', '%c nivel %n'],
};
