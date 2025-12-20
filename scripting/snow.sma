#include <amxmodx>
#include <engine>
#include <fakemeta>
#include <reapi>
#include <fun>

#define PLUGIN_NAME "Custom Snow"
#define PLUGIN_VERSION "1.3.1"
#define PLUGIN_AUTHOR "MirGame"

#define TASK 100

new g_iSprite, bool:g_iEnableMode = false, boo:g_iEnableGodMode[33] = false;

enum _:eSnowData {
	eOrigin[3]
}
new g_iSnowSize, Array:g_aSnow, g_iEditSnow[33];

new const MAIN_MENU[] = "MainMenuId", 
SETTINGS_MENU[] = "SettingsMenuId";

public plugin_precache() {
	g_iSprite = engfunc(EngFunc_PrecacheModel, "sprites/blueflare2.spr");

	register_plugin(PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR);
	register_menucmd(register_menuid(MAIN_MENU), (1<<0|1<<1|1<<2|1<<3|1<<9), "Handle_MainMenu");
	register_menucmd(register_menuid(SETTINGS_MENU), (1<<0|1<<1|1<<2|1<<3|1<<4|1<<5|1<<6|1<<7|1<<8|1<<9), "Handle_SettingsMenu");
	register_clcmd("snow_menu", "cmd_menu", ADMIN_RCON);

	g_aSnow = ArrayCreate(eSnowData, 0);
	LoadData();
}

public cmd_menu(id) {
	Menu(id);
}

Menu(id) {
	new szMenu[512], iKeys = (1<<0|1<<2|1<<3|1<<9), 
	iLen = formatex(szMenu, charsmax(szMenu), "\yГлавное меню^n^n");

	iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "\y1 \wУстановить^n");
	if(g_iSnowSize) {
		iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "\y2 \wРедактировать^n");
		iKeys |= (1<<1);
	}
	else iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "\d2 Редактировать^n");

	iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "^n\y3 \r%s \wснег^n", g_iEnableMode ? "Выключить" : "Включить");
	iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "^n\y4 \r%s \wбессмертие и полёт^n", is_godmod(id) ? "Выключить" : "Включить");
	formatex(szMenu[iLen], charsmax(szMenu) - iLen, "^n\y0 \rВыход");
	show_menu(id, iKeys, szMenu, -1, MAIN_MENU);
}

public Handle_MainMenu(id, iKey) {
	switch(iKey) {
		case 0: {
			new iOrigin[3];
			pev(id, pev_origin, iOrigin);
			SetSnow(iOrigin);
			Menu(id);
		}
		case 1: {
			Setting(id, g_iEditSnow[id] = 0);
		}
		case 2: {
			g_iEnableMode = !g_iEnableMode;
			Menu(id);
		}
		case 3: {
			g_iEnableGodMode[id] = !g_iEnableGodMode[id];
			set_user_noclip(id, g_iEnableGodMode[id]);
			set_user_godmode(id, g_iEnableGodMode[id]);
			Menu(id);
		}
		case 9: {
			return;
		}
	}
}

Setting(id, iPos) {
	if(iPos < 0) Menu(id);
	new iOrigin[3]; ArrayGetArray(g_aSnow, g_iEditSnow[id], iOrigin);

	new szMenu[512], iKeys = (1<<0|1<<1|1<<2|1<<3|1<<8|1<<9), 
	iLen = formatex(szMenu, charsmax(szMenu), "\yМеню редактирования \w[\r%d\w|\r%d\w]^n^n", iPos + 1, g_iSnowSize);

	iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "\y1 \wКоординаты \r[%d %d %d]^n", iOrigin[0], iOrigin[1], iOrigin[2]);
	iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "\y2 \wУдалить^n");

	if(iPos + 1 < g_iSnowSize) {
		iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "^n\y8 \rДалее");
		iKeys |= (1<<7);
	}
	iLen += formatex(szMenu[iLen], charsmax(szMenu) - iLen, "^n\y9 \rНазад");
	formatex(szMenu[iLen], charsmax(szMenu) - iLen, "^n\y0 \rВыход");
	show_menu(id, iKeys, szMenu, -1, SETTINGS_MENU);
}

public Handle_SettingsMenu(id, iKey) {
	switch(iKey) {
		case 0: {
			new vecOrigin[3];
			pev(id, pev_origin, vecOrigin);
			ArraySetArray(g_aSnow, g_iEditSnow[id], vecOrigin);
			Setting(id, g_iEditSnow[id]);
		}
		case 1: {
			RemoveSnow(g_iEditSnow[id]);
			Menu(id);
		}
		case 7: {
			Setting(id, ++g_iEditSnow[id]);
		}
		case 8: {
			Setting(id, --g_iEditSnow[id]);
		}
		case 9: {
			return;
		}
	}
}

SetSnow(iOrigin[3]) {
	ArrayPushArray(g_aSnow, iOrigin);
	g_iSnowSize = ArraySize(g_aSnow);
	set_task(1.0, "snow", TASK+g_iSnowSize-1, _, _, "b");
	SaveData();
}

RemoveSnow(item) {
	ArrayDeleteItem(g_aSnow, item);
	g_iSnowSize = ArraySize(g_aSnow);
	remove_task(TASK-item);
	SaveData();
}

