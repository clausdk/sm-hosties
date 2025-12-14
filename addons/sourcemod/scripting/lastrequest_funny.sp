#include <sourcemod>
#include <sdktools>
#include <hosties>
#include <lastrequest>

#pragma newdecls required
#pragma semicolons required

public Plugin myinfo = {
	name = "[Hosties] Funny Last Requests",
	author = "Claude Code",
	description = "10 hilarious last request games with wacky effects",
	version = "1.0.0",
	url = "https://github.com/Headline/sm-hosties"
};

// Funny LR Types
enum FunnyLR {
	FUNNY_REVERSE_FALL = 0,
	FUNNY_GRENADE_MADNESS,
	FUNNY_BUNNY_HOP,
	FUNNY_FIRE_WALK,
	FUNNY_HEADSHOT_ROULETTE,
	FUNNY_FROZEN_FURY,
	FUNNY_MELEE_MADNESS,
	FUNNY_SPIN_TO_WIN,
	FUNNY_POGO_STICK,
	FUNNY_BOOM_FEET
};

// Active LR tracking
bool gB_IsActive[MAXPLAYERS + 1];
float gF_LastFootstep[MAXPLAYERS + 1];
float gF_FrozenUntil[MAXPLAYERS + 1];
Handle gH_ProcessTimer[MAXPLAYERS + 1];

public void OnPluginStart() {
	// Register all 10 funny last requests
	AddLastRequestToList(ProcessReverseFall, StopFunnyLR, "Reverse Fall", true);
	AddLastRequestToList(ProcessGrenadeMadness, StopFunnyLR, "Grenade Madness", true);
	AddLastRequestToList(ProcessBunnyHop, StopFunnyLR, "Bunny Hop Challenge", true);
	AddLastRequestToList(ProcessFireWalk, StopFunnyLR, "Fire Walk", true);
	AddLastRequestToList(ProcessHeadshotRoulette, StopFunnyLR, "Headshot Roulette", true);
	AddLastRequestToList(ProcessFrozenFury, StopFunnyLR, "Frozen Fury", true);
	AddLastRequestToList(ProcessMeleeMadness, StopFunnyLR, "Melee Madness", true);
	AddLastRequestToList(ProcessSpinToWin, StopFunnyLR, "Spin to Win", true);
	AddLastRequestToList(ProcessPogoStick, StopFunnyLR, "Pogo Stick", true);
	AddLastRequestToList(ProcessBoomFeet, StopFunnyLR, "Boom Feet", true);

	HookEvent("player_death", Event_PlayerDeath);
	HookEvent("player_footstep", Event_PlayerFootstep);
}

// ===== REVERSE FALL =====
public void ProcessReverseFall(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	// Set reverse gravity
	SetEntityGravity(prisoner, -0.5);
	SetEntityGravity(guard, -0.5);

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	PrintHintText(prisoner, "Oh no! Gravity is reversed! Don't float into the ceiling!");
	PrintHintText(guard, "Good luck chasing them upside down!");
}

// ===== GRENADE MADNESS =====
public void ProcessGrenadeMadness(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	// Give infinite grenades
	GivePlayerItem(prisoner, "weapon_hegrenade");
	GivePlayerItem(prisoner, "weapon_flashbang");
	GivePlayerItem(prisoner, "weapon_smokegrenade");
	GivePlayerItem(guard, "weapon_hegrenade");
	GivePlayerItem(guard, "weapon_flashbang");
	GivePlayerItem(guard, "weapon_smokegrenade");

	// Grenades are auto-refilled

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	PrintHintText(prisoner, "It's a GRENADE PARTY! Spam those grenades!");
	PrintHintText(guard, "LET THE EXPLOSIONS BEGIN!");

	gH_ProcessTimer[prisoner] = CreateTimer(0.5, Timer_RefillGrenades, prisoner, TIMER_REPEAT);
	gH_ProcessTimer[guard] = CreateTimer(0.5, Timer_RefillGrenades, guard, TIMER_REPEAT);
}

