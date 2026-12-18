" autoload/vk/fighters.vim - Complete MK I & MK II Puzzle Fighter chibi roster (14 fighters),
" distinct chibi heads, custom color palettes, projectiles, and signature Fatalities.
" Semantic pixel codes:
"   '.' = transparent
"   'C' = fighter primary color (outfit / headband / ninja hood / armor)
"   'D' = dark suit / outline / hair / shades
"   'S' = skin / face / hands
"   'E' = glowing eyes / steel highlight / white skull
"   'X' = elemental / weapon VFX primary color
"   'Y' = bright VFX core / glint

if exists('g:loaded_vk_fighters')
  finish
endif
let g:loaded_vk_fighters = 1

let s:roster_order = [
      \ 'subzero', 'scorpion', 'liukang', 'raiden', 'johnnycage', 'sonya', 'kano',
      \ 'kunglao', 'kitana', 'mileena', 'jax', 'baraka', 'reptile', 'shangtsung',
      \ ]

" Complete MK I (7) + MK II (7) playable roster
let s:fighters = {
      \ 'subzero': {
      \   'id': 'subzero', 'game': 'MK1', 'name': 'SUB-ZERO', 'title': 'Lin Kuei Cryomancer',
      \   'head': 'ninja',
      \   'palette': [39, '#00afff', 51, '#00ffff', 231, '#e8ffff'],
      \   'vfx_s1': 'ice_ball', 'vfx_s2': 'blizzard', 'vfx_super': 'blizzard',
      \   'moves': {'punch': 'Frost Jab', 'kick': 'Ice Snap Kick', 'combo': 'Glacier Uppercut',
      \     'special_1': 'ICE BALL!', 'special_2': 'ICE SLIDE!', 'super': 'DEEP FREEZE BLIZZARD!', 'block': 'Ice Guard'},
      \   'fatality': {
      \     'name': 'ABSOLUTE ZERO SHATTER!',
      \     'act1_pose': 'super', 'act1_victim': 'frozen', 'act1_vfx': 'ice_beam', 'act1_msg': 'SUB-ZERO: ABSOLUTE ZERO FREEZE!',
      \     'act2_pose': 'combo', 'act2_victim': 'frozen', 'act2_vfx': '', 'act2_msg': 'SUB-ZERO SHATTERS THE ICE BLOCK!',
      \     'act3_victim': 'shatter', 'victim_tint': 'ICE',
      \   },
      \ },
      \ 'scorpion': {
      \   'id': 'scorpion', 'game': 'MK1', 'name': 'SCORPION', 'title': 'Shirai Ryu Spectre',
      \   'head': 'ninja',
      \   'palette': [220, '#ffd700', 202, '#ff5500', 226, '#ffff55'],
      \   'vfx_s1': 'spear', 'vfx_s2': 'hellfire', 'vfx_super': 'hellfire',
      \   'moves': {'punch': 'Shadow Jab', 'kick': 'Wraith Kick', 'combo': 'Nether Uppercut',
      \     'special_1': 'GET OVER HERE!', 'special_2': 'HELLFIRE PILLAR!', 'super': 'TOASTY! INFERNO!', 'block': 'Demon Guard'},
      \   'fatality': {
      \     'name': 'TOASTY! HELLFIRE!',
      \     'act1_pose': 'skull_unmask', 'act1_victim': 'dizzy', 'act1_vfx': '', 'act1_msg': 'SCORPION UNMASKS HIS FLAMING SKULL!',
      \     'act2_pose': 'skull_unmask', 'act2_victim': 'hit', 'act2_vfx': 'fire_stream', 'act2_msg': 'SCORPION: TOASTY! HELLFIRE BREATH!',
      \     'act3_victim': 'burned', 'victim_tint': '',
      \   },
      \ },
      \ 'liukang': {
      \   'id': 'liukang', 'game': 'MK1', 'name': 'LIU KANG', 'title': 'Shaolin Champion',
      \   'head': 'shaolin',
      \   'palette': [196, '#ff2a2a', 208, '#ff8700', 226, '#ffff55'],
      \   'vfx_s1': 'fireball', 'vfx_s2': 'fire_stream', 'vfx_super': 'fire_stream',
      \   'moves': {'punch': 'Shaolin Palm', 'kick': 'Flying Kick', 'combo': 'Dragon Combo',
      \     'special_1': 'DRAGON FIREBALL!', 'special_2': 'BICYCLE KICK!', 'super': 'DRAGON FLAME RUSH!', 'block': 'Shaolin Guard'},
      \   'fatality': {
      \     'name': 'DRAGON FIRE ANNIHILATION!',
      \     'act1_pose': 'super', 'act1_victim': 'dizzy', 'act1_vfx': 'hellfire', 'act1_msg': 'LIU KANG SUMMONS THE DRAGON SPIRIT!',
      \     'act2_pose': 'special_1', 'act2_victim': 'hit', 'act2_vfx': 'fire_stream', 'act2_msg': 'LIU KANG: BLAZING DRAGON BLAST!',
      \     'act3_victim': 'burned', 'victim_tint': '',
      \   },
      \ },
      \ 'raiden': {
      \   'id': 'raiden', 'game': 'MK1', 'name': 'RAIDEN', 'title': 'God of Thunder',
      \   'head': 'conical_hat',
      \   'palette': [75, '#5fd7ff', 51, '#00ffff', 231, '#ffffff'],
      \   'vfx_s1': 'lightning', 'vfx_s2': 'lightning_beam', 'vfx_super': 'lightning_beam',
      \   'moves': {'punch': 'Spark Jab', 'kick': 'Thunder Kick', 'combo': 'Storm Uppercut',
      \     'special_1': 'LIGHTNING BOLT!', 'special_2': 'ELECTRIC FLY!', 'super': 'THUNDER GOD STORM!', 'block': 'Static Guard'},
      \   'fatality': {
      \     'name': 'HIGH VOLTAGE OVERLOAD!',
      \     'act1_pose': 'super', 'act1_victim': 'dizzy', 'act1_vfx': 'lightning', 'act1_msg': 'RAIDEN CHANNELS ELDER LIGHTNING!',
      \     'act2_pose': 'super', 'act2_victim': 'zapped', 'act2_vfx': 'lightning_beam', 'act2_msg': 'RAIDEN: ELECTROCUTION OVERLOAD!',
      \     'act3_victim': 'burned', 'victim_tint': '',
      \   },
      \ },
      \ 'johnnycage': {
      \   'id': 'johnnycage', 'game': 'MK1', 'name': 'J. CAGE', 'title': 'Action Movie Star',
      \   'head': 'shades',
      \   'palette': [46, '#00e676', 82, '#5fff00', 226, '#ffff87'],
      \   'vfx_s1': 'orb', 'vfx_s2': 'energy_beam', 'vfx_super': 'energy_beam',
      \   'moves': {'punch': 'Star Jab', 'kick': 'Hollywood Kick', 'combo': 'Split Punch',
      \     'special_1': 'GREEN FORCEBALL!', 'special_2': 'SHADOW KICK!', 'super': 'TRIPLE SHADOW UPPERCUT!', 'block': 'Stunt Guard'},
      \   'fatality': {
      \     'name': 'HOLLYWOOD MEGA UPPERCUT!',
      \     'act1_pose': 'special_1', 'act1_victim': 'dizzy', 'act1_vfx': 'orb', 'act1_msg': 'JOHNNY CAGE CHARGES SHADOW ENERGY!',
      \     'act2_pose': 'combo', 'act2_victim': 'hit', 'act2_vfx': 'spark', 'act2_msg': 'JOHNNY CAGE: LIGHTS, CAMERA, UPPERCUT!',
      \     'act3_victim': 'ko', 'victim_tint': '',
      \   },
      \ },
      \ 'sonya': {
      \   'id': 'sonya', 'game': 'MK1', 'name': 'SONYA', 'title': 'Special Forces',
      \   'head': 'ponytail',
      \   'palette': [118, '#87ff00', 205, '#ff5faf', 225, '#ffd7ff'],
      \   'vfx_s1': 'ring', 'vfx_s2': 'energy_beam', 'vfx_super': 'fire_stream',
      \   'moves': {'punch': 'Tactical Jab', 'kick': 'Square Wave Kick', 'combo': 'Leg Grab',
      \     'special_1': 'ENERGY RINGS!', 'special_2': 'BICYCLE KICK!', 'super': 'SPECIAL FORCES BLITZ!', 'block': 'Tactical Guard'},
      \   'fatality': {
      \     'name': 'KISS OF DEATH!',
      \     'act1_pose': 'special_1', 'act1_victim': 'dizzy', 'act1_vfx': 'ring', 'act1_msg': 'SONYA BLOWS THE KISS OF DEATH!',
      \     'act2_pose': 'super', 'act2_victim': 'hit', 'act2_vfx': 'fire_stream', 'act2_msg': 'SONYA: ENGULFING PLASMA KISS!',
      \     'act3_victim': 'burned', 'victim_tint': '',
      \   },
      \ },
      \ 'kano': {
      \   'id': 'kano', 'game': 'MK1', 'name': 'KANO', 'title': 'Black Dragon',
      \   'head': 'cyber_eye',
      \   'palette': [250, '#bcbcbc', 196, '#ff1744', 226, '#ffff87'],
      \   'vfx_s1': 'blade', 'vfx_s2': 'energy_beam', 'vfx_super': 'fire_stream',
      \   'moves': {'punch': 'Dirty Hook', 'kick': 'Merc Boot', 'combo': 'Choke Slam',
      \     'special_1': 'KNIFE THROW!', 'special_2': 'CANNONBALL!', 'super': 'CYBER LASER BARRAGE!', 'block': 'Steel Guard'},
      \   'fatality': {
      \     'name': 'CYBER EYE LASER!',
      \     'act1_pose': 'special_1', 'act1_victim': 'dizzy', 'act1_vfx': 'spark', 'act1_msg': 'KANO CHARGES HIS CYBERNETIC EYE!',
      \     'act2_pose': 'super', 'act2_victim': 'zapped', 'act2_vfx': 'fire_stream', 'act2_msg': 'KANO: FULL-POWER EYE LASER!',
      \     'act3_victim': 'burned', 'victim_tint': '',
      \   },
      \ },
      \ 'kunglao': {
      \   'id': 'kunglao', 'game': 'MK2', 'name': 'KUNG LAO', 'title': 'White Lotus Monk',
      \   'head': 'razor_hat',
      \   'palette': [33, '#0087ff', 252, '#d0d0d0', 231, '#ffffff'],
      \   'vfx_s1': 'razor_hat', 'vfx_s2': 'energy_beam', 'vfx_super': 'energy_beam',
      \   'moves': {'punch': 'Lotus Palm', 'kick': 'Dive Kick', 'combo': 'Whirlwind Spin',
      \     'special_1': 'RAZOR HAT THROW!', 'special_2': 'CYCLONE SPIN!', 'super': 'RAZOR HAT TEMPEST!', 'block': 'Hat Guard'},
      \   'fatality': {
      \     'name': 'RAZOR HAT SLICE!',
      \     'act1_pose': 'special_1', 'act1_victim': 'dizzy', 'act1_vfx': 'razor_hat', 'act1_msg': 'KUNG LAO SPINS HIS RAZOR-RIMMED HAT!',
      \     'act2_pose': 'combo', 'act2_victim': 'hit', 'act2_vfx': 'razor_hat', 'act2_msg': 'KUNG LAO: CLEAN RAZOR SLICE!',
      \     'act3_victim': 'ko', 'victim_tint': '',
      \   },
      \ },
      \ 'kitana': {
      \   'id': 'kitana', 'game': 'MK2', 'name': 'KITANA', 'title': 'Edenian Princess',
      \   'head': 'kunoichi',
      \   'palette': [27, '#005fff', 51, '#00ffff', 231, '#ffffff'],
      \   'vfx_s1': 'fan', 'vfx_s2': 'blizzard', 'vfx_super': 'blizzard',
      \   'moves': {'punch': 'Fan Slash', 'kick': 'Square Wave', 'combo': 'Royal Combo',
      \     'special_1': 'STEEL FAN THROW!', 'special_2': 'FAN LIFT!', 'super': 'EDENIAN TEMPEST!', 'block': 'Fan Guard'},
      \   'fatality': {
      \     'name': 'ROYAL FAN TEMPEST!',
      \     'act1_pose': 'special_1', 'act1_victim': 'dizzy', 'act1_vfx': 'fan', 'act1_msg': 'KITANA LAUNCHES TWIN STEEL FANS!',
      \     'act2_pose': 'super', 'act2_victim': 'hit', 'act2_vfx': 'blizzard', 'act2_msg': 'KITANA: CYCLONE FAN LIFT!',
      \     'act3_victim': 'shatter', 'victim_tint': 'ICE',
      \   },
      \ },
      \ 'mileena': {
      \   'id': 'mileena', 'game': 'MK2', 'name': 'MILEENA', 'title': 'Tarkatan Clone',
      \   'head': 'kunoichi',
      \   'palette': [201, '#ff00ff', 213, '#ff87ff', 231, '#ffffff'],
      \   'vfx_s1': 'blade', 'vfx_s2': 'energy_beam', 'vfx_super': 'energy_beam',
      \   'moves': {'punch': 'Sai Jab', 'kick': 'Teleport Drop', 'combo': 'Ball Roll',
      \     'special_1': 'SAI BLAST!', 'special_2': 'TELEPORT KICK!', 'super': 'TARKATAN FRENZY!', 'block': 'Sai Guard'},
      \   'fatality': {
      \     'name': 'TARKATAN SAI BARRAGE!',
      \     'act1_pose': 'skull_unmask', 'act1_victim': 'dizzy', 'act1_vfx': 'blade', 'act1_msg': 'MILEENA REVEALS HER TARKATAN FANGS!',
      \     'act2_pose': 'super', 'act2_victim': 'hit', 'act2_vfx': 'energy_beam', 'act2_msg': 'MILEENA: RAPID SAI VOLLEY!',
      \     'act3_victim': 'ko', 'victim_tint': '',
      \   },
      \ },
      \ 'jax': {
      \   'id': 'jax', 'game': 'MK2', 'name': 'JAX', 'title': 'Major Special Forces',
      \   'head': 'flattop',
      \   'palette': [141, '#af87ff', 214, '#ffaf00', 231, '#ffffff'],
      \   'vfx_s1': 'energy_beam', 'vfx_s2': 'hellfire', 'vfx_super': 'energy_beam',
      \   'moves': {'punch': 'Gotcha Grab', 'kick': 'Heavy Boot', 'combo': 'Bionic Backbreaker',
      \     'special_1': 'ENERGY WAVE!', 'special_2': 'GROUND POUND!', 'super': 'MEGA BIONIC SLAM!', 'block': 'Bionic Guard'},
      \   'fatality': {
      \     'name': 'TITAN GROUND SHATTER!',
      \     'act1_pose': 'super', 'act1_victim': 'dizzy', 'act1_vfx': 'spark', 'act1_msg': 'JAX OVERCHARGES BIONIC ARMS!',
      \     'act2_pose': 'special_2', 'act2_victim': 'hit', 'act2_vfx': 'energy_beam', 'act2_msg': 'JAX: SEISMIC GROUND POUND!',
      \     'act3_victim': 'ko', 'victim_tint': '',
      \   },
      \ },
      \ 'baraka': {
      \   'id': 'baraka', 'game': 'MK2', 'name': 'BARAKA', 'title': 'Tarkatan General',
      \   'head': 'tarkatan',
      \   'palette': [160, '#d70000', 252, '#e4e4e4', 231, '#ffffff'],
      \   'vfx_s1': 'blade', 'vfx_s2': 'energy_beam', 'vfx_super': 'energy_beam',
      \   'moves': {'punch': 'Blade Slash', 'kick': 'Tarkatan Kick', 'combo': 'Blade Fury',
      \     'special_1': 'BLADE SPARK!', 'special_2': 'CHOP CHOP BLADES!', 'super': 'TARKATAN IMPALE!', 'block': 'Blade Cross'},
      \   'fatality': {
      \     'name': 'CHOP CHOP DECIMATION!',
      \     'act1_pose': 'special_1', 'act1_victim': 'dizzy', 'act1_vfx': 'blade', 'act1_msg': 'BARAKA EXTENDS TARKATAN BLADES!',
      \     'act2_pose': 'combo', 'act2_victim': 'hit', 'act2_vfx': 'energy_beam', 'act2_msg': 'BARAKA: BLADE FURY STORM!',
      \     'act3_victim': 'ko', 'victim_tint': '',
      \   },
      \ },
      \ 'reptile': {
      \   'id': 'reptile', 'game': 'MK2', 'name': 'REPTILE', 'title': 'Zaterran Assassin',
      \   'head': 'ninja',
      \   'palette': [40, '#00d700', 118, '#87ff00', 226, '#ffff87'],
      \   'vfx_s1': 'orb', 'vfx_s2': 'energy_beam', 'vfx_super': 'energy_beam',
      \   'moves': {'punch': 'Claw Swipe', 'kick': 'Acid Slide', 'combo': 'Venom Combo',
      \     'special_1': 'ACID SPIT!', 'special_2': 'FORCE BALL!', 'super': 'TOXIC VENOM RUSH!', 'block': 'Scale Guard'},
      \   'fatality': {
      \     'name': 'ZATERRAN ACID MELT!',
      \     'act1_pose': 'skull_unmask', 'act1_victim': 'dizzy', 'act1_vfx': 'orb', 'act1_msg': 'REPTILE UNMASKS HIS REPTILIAN JAWS!',
      \     'act2_pose': 'super', 'act2_victim': 'hit', 'act2_vfx': 'energy_beam', 'act2_msg': 'REPTILE: CORROSIVE ACID STREAM!',
      \     'act3_victim': 'melted', 'victim_tint': 'ACID',
      \   },
      \ },
      \ 'shangtsung': {
      \   'id': 'shangtsung', 'game': 'MK2', 'name': 'S. TSUNG', 'title': 'Outworld Sorcerer',
      \   'head': 'sorcerer',
      \   'palette': [214, '#ffaf00', 48, '#00ff87', 231, '#e8ffee'],
      \   'vfx_s1': 'fireball', 'vfx_s2': 'hellfire', 'vfx_super': 'energy_beam',
      \   'moves': {'punch': 'Soul Palm', 'kick': 'Sorcerer Kick', 'combo': 'Morph Strike',
      \     'special_1': 'FLAMING SKULL!', 'special_2': 'TRIPLE SKULLS!', 'super': 'SOUL STEAL STORM!', 'block': 'Arcane Ward'},
      \   'fatality': {
      \     'name': 'YOUR SOUL IS MINE!',
      \     'act1_pose': 'super', 'act1_victim': 'dizzy', 'act1_vfx': 'orb', 'act1_msg': 'SHANG TSUNG OPENS THE SOUL VORTEX!',
      \     'act2_pose': 'super', 'act2_victim': 'zapped', 'act2_vfx': 'energy_beam', 'act2_msg': 'SHANG TSUNG: YOUR SOUL IS MINE!',
      \     'act3_victim': 'drained', 'victim_tint': 'SOUL',
      \   },
      \ },
      \ }