public snow(id) {
	if(g_iEnableMode == false) return;
	id -= TASK;
	new Float:vecOrigin[3],
	iLife = 10, 
	iRandomVelocity = 100, 
	pSprite = g_iSprite, 
	iCount = 100, 
	iScale = 2, 
	iVelocityAlongVector = 100;
	
	ArrayGetArray(g_aSnow, id, vecOrigin);
	CREATE_SPRITETRAIL(vecOrigin, pSprite, iCount, iLife, iScale, iVelocityAlongVector, iRandomVelocity);
}

is_godmod(id) {
	g_iEnableGodMode[id] = get_user_godmode(id);
	return g_iEnableGodMode[id];
}

public LoadData() {
	new szFile[128], szMap[32];
	get_mapname(szMap, 31);
	get_localinfo("amxx_datadir", szFile, 127);
	format(szFile, 127, "%s/snow.ini", szFile);
	
	if(!file_exists(szFile)) {
		return;
	}
	
	new szData[256];
	new iFile = fopen(szFile, "rt");
	
	new bool:bFoundMap = false;
	
	while(!feof(iFile)) {
		fgets(iFile, szData, 255);
		trim(szData);
		
		if(!szData[0] || szData[0] == ';') {
			continue;
		}
		
		if(equal(szData, szMap)) {
			bFoundMap = true;
			continue;
		}
		
		if(bFoundMap) {
			if(contain(szData, "snow:") != -1) {
				replace(szData, 255, "snow:", "");
				
				new szX[16], szY[16], szZ[16];
				parse(szData, szX, 15, szY, 15, szZ, 15);
				
				new Float:vOrigin[3];
				vOrigin[0] = str_to_float(szX);
				vOrigin[1] = str_to_float(szY);
				vOrigin[2] = str_to_float(szZ);
				
				SetSnow(vOrigin);
			}
			else if(equal(szData, "end")) {
				break;
			}
		}
	}
	
	fclose(iFile);
}

public SaveData() {
	new szFile[128], szMap[32];
	get_mapname(szMap, 31);
	get_localinfo("amxx_datadir", szFile, 127);
	format(szFile, 127, "%s/snow.ini", szFile);
	
	if(!file_exists(szFile)) {
		write_file(szFile, "; Snow Data File");
		write_file(szFile, "; Format: mapname");
		write_file(szFile, "; snow: x y z");
		write_file(szFile, "; end");
		write_file(szFile, "");
	}
	
	new szData[256], Array:aFileLines = ArrayCreate(128);
	new iFile = fopen(szFile, "rt");
	
	new bool:bInMapSection = false;
	new bool:bMapExists = false;
	
	while(!feof(iFile)) {
		fgets(iFile, szData, 255);
		trim(szData);
		
		if(equal(szData, szMap)) {
			bInMapSection = true;
			bMapExists = true;
			ArrayPushString(aFileLines, szData);
			continue;
		}
		
		if(bInMapSection) {
			if(equal(szData, "end")) {
				bInMapSection = false;
			}
			continue;
		}
		
		ArrayPushString(aFileLines, szData);
	}
	fclose(iFile);
	
	iFile = fopen(szFile, "wt");
	
	for(new i = 0; i < ArraySize(aFileLines); i++) {
		ArrayGetString(aFileLines, i, szData, 255);
		fprintf(iFile, "%s^n", szData);
		
		if(equal(szData, szMap)) {
			for(new j = 0; j < ArraySize(g_aSnow); j++) {
				new Float:vOrigin[3];
				ArrayGetArray(g_aSnow, j, vOrigin);
				
				fprintf(iFile, "snow: %f %f %f^n",
					vOrigin[0], vOrigin[1], vOrigin[2])
			}
			
			fprintf(iFile, "end^n");
		}
	}
	
	if(!bMapExists) {
		fprintf(iFile, "^n%s^n", szMap);
		
		for(new j = 0; j < ArraySize(g_aSnow); j++) {
			new Float:vOrigin[3];
			ArrayGetArray(g_aSnow, j, vOrigin);
			
			fprintf(iFile, "snow: %d %d %d^n",
				vOrigin[0], vOrigin[1], vOrigin[2])
		}
		
		fprintf(iFile, "end^n");
	}
	
	fclose(iFile);
	ArrayDestroy(aFileLines);
}

stock CREATE_SPRITETRAIL(Float:vecOrigin[3], pSprite, iCount, iLife, iScale, iVelocityAlongVector, iRandomVelocity) {
	engfunc(EngFunc_MessageBegin, MSG_PVS, SVC_TEMPENTITY, vecOrigin, 0);
	write_byte(TE_SPRITETRAIL);
	engfunc(EngFunc_WriteCoord, vecOrigin[0]); // start
	engfunc(EngFunc_WriteCoord, vecOrigin[1]);
	engfunc(EngFunc_WriteCoord, vecOrigin[2]);
	engfunc(EngFunc_WriteCoord, vecOrigin[0]); // end
	engfunc(EngFunc_WriteCoord, vecOrigin[1]);
	engfunc(EngFunc_WriteCoord, vecOrigin[2]);
	write_short(pSprite);
	write_byte(iCount);
	write_byte(iLife); // 0.1's
	write_byte(iScale);
	write_byte(iVelocityAlongVector);
	write_byte(iRandomVelocity);
	message_end(); 
}