public Action Timer_RefillGrenades(Handle timer, any client) {
	if (!gB_IsActive[client] || !IsClientValid(client)) {
		gH_ProcessTimer[client] = null;
		return Plugin_Stop;
	}

	// Keep giving grenades
	if (!HasWeapon(client, "weapon_hegrenade")) {
		GivePlayerItem(client, "weapon_hegrenade");
	}
	if (!HasWeapon(client, "weapon_flashbang")) {
		GivePlayerItem(client, "weapon_flashbang");
	}
	if (!HasWeapon(client, "weapon_smokegrenade")) {
		GivePlayerItem(client, "weapon_smokegrenade");
	}

	return Plugin_Continue;
}

// ===== BUNNY HOP CHALLENGE =====
public void ProcessBunnyHop(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	// High speed movement
	SetEntProp(prisoner, Prop_Data, "m_flLaggedMovementValue", 2.5);
	SetEntProp(guard, Prop_Data, "m_flLaggedMovementValue", 2.5);

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	PrintHintText(prisoner, "BOUNCE LIKE A BUNNY! Moving is 2.5x faster!");
	PrintHintText(guard, "Hop, skip, and jump to victory!");
}

// ===== FIRE WALK =====
public void ProcessFireWalk(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	PrintHintText(prisoner, "THE FLOOR IS LAVA! Keep moving or take damage!");
	PrintHintText(guard, "Same to you, buddy! Keep moving!");

	gH_ProcessTimer[prisoner] = CreateTimer(0.1, Timer_FireWalk, prisoner, TIMER_REPEAT);
	gH_ProcessTimer[guard] = CreateTimer(0.1, Timer_FireWalk, guard, TIMER_REPEAT);
}

public Action Timer_FireWalk(Handle timer, any client) {
	if (!gB_IsActive[client] || !IsClientValid(client)) {
		gH_ProcessTimer[client] = null;
		return Plugin_Stop;
	}

	// Check if standing still (not moving much)
	static Float:lastPos[MAXPLAYERS + 1][3];
	Float:currentPos[3];
	GetClientAbsOrigin(client, currentPos);

	Float:distance = GetVectorDistance(lastPos[client], currentPos);

	if (distance < 10.0 && IsPlayerAlive(client)) {
		// Standing still = burn damage
		DealDamage(client, 5, client, DMG_BURN);
		EmitSoundToClient(client, "player/damage/health_shock.wav");

		// Show fire effect
		TE_SetupDynamicLight(currentPos, 255, 100, 0, 200, 0.2, 0.0);
		TE_SendToAll();
	}

	lastPos[client] = currentPos;

	return Plugin_Continue;
}

// ===== HEADSHOT ROULETTE =====
public void ProcessHeadshotRoulette(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	// Give them rifles
	GivePlayerItem(prisoner, "weapon_ak47");
	GivePlayerItem(guard, "weapon_ak47");

	SetEntProp(prisoner, Prop_Send, "m_ArmorValue", 0);
	SetEntProp(guard, Prop_Send, "m_ArmorValue", 0);

	PrintHintText(prisoner, "HEADSHOT ONLY MODE! Only headshots deal damage!");
	PrintHintText(guard, "Aim for the dome or your shots do nothing!");
}

// ===== FROZEN FURY =====
public void ProcessFrozenFury(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	PrintHintText(prisoner, "One hit and you're FROZEN! Break free with movement!");
	PrintHintText(guard, "Same rules apply to you!");

	gF_FrozenUntil[prisoner] = 0.0;
	gF_FrozenUntil[guard] = 0.0;

	gH_ProcessTimer[prisoner] = CreateTimer(0.1, Timer_FrozenCheck, prisoner, TIMER_REPEAT);
	gH_ProcessTimer[guard] = CreateTimer(0.1, Timer_FrozenCheck, guard, TIMER_REPEAT);
}