" 11 Distinct Puzzle Fighter Chibi Heads (8 rows x 16 cols each, facing RIGHT!)
let s:heads = {
      \ 'ninja': [
      \   '....CCCCCCCC....',
      \   '...CCCCCCCCCC...',
      \   '..CCDDDDDDDDCC..',
      \   '..CDSS....SSDC..',
      \   '..CD.E.DD.E.DC..',
      \   '..CDCCCCCCCCDC..',
      \   '..CC.CCCCCC.CC..',
      \   '...CCCCCCCCCC...',
      \ ],
      \ 'kunoichi': [
      \   '.....CCEECC.....',
      \   '...DDCCCCCCDD...',
      \   '..DDDDDDDDDDDD..',
      \   '..DDSS....SSDD..',
      \   '..DD.E.SS.E.DD..',
      \   '..DDCCCCCCCCDD..',
      \   '..DC.CCCCCC.CD..',
      \   '...CCCCCCCCCC...',
      \ ],
      \ 'shaolin': [
      \   '...DDDDDDDDDD...',
      \   '..DDDDDDDDDDDD..',
      \   '.CCCCCCCCCCCCCC.',
      \   'CCDDSS....SSDD..',
      \   '..DD.E.SS.E.DD..',
      \   '..DDSSSSSSSSDD..',
      \   '...DDSS..SSDD...',
      \   '....SSSSSSSS....',
      \ ],
      \ 'conical_hat': [
      \   '......EEEE......',
      \   '....EEEEEEEE....',
      \   '..EEEEEEEEEEEE..',
      \   'EEEEEEEEEEEEEEEE',
      \   '..CCDDDDDDDDCC..',
      \   '..CD.E.DD.E.DC..',
      \   '...DSSSSSSSSDC..',
      \   '....CCCCCCCC....',
      \ ],
      \ 'razor_hat': [
      \   '.....DDDDDD.....',
      \   '....DDDDDDDD....',
      \   'EEEEEEEEEEEEEEEE',
      \   '..CCDDDDDDDDCC..',
      \   '..DD.E.SS.E.DD..',
      \   '..DDSSSSSSSSDD..',
      \   '...DDSS..SSDD...',
      \   '....SSSSSSSS....',
      \ ],
      \ 'shades': [
      \   '...D.DD.DD.D....',
      \   '..DDDDDDDDDDD...',
      \   '..DDSSSSSSSSDD..',
      \   '..DDDDDDDDDDDD..',
      \   '..DDDEEDDEEDDD..',
      \   '..DDSSSSSSSSDD..',
      \   '...DDSS..SSDD...',
      \   '....SSSSSSSS....',
      \ ],
      \ 'ponytail': [
      \   '....YYYYYYYY....',
      \   '..YYYYYYYYYYYY..',
      \   '.YYCCCCCCCCCCY..',
      \   'YY..SS....SSYY..',
      \   'YY...E.SS.E.YY..',
      \   '.Y..SSSSSSSSY...',
      \   '....SS....SS....',
      \   '.....SSSSSS.....',
      \ ],
      \ 'cyber_eye': [
      \   '....SSSSSSSS....',
      \   '...SSSSSSSSSS...',
      \   '..SSDDDDSSXXSS..',
      \   '..SS.E.DSXXYSS..',
      \   '..SSSSSSSDXXSS..',
      \   '..SSDDDDDDDDSS..',
      \   '...SDDDDDDDDS...',
      \   '....DDDDDDDD....',
      \ ],
      \ 'flattop': [
      \   '..DDDDDDDDDDDD..',
      \   '..DDDDDDDDDDDD..',
      \   '..DDSSSSSSSSDD..',
      \   '..DD.E.SS.E.DD..',
      \   '..DDSSSSSSSSDD..',
      \   '..DDSSDDDDSSDD..',
      \   '...DDSSSSSSDD...',
      \   '....SSSSSSSS....',
      \ ],
      \ 'tarkatan': [
      \   '....SSSSSSSS....',
      \   '...SSDDDDDDSS...',
      \   '..SSDD....DDSS..',
      \   '..SS.E.SS.E.SS..',
      \   '..SSSEEEEEESSS..',
      \   '..SS.E.EE.E.SS..',
      \   '...SSEEEEEESS...',
      \   '....SSSSSSSS....',
      \ ],
      \ 'sorcerer': [
      \   '......DDDD......',
      \   '....DDDDDDDD....',
      \   '...DDDDDDDDDD...',
      \   '..DDSS....SSDD..',
      \   '..DD.X.SS.X.DD..',
      \   '..DDSSSSSSSSDD..',
      \   '...DDSDDDDSSD...',
      \   '....SSDDDDSS....',
      \ ],
      \ }

