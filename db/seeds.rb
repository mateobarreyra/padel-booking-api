puts "Cargando datos iniciales de Padel Booking API..."

User.find_or_create_by!(email: "admin@padelapi.com") do |u|
  u.nombre = "Administrador Club"
  u.password = "Admin1234!"
  u.rol = "admin"
end

User.find_or_create_by!(email: "jugador@padelapi.com") do |u|
  u.nombre = "Mateo Jugador"
  u.password = "Jugador1234!"
  u.rol = "jugador"
end

Cancha.find_or_create_by!(nombre: "Cancha 1 - Central Blindex") do |c|
  c.superficie = "cesped_sintetico"
  c.techada = true
  c.precio_hora = 24_000.00
  c.activa = true
end

Cancha.find_or_create_by!(nombre: "Cancha 2 - Descubierta") do |c|
  c.superficie = "cemento"
  c.techada = false
  c.precio_hora = 18_000.00
  c.activa = true
end

puts "Seeds cargados: #{User.count} usuarios, #{Cancha.count} canchas."