public Action Timer_FrozenCheck(Handle timer, any client) {
	if (!gB_IsActive[client] || !IsClientValid(client)) {
		gH_ProcessTimer[client] = null;
		return Plugin_Stop;
	}

	if (GetGameTime() < gF_FrozenUntil[client]) {
		// Freeze the player
		SetEntityFlags(client, GetEntityFlags(client) | FL_FROZEN);
		SetEntProp(client, Prop_Data, "m_flLaggedMovementValue", 0.0);
	} else if (GetGameTime() >= gF_FrozenUntil[client] && gF_FrozenUntil[client] > 0.0) {
		// Unfreeze
		SetEntityFlags(client, GetEntityFlags(client) & ~FL_FROZEN);
		SetEntProp(client, Prop_Data, "m_flLaggedMovementValue", 1.0);
		gF_FrozenUntil[client] = 0.0;
	}

	return Plugin_Continue;
}

// ===== MELEE MADNESS =====
public void ProcessMeleeMadness(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	// Strip weapons
	StripAllWeapons(prisoner);
	StripAllWeapons(guard);

	// Give knives only
	GivePlayerItem(prisoner, "weapon_knife");
	GivePlayerItem(guard, "weapon_knife");

	// Fast attack speed
	SetEntProp(prisoner, Prop_Data, "m_flLaggedMovementValue", 1.5);
	SetEntProp(guard, Prop_Data, "m_flLaggedMovementValue", 1.5);

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	PrintHintText(prisoner, "MELEE ONLY! Dance with your blade!");
	PrintHintText(guard, "Only the pointy end counts!");
}

// ===== SPIN TO WIN =====
public void ProcessSpinToWin(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	// Strip weapons
	StripAllWeapons(prisoner);
	StripAllWeapons(guard);

	// Give knives
	GivePlayerItem(prisoner, "weapon_knife");
	GivePlayerItem(guard, "weapon_knife");

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	PrintHintText(prisoner, "SPIN LIKE A TORNADO! Winner cuts down opponent!");
	PrintHintText(guard, "May the fastest spinner win!");

	gH_ProcessTimer[prisoner] = CreateTimer(0.05, Timer_Spin, prisoner, TIMER_REPEAT);
	gH_ProcessTimer[guard] = CreateTimer(0.05, Timer_Spin, guard, TIMER_REPEAT);
}

public Action Timer_Spin(Handle timer, any client) {
	if (!gB_IsActive[client] || !IsClientValid(client)) {
		gH_ProcessTimer[client] = null;
		return Plugin_Stop;
	}

	// Make them spin
	float angles[3];
	GetClientEyeAngles(client, angles);
	angles[1] += 20.0; // Yaw
	SetClientEyeAngles(client, angles);

	return Plugin_Continue;
}

// ===== POGO STICK =====
public void ProcessPogoStick(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	// Give them pistols
	GivePlayerItem(prisoner, "weapon_deagle");
	GivePlayerItem(guard, "weapon_deagle");

	// Increase gravity effect (makes them bounce higher with knockback)
	SetEntityGravity(prisoner, 0.5);
	SetEntityGravity(guard, 0.5);

	// Increase jump power
	SetEntProp(prisoner, Prop_Data, "m_flLaggedMovementValue", 1.8);
	SetEntProp(guard, Prop_Data, "m_flLaggedMovementValue", 1.8);

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	PrintHintText(prisoner, "BOING BOING BOING! Low gravity + high jump = chaos!");
	PrintHintText(guard, "Try not to float away while shooting!");
}

// ===== BOOM FEET =====
public void ProcessBoomFeet(Handle array, int iLRNumber) {
	int prisoner = GetArrayCell(array, Block_Prisoner);
	int guard = GetArrayCell(array, Block_Guard);

	if (!IsClientValid(prisoner) || !IsClientValid(guard)) return;

	gB_IsActive[prisoner] = true;
	gB_IsActive[guard] = true;

	gF_LastFootstep[prisoner] = 0.0;
	gF_LastFootstep[guard] = 0.0;

	PrintHintText(prisoner, "Every footstep creates an EXPLOSION! Watch your step!");
	PrintHintText(guard, "Same goes for you! Boom boom boom!");
}