" Dynamic Chibi Fighting Bodies (8 rows x 16 cols each, facing RIGHT!)
let s:bodies = {
      \ 'idle_0': [
      \   '....DDCCCCDD....',
      \   '..DDDCCCCCCDDD..',
      \   '.SSDD.CCCC.DDSS.',
      \   '..DDDCCCCCCDDD..',
      \   '....DDCCCCDD....',
      \   '...DDD....DDD...',
      \   '...CCC....CCC...',
      \   '..DDDD....DDDD..',
      \ ],
      \ 'idle_1': [
      \   '..DDDCCCCCCDDD..',
      \   '.SSDD.CCCC.DDSS.',
      \   '..DDDCCCCCCDDD..',
      \   '....DDCCCCDD....',
      \   '...DDD....DDD...',
      \   '..CCCC....CCCC..',
      \   '..DDDD....DDDD..',
      \   '................',
      \ ],
      \ 'punch': [
      \   '.....DDCCCCDD...',
      \   '...DDDCCCCCCXXXX',
      \   '..SSDD.CCCCDSSYY',
      \   '...DDDDCCCCDXXXX',
      \   '....DDD..DDD....',
      \   '...DDD....DDD...',
      \   '..CCCC....CCC...',
      \   '..DDDD....DDDD..',
      \ ],
      \ 'kick': [
      \   '...DDCCCCDD.....',
      \   '..DDDCCCCDDD....',
      \   '.SSDD.CCCCDDDXXX',
      \   '...DDDDCCCCDDDYY',
      \   '....DDD...CCCDXX',
      \   '...DDD..........',
      \   '..CCCC..........',
      \   '..DDDD..........',
      \ ],
      \ 'combo': [
      \   '.....DDCCCCDXXXX',
      \   '...DDDCCCCCCDDYY',
      \   '..SSDD.CCCCDD.XX',
      \   '...DDDDCCCCDD...',
      \   '....DDD..DDD....',
      \   '...DDD....DDD...',
      \   '...CCC....CCC...',
      \   '................',
      \ ],
      \ 'special_1': [
      \   '....DDCCCCDD..XX',
      \   '..DDDCCCCCCDDXYY',
      \   '..DDDD.CCCCDSSYY',
      \   '...DDDDCCCCDDXYY',
      \   '...DDD...DDD..XX',
      \   '..DDD.....DDD...',
      \   '..CCC.....CCC...',
      \   '.DDDD.....DDDD..',
      \ ],
      \ 'special_2': [
      \   '..DDCCCCCCDD..XX',
      \   '.DDDDCCCCDDDDXYY',
      \   '..DDDDDDCCCCCDXX',
      \   'XXDDDD..CCCCDDDD',
      \   'YYYYXXXXXXXXYYYY',
      \   'XXXXXXXXXXXXXXXX',
      \   '................',
      \   '................',
      \ ],
      \ 'super': [
      \   'XX..DDCCCCDDXXYY',
      \   'YYDDDCCCCCCDSSYY',
      \   'YYDDDD.CCCCDSSYY',
      \   'XX.DDDDCCCCDXXYY',
      \   '...DDD...DDD.XYY',
      \   '..DDD.....DDD.XX',
      \   '..CCC.....CCC...',
      \   '.DDDD.....DDDD..',
      \ ],
      \ 'block': [
      \   '....DDCCCCDD..XY',
      \   '...DDCCCCCCSS.XY',
      \   '...DD.CCCCDSS.XY',
      \   '...DDDCCCCDDD.XY',
      \   '....DDCCCCDD..X.',
      \   '...DDD....DDD...',
      \   '...CCC....CCC...',
      \   '..DDDD....DDDD..',
      \ ],
      \ 'hit': [
      \   '..DDCCCCDD....YY',
      \   '.DDDCCCCCCDD.YXX',
      \   'SSDD.CCCCDDDSS..',
      \   '..DDDCCCCDDD....',
      \   '..DDD....DDD....',
      \   '.CCC......CCC...',
      \   '.DDD......DDD...',
      \   '................',
      \ ],
      \ 'dizzy_0': [
      \   '....DDCCCCDD....',
      \   '..DDDCCCCCCDDD..',
      \   '.SSDD.CCCC.DDSS.',
      \   '...DDCCCCCCDD...',
      \   '....DDCCCCDD....',
      \   '...DDD....DDD...',
      \   '...CCC....CCC...',
      \   '..DDDD....DDDD..',
      \ ],
      \ 'dizzy_1': [
      \   '.....DDCCCCDD...',
      \   '...DDDCCCCCCDD..',
      \   '..SSDD.CCCC.DDSS',
      \   '....DDCCCCCCDD..',
      \   '....DDCCCCDD....',
      \   '...DDD....DDD...',
      \   '...CCC....CCC...',
      \   '..DDDD....DDDD..',
      \ ],
      \ 'victory': [
      \   'SS..DDCCCCDD..SS',
      \   'DD.DDCCCCCCDD.DD',
      \   '..DDD.CCCC.DDD..',
      \   '...DDDCCCCDDD...',
      \   '....DDCCCCDD....',
      \   '...DDD....DDD...',
      \   '...CCC....CCC...',
      \   '..DDDD....DDDD..',
      \ ],
      \ }

