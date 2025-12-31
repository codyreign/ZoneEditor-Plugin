# ZEdit Zone Editor Wiki

## Overview
ZEdit is a professional zone editor plugin for Roblox Studio. It lets you draw, resize, and name 3D zones over your map props, then saves everything into a single `ReplicatedStorage/ZoneEditor/Zones` ModuleScript that includes both data and helper functions.

The editor is designed to feel like a mapping tool: fast to draw, accurate to coordinates, and easy to program against.

## Requirements
- Roblox Studio with the ZEdit plugin installed.
- A place with map props loaded in Workspace (terrain is not rendered).

## Quick Start
1. Open the plugin via the toolbar button labeled `ZEdit`.
2. On first open each Studio session, ZEdit automatically scans props and renders them (progress dialog appears).
3. Click `New Zone` and drag to draw a zone.
4. Select the zone to edit properties on the right.
5. Use `Edit Attributes` to define custom attributes (string, number, boolean).
6. Click `Save Zones` to generate or update `ReplicatedStorage/ZoneEditor/Zones`.

## UI Overview
![ZEdit overview](images/ZoneEditor_and_mapview_overview.png)

### Toolbar buttons
![Select tool](images/ZoneEditor_Select_Button.png)
![New zone](images/ZoneEditor_NewZone_Button.png)
![Resize tool](images/ZoneEditor_ResizeZone_Button.png)
![Reload props](images/ZoneEditor_ReloadProps_Button.png)

- **Select**: Select and move zones.
- **New Zone**: Click/drag to draw a rectangle.
- **Resize**: Resize by edges or corners.
- **Load Props / Reload Props**: Rescans Workspace props and resets view.
- **Edit Attributes / Zone Properties**: Toggles the right panel.
- **Save Zones**: Writes `ReplicatedStorage/ZoneEditor/Zones` (creates if missing).

### Camera controls
- **Zoom**: Mouse wheel.
- **Pan**: Middle mouse button drag.
- **Rotate (roll)**: Right mouse button drag.

### View toggles
![Zone names](images/ZoneEditor_ZoneNames.png)
![Hide zones](images/ZoneEditor_HideZones.png)

- **Names: On/Off** toggles zone labels.
- **Zones: On/Off** toggles zone rendering.

## Drawing Zones
![Draw zone](images/ZoneEditor_NewZone_DrawNewZone.png)

1. Click `New Zone`.
2. Click + drag to draw a rectangle.
3. Release to finish.

Zones are rendered in 3D and align to your props. Names render inside the top-left of the zone when `Names: On`.

## Resizing Zones
![Resize](images/ZoneEditor_ResizeZone_Button.png)

1. Click `Resize`.
2. Hover edges/corners to see the resize cursor.
3. Drag to adjust.

Zones can snap to neighboring zone edges when close.

## Zone Properties (Right Panel)
![Zone properties](images/ZoneEditor_ZoneProperties_Panel_ShapeSettings.png)
![Zone color](images/ZoneEditor_ZoneProperties_Panel_ZoneColor.png)

Selecting a zone exposes:
- **Zone Name** (alphanumeric only).
- **Min Y / Max Y** bounds for vertical height.
- **Zone Color** (color picker).
- **Z-Index** for priority sorting.
- **Attributes** (from the global schema).

## Attributes Editor
![Edit attributes button](images/ZoneEditor_NewZone_EditAttibutes_Button.png)
![Attributes panel](images/ZoneEditor_NewZone_EditAttibutes_Panel.png)
![Attribute types](images/ZoneEditor_NewZone_EditAttibutes_Panel_datatypes.png)

Attributes are shared schema fields. Define them once, then each zone gets its own values.

Supported types:
- **String**
- **Number**
- **Boolean**

Deleting an attribute removes values from all zones.

## Saving Zones
When you click **Save Zones**, ZEdit writes the full Zones module:
- Creates `ReplicatedStorage/ZoneEditor` if missing.
- Creates or replaces `ReplicatedStorage/ZoneEditor/Zones`.
- Stores both data and helper functions (always updated).

Explorer location:
![Module location](images/RobloxExplorer_ZoneModule.png)

## Using the Zones Module
Example from `wiki/ZoneControllere_ExampleCodeScript.server.lua`:

```lua
-- ZoneMusicController (after API update)

local TweenService = game:GetService("TweenService")
local Zones = require(game:GetService("ReplicatedStorage"):WaitForChild("ZoneEditor"):WaitForChild("Zones"))

local FADE_TIME = 1.5
local MAX_VOLUME = 0.6

local active = {}

local function fade(sound, volume)
	TweenService:Create(
		sound,
		TweenInfo.new(FADE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Volume = volume }
	):Play()
end

local function stop(player)
	local sound = active[player]
	if not sound then return end
	fade(sound, 0)
	task.delay(FADE_TIME, function()
		sound:Destroy()
	end)
	active[player] = nil
end

local function play(player, assetId)
	if not assetId or assetId == "" then
		stop(player)
		return
	end

	stop(player)

	local sound = Instance.new("Sound")
	sound.SoundId = assetId
	sound.Volume = 0
	sound.Looped = true
	sound.Parent = player:WaitForChild("PlayerGui")

	sound:Play()
	fade(sound, MAX_VOLUME)

	active[player] = sound
end

-- Entire integration
Zones:PlayerEnterZone(function(player, zoneData)
	play(player, zoneData.Attributes.Music)
end)

Zones:PlayerLeaveZone(function(player)
	stop(player)
end)

Zones:StartTrackingPlayers({ exclusive = true })
```

Screenshot:
![Example code](images/ExampleCode_UsingZonesModule.png)

## Zone Data Structure
Each zone in `Zones.Zones` follows this shape:

