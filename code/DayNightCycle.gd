@tool
class_name DayNightCycle
extends Node3D

const HOURS_PER_DAY: float = 24.0
const SECONDS_PER_HOUR: float = 3600.0

@export var time_of_day: float = 0.0
@export var simulate_in_editor: bool = false

@export_group("Time settings")
@export var longitude: float = 0.0
@export var latitude: float = 0.0
@export var time_scale: float = 1.0

@export_group("Environment settings")
@export var sun_color: Gradient
@export var light_intensity: Curve
@export var sky_color: Gradient

var sun: DirectionalLight3D
var environment: Environment

func _ready() -> void:
  for child: Node in get_children():
    if child is DirectionalLight3D:
      sun = child
    if child is WorldEnvironment:
      environment = child.environment

  apply_cycle()

func _process(delta: float) -> void:
  if not Engine.is_editor_hint() or simulate_in_editor:
    time_of_day += delta / SECONDS_PER_HOUR * time_scale

  apply_cycle()

func apply_cycle() -> void:
  time_of_day = fmod(time_of_day, HOURS_PER_DAY)
  if time_of_day < 0.0:
    time_of_day += HOURS_PER_DAY

  update_sun()
  update_sky()

func update_sun() -> void:
  if not sun:
    return

  sun.light_color = sun_color.sample(time_of_day / HOURS_PER_DAY)

  var time: Dictionary = get_time()
  var time_string: String = "2024-07-01T%02d:%02d:%02d" % [time["hours"], time["minutes"], time["seconds"]]
  var sun_position: Dictionary = calculate_sun_position(time_string, latitude, longitude)

  sun.rotation_degrees = Vector3(sun_position["elevation"], sun_position["azimuth"], 0.0)

func update_sky() -> void:
  if not environment:
    return

  environment.background_energy_multiplier = light_intensity.sample(time_of_day / HOURS_PER_DAY)

  var sky_material: ProceduralSkyMaterial = environment.sky.sky_material
  sky_material.sky_top_color = sky_color.sample(time_of_day / HOURS_PER_DAY)

func get_time() -> Dictionary:
  var hours: int = int(time_of_day)
  var minutes: int = int((time_of_day - hours) * 60.0)
  var seconds: int = int(((time_of_day - hours) * 60.0 - minutes) * 60.0)
  
  return {
    "hours": hours,
    "minutes": minutes,
    "seconds": seconds
  }

func get_time_string() -> String:
  return "2025-03-18T%02d:%02d:%02d" % get_time()

# fancy shit

const MILLISECONDS_PER_DAY: float = 86400000.0

const UNIX_EPOCH_IN_JULIAN_DAYS: float = 2451545.0
const Y2K_IN_JULIAN_DAYS: float = 2451545.0

const MEAN_LONGITUDE_Y2K: float = 280.460
const MEAN_LONGITUDE_CHANGE_RATE: float = 0.9856474

const MEAN_ANOMALY_Y2K: float = 357.528
const MEAN_ANOMALY_CHANGE_RATE: float = 0.9856003
const ANOMALY_FIRST_ORDER_CORRECTION: float = 1.915
const ANOMALY_SECOND_ORDER_CORRECTION: float = 0.020

const OBLIQUITY_OF_THE_ECLIPTIC: float = 23.439
const OBLIQUITY_CORRECTION: float = 0.0000004

const MEAN_SIDEREAL_LONGITUDE: float = 280.16
const SIDEREAL_LONGITUDE_CHANGE_RATE: float = 360.9856235

func calculate_sun_position(date_string: String, _latitude: float = 0.0, _longitude: float = 0.0) -> Dictionary:
    var timestamp: int = Time.get_unix_time_from_datetime_string(date_string)
    var milliseconds: int = timestamp * 1000

    var julian_day: float = milliseconds / MILLISECONDS_PER_DAY + UNIX_EPOCH_IN_JULIAN_DAYS
    var days_since_epoch: float = julian_day - Y2K_IN_JULIAN_DAYS

    var mean_longitude: float = fmod((MEAN_LONGITUDE_Y2K + MEAN_LONGITUDE_CHANGE_RATE * days_since_epoch), 360.0)
    var mean_anomaly: float = fmod((MEAN_ANOMALY_Y2K + MEAN_ANOMALY_CHANGE_RATE * days_since_epoch), 360.0)

    var ecliptic_longitude: float = deg_to_rad(mean_longitude + ANOMALY_FIRST_ORDER_CORRECTION * sin(deg_to_rad(mean_anomaly)) + ANOMALY_SECOND_ORDER_CORRECTION * sin(2 * deg_to_rad(mean_anomaly)))
    var obliquity_of_ecliptic: float = deg_to_rad(OBLIQUITY_OF_THE_ECLIPTIC - OBLIQUITY_CORRECTION * days_since_epoch)

    var right_ascension: float = rad_to_deg(atan2(cos(obliquity_of_ecliptic) * sin(ecliptic_longitude), cos(ecliptic_longitude)))
    var declination: float = rad_to_deg(asin(sin(obliquity_of_ecliptic) * sin(ecliptic_longitude)))

    var local_sidereal_time: float = fmod((MEAN_SIDEREAL_LONGITUDE + 360.9856235 * (julian_day - Y2K_IN_JULIAN_DAYS) + _longitude), 360.0)

    var hour_angle: float = fmod((local_sidereal_time - right_ascension), 360.0)
    if hour_angle < -180.0:
        hour_angle += 360.0
    if hour_angle > 180.0:
        hour_angle -= 360.0

    var latitude_radians: float = deg_to_rad(_latitude)
    var declination_radians: float = deg_to_rad(declination)
    var hour_angle_radians: float = deg_to_rad(hour_angle)

    var elevation: float = rad_to_deg(asin(sin(latitude_radians) * sin(declination_radians) + cos(latitude_radians) * cos(declination_radians) * cos(hour_angle_radians)))
    var azimuth: float = rad_to_deg(atan2(-sin(hour_angle_radians), cos(latitude_radians) * tan(declination_radians) - sin(latitude_radians) * cos(hour_angle_radians)))

    return {
        "elevation": elevation,
        "azimuth": fmod((azimuth + 360.0), 360.0)
    }