" Full 16x16 special Fatality / KO poses
let s:full_poses = {
      \ 'skull_unmask': [
      \   '..XXEEEEEEEEXX..',
      \   '.XXEEEEEEEEEEXX.',
      \   '.XEEE..EE..EEEX.',
      \   '.XEEE..EE..EEEX.',
      \   '.XEEEE.EE.EEEEX.',
      \   '.XXEEEEEEEEEEXX.',
      \   '..XXE.E..E.EXX..',
      \   '...XXEEEEEEYY...',
      \   '....DDCCCCDDXXXX',
      \   '..DDDCCCCCCDDYYY',
      \   '.SSDD.CCCC.DDXXX',
      \   '..DDDCCCCCCDDD..',
      \   '....DDCCCCDD....',
      \   '...DDD....DDD...',
      \   '...CCC....CCC...',
      \   '..DDDD....DDDD..',
      \ ],
      \ 'frozen': [
      \   '.YYYYXXXXXXYYYY.',
      \   'YXXXXCCCCCCXXXXY',
      \   'YXXCCCCCCCCCCXXY',
      \   'YXCCDDDDDDDDCCXY',
      \   'YXCD.E.DD.E.DCXY',
      \   'YXCDCCCCCCCCDCXY',
      \   'YXXCCCCCCCCCCXXY',
      \   'YXXXXCCCCCCXXXXY',
      \   'YXXDDCCCCCCDDXXY',
      \   'YXDDDCCCCCCDDDXY',
      \   'YXSDD.CCCC.DDSXY',
      \   'YXXDDCCCCCCDDXXY',
      \   'YXXXXDDCCDDXXXXY',
      \   'YXXDDD....DDDXXY',
      \   'YXXCCC....CCCXXY',
      \   'YYYYXXXXXXXXYYYY',
      \ ],
      \ 'shatter': [
      \   '..YY........XX..',
      \   '......XXXX......',
      \   '.XX....YY....YY.',
      \   '....XX....XX....',
      \   'YY....YYYY....XX',
      \   '...XX......XX...',
      \   '.YY....XX....YY.',
      \   '.....YY..YY.....',
      \   '..XX........XX..',
      \   '......XXXX......',
      \   '.XX..YY..YY..XX.',
      \   '................',
      \   '...XX..YY..XX...',
      \   '..XXXX....XXXX..',
      \   '.YYYYXXXXXXYYYY.',
      \   'XXXXXXXXXXXXXXXX',
      \ ],
      \ 'burned': [
      \   '.....DD..DD.....',
      \   '......DD........',
      \   '....DD..DD......',
      \   '................',
      \   '................',
      \   '................',
      \   '................',
      \   '................',
      \   '.....DDDDDD.....',
      \   '....DDDDDDDD....',
      \   '...DD.E..E.DD...',
      \   '...DDDDDDDDDD...',
      \   '..DDDDDDDDDDDD..',
      \   '.DDDDDDDDDDDDDD.',
      \   'DDDDDDDDDDDDDDDD',
      \   '.DDDDDDDDDDDDDD.',
      \ ],
      \ 'zapped': [
      \   'YY..EEEEEEEE..YY',
      \   '..XXEEEEEEEE..XX',
      \   '....EE..EE..EE..',
      \   'YY..EEEEEEEE..YY',
      \   '....EE.EE.EE....',
      \   '..XX..EEEE..XX..',
      \   '......EEEE......',
      \   'YY..EEEEEEEE..YY',
      \   '....EE.EE.EE....',
      \   '..XXEEEEEEEE..XX',
      \   '....EE.EE.EE....',
      \   'YY....EEEE....YY',
      \   '.....EE..EE.....',
      \   '....EE....EE....',
      \   '...EEE....EEE...',
      \   '................',
      \ ],
      \ 'melted': [
      \   '................',
      \   '................',
      \   '................',
      \   '................',
      \   '................',
      \   '................',
      \   '......XX........',
      \   '.....XXXX.......',
      \   '................',
      \   '....YY....XX....',
      \   '................',
      \   '....XXXXXXXX....',
      \   '..XXXXYYYYXXXX..',
      \   '.XXYYXXXXXXYYXX.',
      \   'XXXXXXXXXXXXXXXX',
      \   '.YYYYXXXXXXYYYY.',
      \ ],
      \ 'drained': [
      \   '.....XX..XX.....',
      \   '....XXYYYYXX....',
      \   '.....XYYYYX.....',
      \   '......XXXX......',
      \   '.......XX.......',
      \   '................',
      \   '................',
      \   '................',
      \   '....DDDDDDDD....',
      \   '...DD.E..E.DD...',
      \   '...DDDDDDDDDD...',
      \   '....DDCCCCDD....',
      \   '..DDDDCCCCDDDD..',
      \   '.DDDDDDDDDDDDDD.',
      \   '..DDDDDDDDDDDD..',
      \   '................',
      \ ],
      \ 'ko': [
      \   '................',
      \   '................',
      \   '................',
      \   '................',
      \   '................',
      \   '................',
      \   '..YY..YY........',
      \   '...Y..Y.........',
      \   '................',
      \   '..CCCCCC........',
      \   '.CD.EE.DC..DDDD.',
      \   '.CDCCCDDC.DDCCDD',
      \   'CCDDDDDDCCDDCCDD',
      \   'DDDDDDDDDDDDCCDD',
      \   '.CCCCCCCCCCCCDD.',
      \   '..DDDDDDDDDDDD..',
      \ ],
      \ }