```lua
{
	Shape = {
		Type = "Rectangle", -- or Polygon, Circle
		Points = { {X=0, Z=0}, {X=10, Z=0}, {X=10, Z=10}, {X=0, Z=10} },
		MinY = 0,
		MaxY = 100,
	},
	Color = Color3.fromRGB(100, 150, 255),
	ZIndex = 1,
	Attributes = {
		Music = "rbxassetid://123",
		SafeZone = true,
		Level = 5,
	},
	ParentZone = nil,
}
```

Notes:
- The editor currently creates **Rectangle** zones.
- Circles and polygons are supported by the runtime helpers if you create them in code.
- `ParentZone` is optional and used for nested depth calculations.

## Zones Module Helper API
All helpers live inside the `Zones` module itself. Signatures below are the exact public surface.

### Core access
- `Zones:GetSortedZoneNames()` -> `{string}`
- `Zones:GetZone(zoneName)` -> `zoneData | nil`
- `Zones:SetZone(zoneName, zoneData)`
- `Zones:RemoveZone(zoneName)`
- `Zones:FindZoneByName(zoneName)` -> `zoneData | nil`
- `Zones:RenameZone(oldName, newName)` -> `boolean`

### Bounds and geometry
- `Zones:GetMapBounds()` -> `{MinX, MaxX, MinZ, MaxZ, Width, Height}`
- `Zones:GetZoneBounds(zoneData)` -> `{MinX, MaxX, MinZ, MaxZ, Width, Height} | nil`
- `Zones:GetZoneArea(zoneData)` -> `number`
- `Zones:GetZoneCentroid(zoneData)` -> `Vector3`
- `Zones:GetZoneDepth(zoneName)` -> `number`
- `Zones:GetZonePriority(zoneData, zoneName)` -> `{area, zIndex, depth}`
- `Zones:ResolveZonePriority(zonesContaining)` -> `zoneName, zoneData`

### Queries
- `Zones:IsPointInZone(position, zoneData)` -> `boolean`
- `Zones:IsPointInShape(position, shape)` -> `boolean`
- `Zones:GetZonesAtPosition(position)` -> `{zoneName}`
- `Zones:GetActiveZone(position)` -> `zoneName, zoneData`
- `Zones:GetMostNestedZone(position)` -> `zoneName, zoneData`
- `Zones:FindZoneAtPosition(position)` -> `zoneName, zoneData`
- `Zones:GetZonesIntersectingBounds(bounds)` -> `{zoneName}`
- `Zones:GetZonesIntersectingSphere(center, radius)` -> `{zoneName}`
- `Zones:GetZonesIntersectingZone(zoneName)` -> `{zoneName}`

### Validation and schema
- `Zones:NormalizeZoneData(zoneData)` -> `zoneData`
- `Zones:ValidateZone(zoneData)` -> `{string}`
- `Zones:NormalizeSchema(schema)` -> `{schema}`
- `Zones:GetAttributeSchema()` -> `{schema}`
- `Zones:SetAttributeSchema(schema)`
- `Zones:ValidateAttributeValue(attrDef, value)` -> `boolean`
- `Zones:GetZoneAttributes(zoneName)` -> `{key=value}`
- `Zones:SetZoneAttribute(zoneName, key, value)` -> `boolean`

### Transitions and tracking (non-exclusive)
- `Zones:ComputeZoneTransitions(prevZones, nextZones)` -> `entered, exited, stayed`
- `Zones:TrackPosition(state, position)` -> `entered, exited, stayed, state`
- `Zones:BindOnEnter(zoneName, callback)`
- `Zones:BindOnExit(zoneName, callback)`
- `Zones:BindOnStay(zoneName, callback)`

`BindOnEnter/Exit/Stay` accepts either:
- `zoneName, callback` for a specific zone, or
- `callback` alone for global callbacks.

Callback signature: `callback(subject, zoneName, zoneData)`

### Exclusive tracking (most nested zone only)
- `Zones:BindOnEnterExclusive(zoneName, callback)`
- `Zones:BindOnExitExclusive(zoneName, callback)`
- `Zones:PlayerEnterZone(zoneName, callback)`
- `Zones:PlayerLeaveZone(zoneName, callback)`
- `Zones:TrackExclusive(state, position)` -> `nextActive, prevActive, state`
- `Zones:UpdateSubjectExclusive(subject, position)` -> `nextActive, prevActive`

`PlayerEnterZone` and `PlayerLeaveZone` are convenience wrappers that pass:
`callback(player, zoneData, zonesTable)`.

### Subject updates
- `Zones:UpdateSubject(subject, position)` -> `entered, exited, stayed`
- `Zones:RemoveSubject(subject)`

### Automatic player tracking
- `Zones:StartTrackingPlayers(options)` -> `stopFn`
- `Zones:StopTrackingPlayers()`

Options:
- `exclusive` (default `true`): only the most nested zone fires.
- `interval` (seconds): custom tick rate.
- `getPosition(player)` -> `Vector3 | nil`: override position source.

### Serialization
- `Zones:Serialize()` -> `{AttributeSchema, Zones}`
- `Zones:Deserialize(data)`
- `Zones:Clone()` -> new Zones table

## Tips
- Keep MinY/MaxY tight to improve precision.
- Use `exclusive = true` for clean nested-zone behavior.
- Use `ZIndex` to prioritize overlapping zones.

## Troubleshooting
- **No props showing**: Click `Reload Props`.
- **Zones not saving**: Ensure you click `Save Zones` and then save the Roblox place.
- **Names hidden**: Toggle `Names: On`.

---

If you want additions to this wiki (workflow diagrams, more examples, or FAQ), list them and I will expand this document.
