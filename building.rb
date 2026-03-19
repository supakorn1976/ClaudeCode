# SketchUp Ruby Script - สร้างอาคาร
# วิธีใช้: เปิด Extensions > Ruby Console แล้ววาง code นี้

model = Sketchup.active_model
entities = model.active_entities
model.start_operation("Create Building", true)

# ==========================================
# การตั้งค่าอาคาร
# ==========================================
BUILDING_WIDTH  = 20   # ความกว้าง (เมตร)
BUILDING_DEPTH  = 15   # ความลึก
FLOOR_HEIGHT    = 3.5  # ความสูงต่อชั้น
NUM_FLOORS      = 5    # จำนวนชั้น
WALL_THICKNESS  = 0.3  # ความหนาผนัง

WINDOW_WIDTH    = 1.5
WINDOW_HEIGHT   = 1.8
WINDOW_SILL     = 1.0  # ความสูงขอบล่างหน้าต่างจากพื้นชั้น

# ==========================================
# Helper: สร้าง face จากจุด 4 มุม
# ==========================================
def add_rect_face(entities, pt1, pt2, pt3, pt4)
  entities.add_face([pt1, pt2, pt3, pt4])
end

# ==========================================
# 1. สร้างโครงสร้างหลักอาคาร (ผนังด้านนอก)
# ==========================================
total_height = FLOOR_HEIGHT * NUM_FLOORS

base_pts = [
  [0, 0, 0],
  [BUILDING_WIDTH, 0, 0],
  [BUILDING_WIDTH, BUILDING_DEPTH, 0],
  [0, BUILDING_DEPTH, 0]
]

building_face = entities.add_face(base_pts)
building_face.pushpull(total_height)

# ==========================================
# 2. เจาะหน้าต่างแต่ละชั้น (ด้านหน้า y=0)
# ==========================================
windows_per_floor = 4
window_spacing = BUILDING_WIDTH / (windows_per_floor + 1)

NUM_FLOORS.times do |floor|
  floor_z = floor * FLOOR_HEIGHT

  windows_per_floor.times do |i|
    wx = window_spacing * (i + 1) - WINDOW_WIDTH / 2
    wy = 0
    wz = floor_z + WINDOW_SILL

    # จุดมุมทั้ง 4 ของหน้าต่าง
    w_pts = [
      [wx,                wy, wz],
      [wx + WINDOW_WIDTH, wy, wz],
      [wx + WINDOW_WIDTH, wy, wz + WINDOW_HEIGHT],
      [wx,                wy, wz + WINDOW_HEIGHT]
    ]

    face = entities.add_face(w_pts)
    face.pushpull(-WALL_THICKNESS) if face  # เจาะผนัง
  end
end

# ==========================================
# 3. เจาะหน้าต่างด้านหลัง (y = BUILDING_DEPTH)
# ==========================================
NUM_FLOORS.times do |floor|
  floor_z = floor * FLOOR_HEIGHT

  windows_per_floor.times do |i|
    wx = window_spacing * (i + 1) - WINDOW_WIDTH / 2
    wy = BUILDING_DEPTH
    wz = floor_z + WINDOW_SILL

    w_pts = [
      [wx + WINDOW_WIDTH, wy, wz],
      [wx,                wy, wz],
      [wx,                wy, wz + WINDOW_HEIGHT],
      [wx + WINDOW_WIDTH, wy, wz + WINDOW_HEIGHT]
    ]

    face = entities.add_face(w_pts)
    face.pushpull(-WALL_THICKNESS) if face
  end
end

# ==========================================
# 4. สร้างประตูทางเข้า (ด้านหน้า)
# ==========================================
door_width  = 2.0
door_height = 2.5
door_x = BUILDING_WIDTH / 2 - door_width / 2

door_pts = [
  [door_x,              0, 0],
  [door_x + door_width, 0, 0],
  [door_x + door_width, 0, door_height],
  [door_x,              0, door_height]
]