" 8x8 Elemental & Weapon VFX Sprites
let s:vfx = {
      \ 'ice_ball': [
      \   '..XXXX..', '.XXYYXX.', 'XXYYYYXX', 'XYYYYYYX',
      \   'XYYYYYYX', 'XXYYYYXX', '.XXYYXX.', '..XXXX..',
      \ ],
      \ 'fireball': [
      \   '...XX...', '..XXXX..', 'XXXYYXX.', 'XXYYYYXX',
      \   'XXYYYYXX', 'XXXYYXX.', '..XXXX..', '...XX...',
      \ ],
      \ 'orb': [
      \   '..XXXX..', '.XXYYXX.', 'XXYYYYXX', 'XYYYYYYX',
      \   'XYYYYYYX', 'XXYYYYXX', '.XXYYXX.', '..XXXX..',
      \ ],
      \ 'ring': [
      \   '..XXXX..', '.XX..XX.', 'XX.YY.XX', 'X.Y..Y.X',
      \   'X.Y..Y.X', 'XX.YY.XX', '.XX..XX.', '..XXXX..',
      \ ],
      \ 'spear': [
      \   '........', '.....XX.', '......YX', 'XXXXXXXX',
      \   'YYYYYYYY', '......YX', '.....XX.', '........',
      \ ],
      \ 'blade': [
      \   '........', '.....YY.', '....YYY.', 'XXYYYYYY',
      \   'XXYYYYYY', '....YYY.', '.....YY.', '........',
      \ ],
      \ 'razor_hat': [
      \   '........', '..XXXX..', '.XXXXXX.', 'YYYYYYYY',
      \   'YYYYYYYY', '.XXXXXX.', '..XXXX..', '........',
      \ ],
      \ 'fan': [
      \   '..YYYY..', '.YYXXYY.', 'YYXXXXYY', '.YYXXYY.',
      \   '..YYYY..', '...XX...', '...XX...', '........',
      \ ],
      \ 'lightning': [
      \   '....YY..', '...YY...', '..YYYY..', '.YYYYYY.',
      \   '..XXXX..', '...YY...', '..YY....', '.Y......',
      \ ],
      \ 'hellfire': [
      \   '...XX...', '..XXXX..', '.XXYYXX.', '.XYYYYX.',
      \   'XXYYYYXX', 'XYYYYYYX', 'XXYYYYXX', 'XXXXXXXX',
      \ ],
      \ 'blizzard': [
      \   'X..XX..X', '.XXYYXX.', 'XXYYYYXX', 'YYYYYYYY',
      \   'YYYYYYYY', 'XXYYYYXX', '.XXYYXX.', 'X..XX..X',
      \ ],
      \ 'spark': [
      \   '...YY...', '.Y.XX.Y.', '..XYYX..', 'YXYYYYXY',
      \   'YXYYYYXY', '..XYYX..', '.Y.XX.Y.', '...YY...',
      \ ],
      \ }