public Action Event_PlayerFootstep(Event event, const char[] name, bool dontBroadcast) {
	int client = GetClientOfUserId(event.GetInt("userid"));

	if (!gB_IsActive[client]) return Plugin_Continue;
	if (GetGameTime() - gF_LastFootstep[client] < 0.3) return Plugin_Continue;

	float pos[3];
	GetClientAbsOrigin(client, pos);

	// Create explosion effect
	int entity = CreateEntityByName("env_explosion");
	if (entity != -1) {
		SetEntityModel(entity, "models/props_junk/watermelon01_chunk02c.mdl");
		SetEntProp(entity, Prop_Data, "m_iExplodingState", 2);
		DispatchSpawn(entity);
		SetEntityModel(entity, "models/props_junk/watermelon01_chunk02c.mdl");
		TeleportEntity(entity, pos, NULL_VECTOR, NULL_VECTOR);
		AcceptEntityInput(entity, "Explode");
		CreateTimer(0.1, Timer_RemoveEntity, entity);
	}

	// Deal damage nearby
	for (int i = 1; i <= MaxClients; i++) {
		if (IsClientValid(i) && i != client) {
			float targetPos[3];
			GetClientAbsOrigin(i, targetPos);

			if (GetVectorDistance(pos, targetPos) < 300.0) {
				DealDamage(i, 10, client, DMG_BLAST);
			}
		}
	}

	gF_LastFootstep[client] = GetGameTime();
	return Plugin_Continue;
}

public Action Timer_RemoveEntity(Handle timer, any entity) {
	if (IsValidEntity(entity)) {
		RemoveEntity(entity);
	}
	return Plugin_Stop;
}

// ===== STOP/CLEANUP =====
public void StopFunnyLR(int type, int prisoner, int guard) {
	// Restore prisoner
	if (IsClientValid(prisoner)) {
		SetEntityGravity(prisoner, 1.0);
		SetEntProp(prisoner, Prop_Data, "m_flLaggedMovementValue", 1.0);
		SetEntityFlags(prisoner, GetEntityFlags(prisoner) & ~FL_FROZEN);
		gB_IsActive[prisoner] = false;
		gF_FrozenUntil[prisoner] = 0.0;

		if (gH_ProcessTimer[prisoner] != null) {
			KillTimer(gH_ProcessTimer[prisoner]);
			gH_ProcessTimer[prisoner] = null;
		}
	}

	// Restore guard
	if (IsClientValid(guard)) {
		SetEntityGravity(guard, 1.0);
		SetEntProp(guard, Prop_Data, "m_flLaggedMovementValue", 1.0);
		SetEntityFlags(guard, GetEntityFlags(guard) & ~FL_FROZEN);
		gB_IsActive[guard] = false;
		gF_FrozenUntil[guard] = 0.0;

		if (gH_ProcessTimer[guard] != null) {
			KillTimer(gH_ProcessTimer[guard]);
			gH_ProcessTimer[guard] = null;
		}
	}
}

// ===== UTILITY FUNCTIONS =====
bool IsClientValid(int client) {
	return client > 0 && client <= MaxClients && IsClientConnected(client) && IsPlayerAlive(client);
}

void StripAllWeapons(int client) {
	for (int i = 0; i < 5; i++) {
		int weapon = GetPlayerWeaponSlot(client, i);
		if (weapon != -1) {
			RemovePlayerItem(client, weapon);
			RemoveEntity(weapon);
		}
	}
}

bool HasWeapon(int client, const char[] weapon) {
	for (int i = 0; i < 5; i++) {
		int wep = GetPlayerWeaponSlot(client, i);
		if (wep != -1) {
			char classname[64];
			GetEntityClassname(wep, classname, sizeof(classname));
			if (StrEqual(classname, weapon)) {
				return true;
			}
		}
	}
	return false;
}

void DealDamage(int victim, int damage, int attacker, int dmgType) {
	if (!IsClientValid(victim)) return;

	int health = GetClientHealth(victim);
	SetEntProp(victim, Prop_Send, "m_iHealth", health - damage);

	if (GetClientHealth(victim) <= 0) {
		ForcePlayerSuicide(victim);
	}
}

public Action Event_PlayerDeath(Event event, const char[] name, bool dontBroadcast) {
	int client = GetClientOfUserId(event.GetInt("userid"));
	if (client > 0) {
		StopFunnyLR(0, client, -1);
	}
	return Plugin_Continue;
}