door_face = entities.add_face(door_pts)
door_face.pushpull(-WALL_THICKNESS) if door_face

# ==========================================
# 5. สร้างแผ่นพื้นแต่ละชั้น (Slab)
# ==========================================
NUM_FLOORS.times do |floor|
  next if floor == 0  # ข้ามชั้น 1 (พื้นดิน)

  slab_z = floor * FLOOR_HEIGHT

  slab_pts = [
    [WALL_THICKNESS, WALL_THICKNESS, slab_z],
    [BUILDING_WIDTH - WALL_THICKNESS, WALL_THICKNESS, slab_z],
    [BUILDING_WIDTH - WALL_THICKNESS, BUILDING_DEPTH - WALL_THICKNESS, slab_z],
    [WALL_THICKNESS, BUILDING_DEPTH - WALL_THICKNESS, slab_z]
  ]

  slab = entities.add_face(slab_pts)
  slab.pushpull(0.2) if slab  # ความหนาแผ่นพื้น 20 cm
end

# ==========================================
# 6. สร้างหลังคาแบน + กันสาด
# ==========================================
roof_z = total_height
parapet_height = 1.0  # ความสูงกันสาดรอบหลังคา

# กันสาดด้านหน้า
parapet_front = [
  [0, 0, roof_z],
  [BUILDING_WIDTH, 0, roof_z],
  [BUILDING_WIDTH, WALL_THICKNESS, roof_z],
  [0, WALL_THICKNESS, roof_z]
]
pf = entities.add_face(parapet_front)
pf.pushpull(parapet_height) if pf

# กันสาดด้านหลัง
parapet_back = [
  [0, BUILDING_DEPTH - WALL_THICKNESS, roof_z],
  [BUILDING_WIDTH, BUILDING_DEPTH - WALL_THICKNESS, roof_z],
  [BUILDING_WIDTH, BUILDING_DEPTH, roof_z],
  [0, BUILDING_DEPTH, roof_z]
]
pb = entities.add_face(parapet_back)
pb.pushpull(parapet_height) if pb

# กันสาดด้านซ้าย
parapet_left = [
  [0, 0, roof_z],
  [WALL_THICKNESS, 0, roof_z],
  [WALL_THICKNESS, BUILDING_DEPTH, roof_z],
  [0, BUILDING_DEPTH, roof_z]
]
pl = entities.add_face(parapet_left)
pl.pushpull(parapet_height) if pl

# กันสาดด้านขวา
parapet_right = [
  [BUILDING_WIDTH - WALL_THICKNESS, 0, roof_z],
  [BUILDING_WIDTH, 0, roof_z],
  [BUILDING_WIDTH, BUILDING_DEPTH, roof_z],
  [BUILDING_WIDTH - WALL_THICKNESS, BUILDING_DEPTH, roof_z]
]
pr = entities.add_face(parapet_right)
pr.pushpull(parapet_height) if pr

# ==========================================
# 7. สร้างบันไดหนีไฟ/ห้องลิฟต์บนหลังคา
# ==========================================
lift_w = 3.0
lift_d = 3.0
lift_h = 3.0
lift_x = BUILDING_WIDTH / 2 - lift_w / 2
lift_y = BUILDING_DEPTH / 2 - lift_d / 2

lift_pts = [
  [lift_x,          lift_y,          roof_z],
  [lift_x + lift_w, lift_y,          roof_z],
  [lift_x + lift_w, lift_y + lift_d, roof_z],
  [lift_x,          lift_y + lift_d, roof_z]
]
lift_face = entities.add_face(lift_pts)
lift_face.pushpull(lift_h) if lift_face

model.commit_operation

# ซูมให้เห็นทั้งอาคาร
Sketchup.active_model.active_view.zoom_extents

puts "✅ สร้างอาคาร #{NUM_FLOORS} ชั้น สำเร็จ!"
puts "   ขนาด: #{BUILDING_WIDTH}m x #{BUILDING_DEPTH}m x #{total_height}m"