function! vk#fighters#all_ids() abort
  return copy(s:roster_order)
endfunction

function! vk#fighters#exists(id) abort
  return has_key(s:fighters, tolower(a:id))
endfunction

function! vk#fighters#get(id) abort
  let l:key = tolower(a:id)
  return get(s:fighters, l:key, s:fighters['subzero'])
endfunction

function! vk#fighters#next_id(current_id) abort
  let l:idx = index(s:roster_order, a:current_id)
  return s:roster_order[(l:idx + 1) % len(s:roster_order)]
endfunction

function! vk#fighters#pick_opponent(player_id, seed) abort
  let l:cfg = tolower(vk#config#get('ai_fighter'))
  if l:cfg !=# 'random' && vk#fighters#exists(l:cfg) && l:cfg !=# a:player_id
    return l:cfg
  endif
  let l:pool = filter(copy(s:roster_order), 'v:val !=# a:player_id')
  return l:pool[abs(a:seed) % len(l:pool)]
endfunction

function! vk#fighters#vfx(name) abort
  let l:map = {
        \ 'ice_beam': 'blizzard',
        \ 'fire_stream': 'hellfire',
        \ 'lightning_beam': 'lightning',
        \ 'energy_beam': 'blizzard',
        \ }
  let l:key = get(l:map, a:name, a:name)
  return copy(get(s:vfx, l:key, s:vfx['spark']))
endfunction

function! vk#fighters#head_names() abort
  return keys(s:heads)
endfunction

function! vk#fighters#body_names() abort
  return keys(s:bodies)
endfunction

function! vk#fighters#full_pose_names() abort
  return keys(s:full_poses)
endfunction

" Compose a 16x16 chibi sprite for any fighter + pose!
function! vk#fighters#pose_for(fighter_id, pose_name) abort
  if has_key(s:full_poses, a:pose_name)
    return copy(s:full_poses[a:pose_name])
  endif
  let l:f = vk#fighters#get(a:fighter_id)
  let l:head = copy(get(s:heads, l:f.head, s:heads['ninja']))
  let l:body = copy(get(s:bodies, a:pose_name, s:bodies['idle_0']))

  " Subtle 1px bounce on idle_1 and dizzy sway
  if a:pose_name ==# 'idle_1'
    let l:head = ['................'] + l:head[0:6]
  elseif a:pose_name ==# 'dizzy_0'
    let l:head[0] = '..YY........YY..'
  elseif a:pose_name ==# 'dizzy_1'
    let l:head[0] = '....YY....YY....'
  endif

  return l:head + l:body
endfunction

function! s:flip_h(bitmap) abort
  let l:out = []
  for l:row in a:bitmap
    call add(l:out, join(reverse(split(l:row, '\zs')), ''))
  endfor
  return l:out
endfunction

function! s:lunge_pct(step) abort
  let l:curve = [35, 75, 100, 95, 70, 40, 15, 0]
  return l:curve[max([0, min([len(l:curve) - 1, a:step])])]
endfunction

function! s:recoil_px(step) abort
  let l:curve = [1, 3, 3, 2, 1, 0, 0, 0]
  return l:curve[max([0, min([len(l:curve) - 1, a:step])])]
endfunction

" Composite the smooth horizontal fighting stage (arena_w x 16 semantic pixel grid).
function! vk#fighters#compose_stage(state, arena_w, tick) abort
  let l:w = max([36, a:arena_w])
  let l:h = 16
  let l:canvas = []
  for l:y in range(l:h)
    call add(l:canvas, repeat([''], l:w))
  endfor

  let l:idle_f = (a:tick / 4) % 2
  let l:fast_f = (a:tick / 2) % 2

  let l:p1_pose = a:state.p1.pose
  let l:p2_pose = a:state.p2.pose
  let l:p1_key = l:p1_pose ==# 'idle' ? ('idle_' . l:idle_f) : (l:p1_pose ==# 'dizzy' ? ('dizzy_' . l:fast_f) : l:p1_pose)
  let l:p2_key = l:p2_pose ==# 'idle' ? ('idle_' . ((l:idle_f + 1) % 2)) : (l:p2_pose ==# 'dizzy' ? ('dizzy_' . l:fast_f) : l:p2_pose)

  let l:p1_bm = vk#fighters#pose_for(a:state.p1.id, l:p1_key)
  let l:p2_bm = s:flip_h(vk#fighters#pose_for(a:state.p2.id, l:p2_key))

  let l:center = l:w / 2
  let l:half_gap = min([16, max([8, (l:w - 34) / 3])])
  let l:base_left = max([2, l:center - l:half_gap - 16])
  let l:base_right = min([l:w - 18, l:center + l:half_gap])
  if l:base_right <= l:base_left + 16
    let l:base_left = 1
    let l:base_right = max([18, l:w - 17])
  endif
  let l:gap = max([2, l:base_right - (l:base_left + 16)])

  let l:p1_step = get(a:state.p1, 'anim_step', 2)
  let l:p2_step = get(a:state.p2, 'anim_step', 2)
  let l:p1_x = l:base_left
  let l:p2_x = l:base_right

  if index(['punch', 'kick', 'combo'], l:p1_pose) >= 0
    let l:p1_x = l:base_left + ((l:gap + 2) * s:lunge_pct(l:p1_step)) / 100
  elseif l:p1_pose ==# 'special_2'
    let l:p1_x = l:base_left + ((l:gap + 4) * s:lunge_pct(l:p1_step)) / 100
  elseif l:p1_pose ==# 'hit'
    let l:p1_x = max([0, l:base_left - s:recoil_px(l:p1_step)])
  endif

  if index(['punch', 'kick', 'combo'], l:p2_pose) >= 0
    let l:p2_x = l:base_right - ((l:gap + 2) * s:lunge_pct(l:p2_step)) / 100
  elseif l:p2_pose ==# 'special_2'
    let l:p2_x = l:base_right - ((l:gap + 4) * s:lunge_pct(l:p2_step)) / 100
  elseif l:p2_pose ==# 'hit'
    let l:p2_x = min([l:w - 16, l:base_right + s:recoil_px(l:p2_step)])
  endif

  if l:p1_x > l:p2_x - 13
    let l:p1_x = max([0, l:p2_x - 13])
  endif

  " Special tint override for elemental Fatality victims (frozen/shatter/melted/drained)
  let l:p1_prefix = s:victim_prefix('P1', l:p1_pose)
  let l:p2_prefix = s:victim_prefix('P2', l:p2_pose)

  call s:blit_fighter(l:canvas, l:p1_bm, l:p1_x, 0, l:p1_prefix)
  call s:blit_fighter(l:canvas, l:p2_bm, l:p2_x, 0, l:p2_prefix)

  " Smooth 8-step projectile & Fatality beam VFX across the arena
  let l:proj = get(a:state, 'projectile', {})
  if !empty(l:proj) && get(l:proj, 'active', 0)
    let l:owner = get(l:proj, 'owner', 'p1')
    let l:prefix = l:owner ==# 'p1' ? 'P1' : 'P2'
    let l:kind = get(l:proj, 'kind', 'ice_ball')
    let l:vfx_bm = vk#fighters#vfx(l:kind)
    if l:owner ==# 'p2'
      let l:vfx_bm = s:flip_h(l:vfx_bm)
    endif
    let l:step = max([0, min([8, get(l:proj, 'step', 1)])])
    let l:span = max([4, l:p2_x - l:p1_x - 10])

    if l:kind ==# 'spear'
      let l:start_x = l:owner ==# 'p1' ? (l:p1_x + 14) : (l:p2_x - 2)
      let l:tip_x = l:owner ==# 'p1'
            \ ? min([l:p2_x + 2, l:start_x + ((l:span + 8) * max([1, l:step])) / 6])
            \ : max([l:p1_x + 12, l:start_x - ((l:span + 8) * max([1, l:step])) / 6])
      let l:lo = min([l:start_x, l:tip_x])
      let l:hi = max([l:start_x, l:tip_x])
      for l:cx in range(max([0, l:lo]), min([l:w - 1, l:hi]))
        let l:canvas[9][l:cx] = l:prefix . '_X'
        let l:canvas[10][l:cx] = l:prefix . '_Y'
      endfor
      let l:bx = l:owner ==# 'p1' ? max([0, l:tip_x - 6]) : min([l:w - 8, l:tip_x])
      call s:blit_fighter(l:canvas, l:vfx_bm, l:bx, 6, l:prefix)
    elseif l:kind ==# 'hellfire'
      let l:tx = l:owner ==# 'p1' ? (l:p2_x + 4) : (l:p1_x + 4)
      call s:blit_fighter(l:canvas, l:vfx_bm, l:tx, 8, l:prefix)
      if l:step >= 2
        call s:blit_fighter(l:canvas, l:vfx_bm, l:tx, l:fast_f ? 1 : 2, l:prefix)
      endif
    elseif index(['blizzard', 'ice_beam', 'fire_stream', 'lightning_beam', 'energy_beam'], l:kind) >= 0
      let l:beam_start = l:owner ==# 'p1' ? (l:p1_x + 13) : (l:p2_x - 6)
      let l:beam_end = l:owner ==# 'p1'
            \ ? min([l:p2_x + 6, l:beam_start + ((l:span + 14) * max([1, l:step])) / 5])
            \ : max([l:p1_x + 4, l:beam_start - ((l:span + 14) * max([1, l:step])) / 5])
      let l:lo = min([l:beam_start, l:beam_end])
      let l:hi = max([l:beam_start, l:beam_end])
      let l:bx = l:lo
      let l:by = l:kind ==# 'fire_stream' ? (l:fast_f ? 4 : 6) : (l:fast_f ? 3 : 5)
      while l:bx <= l:hi
        call s:blit_fighter(l:canvas, l:vfx_bm, l:bx, l:by, l:prefix)
        let l:bx += 6
      endwhile
    else
      let l:tx = l:owner ==# 'p1'
            \ ? (l:p1_x + 14 + (l:span * l:step) / 7)
            \ : (l:p2_x - 6 - (l:span * l:step) / 7)
      call s:blit_fighter(l:canvas, l:vfx_bm, max([0, min([l:w - 8, l:tx])]), 5, l:prefix)
    endif
  endif

  if l:p2_pose ==# 'hit' && l:p2_step <= 3
    call s:blit_fighter(l:canvas, s:vfx['spark'], max([0, l:p2_x - 2]), 4, 'FX')
  elseif l:p1_pose ==# 'hit' && l:p1_step <= 3
    call s:blit_fighter(l:canvas, s:vfx['spark'], min([l:w - 8, l:p1_x + 10]), 4, 'FX')
  endif

  return l:canvas
endfunction

function! s:victim_prefix(base, pose) abort
  if a:pose ==# 'frozen' || a:pose ==# 'shatter'
    return 'ICE'
  elseif a:pose ==# 'melted'
    return 'ACID'
  elseif a:pose ==# 'drained'
    return 'SOUL'
  endif
  return a:base
endfunction

function! s:blit_fighter(canvas, bitmap, x0, y0, prefix) abort
  let l:ch = len(a:canvas)
  let l:cw = l:ch > 0 ? len(a:canvas[0]) : 0
  let l:bh = len(a:bitmap)
  for l:by in range(l:bh)
    let l:ty = a:y0 + l:by
    if l:ty < 0 || l:ty >= l:ch
      continue
    endif
    let l:row = a:bitmap[l:by]
    let l:bw = strlen(l:row)
    for l:bx in range(l:bw)
      let l:tx = a:x0 + l:bx
      if l:tx < 0 || l:tx >= l:cw
        continue
      endif
      let l:ch_code = l:row[l:bx]
      if l:ch_code !=# '.'
        if a:prefix ==# 'ICE' || a:prefix ==# 'ACID' || a:prefix ==# 'SOUL'
          let a:canvas[l:ty][l:tx] = (l:ch_code ==# 'Y' || l:ch_code ==# 'E') ? (a:prefix . '_Y') : (a:prefix . '_X')
        elseif l:ch_code ==# 'C' || l:ch_code ==# 'X' || l:ch_code ==# 'Y'
          let a:canvas[l:ty][l:tx] = a:prefix . '_' . l:ch_code
        else
          let a:canvas[l:ty][l:tx] = l:ch_code
        endif
      endif
    endfor
  endfor
endfunction

function! vk#fighters#render_halfblocks(canvas) abort
  let l:h = len(a:canvas)
  let l:w = l:h > 0 ? len(a:canvas[0]) : 0
  let l:use_u = vk#config#get('use_unicode')
  let l:lines = []
  let l:colors = []

  let l:y = 0
  while l:y < l:h
    let l:top = a:canvas[l:y]
    let l:bot = (l:y + 1 < l:h) ? a:canvas[l:y + 1] : repeat([''], l:w)
    let l:row = ''
    let l:row_tags = []
    for l:x in range(l:w)
      let l:t = l:top[l:x]
      let l:b = l:bot[l:x]
      let l:ton = !empty(l:t)
      let l:bon = !empty(l:b)
      if l:use_u
        let l:ch = l:ton && l:bon ? '█' : (l:ton ? '▀' : (l:bon ? '▄' : ' '))
      else
        let l:ch = l:ton && l:bon ? '#' : (l:ton ? '^' : (l:bon ? '_' : ' '))
      endif
      let l:row .= l:ch
      call add(l:row_tags, s:pick_tag(l:t, l:b))
    endfor
    call add(l:lines, l:row)
    call add(l:colors, l:row_tags)
    let l:y += 2
  endwhile

  return {'lines': l:lines, 'colors': l:colors}
endfunction

function! s:tag_priority(tag) abort
  if empty(a:tag)
    return 0
  elseif a:tag =~# '_Y$'
    return 6
  elseif a:tag =~# '_X$'
    return 5
  elseif a:tag ==# 'E'
    return 4
  elseif a:tag =~# '_C$'
    return 3
  elseif a:tag ==# 'S'
    return 2
  endif
  return 1
endfunction

function! s:pick_tag(t, b) abort
  if empty(a:t) && empty(a:b)
    return ''
  endif
  return s:tag_priority(a:t) >= s:tag_priority(a:b) ? a:t : a:b
endfunction
