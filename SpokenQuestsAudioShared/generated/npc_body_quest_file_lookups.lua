if not VoiceOver or not VoiceOver.DataModules then return end
SpokenQuestsAudioShared.QuestFileLookupByNPCBody = {
	["5961-accept"] = {
		[10181] = {
			["skybourneelf-female"] = "5961-accept-skybourneelf-female-3773",
			["nightelf-female"] = "5961-accept-nightelf-female-standard"
		}
	},
	["1220-accept"] = {
		[4947] = {
			["human-male"] = "1220-accept",
			["human-female"] = "1220-accept-human-female-warrior"
		}
	},
	["1219-complete"] = {
		[4947] = {
			["human-male"] = "1219-complete",
			["human-female"] = "1219-complete-human-female-warrior"
		}
	},
	["1219-progress"] = {
		[4947] = {
			["human-male"] = "1219-progress",
			["human-female"] = "1219-progress-human-female-warrior"
		}
	},
	["6701-complete"] = {
		[6766] = {
			["human-male"] = "6701-complete",
			["human-female"] = "6701-complete-human-female-warrior"
		}
	},
	["6701-progress"] = {
		[6766] = {
			["human-male"] = "6701-progress",
			["human-female"] = "6701-progress-human-female-warrior"
		}
	},
	["5321-complete"] = {
		[11219] = {
			["nightelf-male"] = "5321-complete-nightelf-male-standard",
			["nightelf-female"] = "5321-complete"
		}
	},
	["5321-progress"] = {
		[11219] = {
			["nightelf-male"] = "5321-progress-nightelf-male-standard",
			["nightelf-female"] = "5321-progress"
		}
	},
	["8873-accept"] = {
		[15891] = {
			["tauren-male"] = "8873-accept",
			["tauren-female"] = "8873-accept-tauren-female-shaman"
		}
	},
	["8874-accept"] = {
		[15891] = {
			["tauren-male"] = "8874-accept",
			["tauren-female"] = "8874-accept-tauren-female-shaman"
		}
	},
	["8875-accept"] = {
		[15891] = {
			["tauren-male"] = "8875-accept",
			["tauren-female"] = "8875-accept-tauren-female-shaman"
		}
	},
	["8870-accept"] = {
		[15892] = {
			["nightelf-male"] = "8870-accept",
			["nightelf-female"] = "8870-accept-nightelf-female-priestess"
		}
	},
	["8871-accept"] = {
		[15892] = {
			["nightelf-male"] = "8871-accept",
			["nightelf-female"] = "8871-accept-nightelf-female-priestess"
		}
	},
	["8872-accept"] = {
		[15892] = {
			["nightelf-male"] = "8872-accept",
			["nightelf-female"] = "8872-accept-nightelf-female-priestess"
		}
	},
	["9259-complete"] = {
		[16399] = {
			["human-male"] = "9259-complete",
			["human-female"] = "9259-complete-human-female-standard"
		}
	},
	["9259-progress"] = {
		[16399] = {
			["human-male"] = "9259-progress",
			["human-female"] = "9259-progress-human-female-standard"
		}
	},
	["8842-complete"] = {
		[15739] = {
			["tauren-male"] = "8842-complete",
			["tauren-female"] = "8842-complete-tauren-female-standard"
		}
	},
	["8843-complete"] = {
		[15739] = {
			["tauren-male"] = "8843-complete",
			["tauren-female"] = "8843-complete-tauren-female-standard"
		}
	},
	["8842-progress"] = {
		[15739] = {
			["tauren-male"] = "8842-progress",
			["tauren-female"] = "8842-progress-tauren-female-standard"
		}
	},
	["8843-progress"] = {
		[15739] = {
			["tauren-male"] = "8843-progress",
			["tauren-female"] = "8843-progress-tauren-female-standard"
		}
	},
	["8830-complete"] = {
		[15731] = {
			["nightelf-male"] = "8830-complete",
			["nightelf-female"] = "8830-complete-nightelf-female-standard"
		}
	},
	["8831-complete"] = {
		[15731] = {
			["nightelf-male"] = "8831-complete",
			["nightelf-female"] = "8831-complete-nightelf-female-standard"
		}
	},
	["8830-progress"] = {
		[15731] = {
			["nightelf-male"] = "8830-progress",
			["nightelf-female"] = "8830-progress-nightelf-female-standard"
		}
	},
	["8831-progress"] = {
		[15731] = {
			["nightelf-male"] = "8831-progress",
			["nightelf-female"] = "8831-progress-nightelf-female-standard"
		}
	},
	["8838-complete"] = {
		[15733] = {
			["gnome-male"] = "8838-complete",
			["gnome-female"] = "8838-complete-gnome-female-standard"
		}
	},
	["8839-complete"] = {
		[15733] = {
			["gnome-male"] = "8839-complete",
			["gnome-female"] = "8839-complete-gnome-female-standard"
		}
	},
	["8838-progress"] = {
		[15733] = {
			["gnome-male"] = "8838-progress",
			["gnome-female"] = "8838-progress-gnome-female-standard"
		}
	},
	["8839-progress"] = {
		[15733] = {
			["gnome-male"] = "8839-progress",
			["gnome-female"] = "8839-progress-gnome-female-standard"
		}
	},
	["8834-complete"] = {
		[15734] = {
			["dwarf-male"] = "8834-complete",
			["dwarf-female"] = "8834-complete-dwarf-female-guard"
		}
	},
	["8835-complete"] = {
		[15734] = {
			["dwarf-male"] = "8835-complete",
			["dwarf-female"] = "8835-complete-dwarf-female-guard"
		}
	},
	["8834-progress"] = {
		[15734] = {
			["dwarf-male"] = "8834-progress",
			["dwarf-female"] = "8834-progress-dwarf-female-guard"
		}
	},
	["8835-progress"] = {
		[15734] = {
			["dwarf-male"] = "8835-progress",
			["dwarf-female"] = "8835-progress-dwarf-female-guard"
		}
	},
	["8836-complete"] = {
		[15735] = {
			["human-male"] = "8836-complete",
			["human-female"] = "8836-complete-human-female-standard"
		}
	},
	["8837-complete"] = {
		[15735] = {
			["human-male"] = "8837-complete",
			["human-female"] = "8837-complete-human-female-standard"
		}
	},
	["8836-progress"] = {
		[15735] = {
			["human-male"] = "8836-progress",
			["human-female"] = "8836-progress-human-female-standard"
		}
	},
	["8837-progress"] = {
		[15735] = {
			["human-male"] = "8837-progress",
			["human-female"] = "8837-progress-human-female-standard"
		}
	},
	["8840-complete"] = {
		[15736] = {
			["orc-male"] = "8840-complete",
			["orc-female"] = "8840-complete-orc-female-standard"
		}
	},
	["8841-complete"] = {
		[15736] = {
			["orc-male"] = "8841-complete",
			["orc-female"] = "8841-complete-orc-female-standard"
		}
	},
	["8840-progress"] = {
		[15736] = {
			["orc-male"] = "8840-progress",
			["orc-female"] = "8840-progress-orc-female-standard"
		}
	},
	["8841-progress"] = {
		[15736] = {
			["orc-male"] = "8841-progress",
			["orc-female"] = "8841-progress-orc-female-standard"
		}
	},
	["8844-complete"] = {
		[15737] = {
			["troll-male"] = "8844-complete",
			["troll-female"] = "8844-complete-troll-female-laidback"
		}
	},
	["8845-complete"] = {
		[15737] = {
			["troll-male"] = "8845-complete",
			["troll-female"] = "8845-complete-troll-female-laidback"
		}
	},
	["8844-progress"] = {
		[15737] = {
			["troll-male"] = "8844-progress",
			["troll-female"] = "8844-progress-troll-female-laidback"
		}
	},
	["8845-progress"] = {
		[15737] = {
			["troll-male"] = "8845-progress",
			["troll-female"] = "8845-progress-troll-female-laidback"
		}
	},
	["8832-complete"] = {
		[15738] = {
			["scourge-male"] = "8832-complete",
			["scourge-female"] = "8832-complete-scourge-female-warrior"
		}
	},
	["8833-complete"] = {
		[15738] = {
			["scourge-male"] = "8833-complete",
			["scourge-female"] = "8833-complete-scourge-female-warrior"
		}
	},
	["8832-progress"] = {
		[15738] = {
			["scourge-male"] = "8832-progress",
			["scourge-female"] = "8832-progress-scourge-female-warrior"
		}
	},
	["8833-progress"] = {
		[15738] = {
			["scourge-male"] = "8833-progress",
			["scourge-female"] = "8833-progress-scourge-female-warrior"
		}
	},
	["9319-accept"] = {
		[16788] = {
			["dwarf-male"] = "9319-accept-dwarf-male-standard",
			["troll-male"] = "9319-accept-troll-male-shaman",
			["human-female"] = "9319-accept-human-female-standard",
			["tauren-female"] = "9319-accept"
		}
	},
	["9322-accept"] = {
		[16788] = {
			["dwarf-male"] = "9322-accept-dwarf-male-standard",
			["troll-male"] = "9322-accept-troll-male-shaman",
			["human-female"] = "9322-accept-human-female-standard",
			["tauren-female"] = "9322-accept"
		}
	},
	["9323-accept"] = {
		[16788] = {
			["dwarf-male"] = "9323-accept-dwarf-male-standard",
			["troll-male"] = "9323-accept-troll-male-shaman",
			["human-female"] = "9323-accept-human-female-standard",
			["tauren-female"] = "9323-accept"
		}
	},
	["9386-accept"] = {
		[16788] = {
			["dwarf-male"] = "9386-accept-dwarf-male-standard",
			["troll-male"] = "9386-accept-troll-male-shaman",
			["human-female"] = "9386-accept-human-female-standard",
			["tauren-female"] = "9386-accept"
		}
	},
	["9319-complete"] = {
		[16788] = {
			["dwarf-male"] = "9319-complete-dwarf-male-standard",
			["troll-male"] = "9319-complete-troll-male-shaman",
			["human-female"] = "9319-complete-human-female-standard",
			["tauren-female"] = "9319-complete"
		}
	},
	["9322-complete"] = {
		[16788] = {
			["dwarf-male"] = "9322-complete-dwarf-male-standard",
			["troll-male"] = "9322-complete-troll-male-shaman",
			["human-female"] = "9322-complete-human-female-standard",
			["tauren-female"] = "9322-complete"
		}
	},
	["9323-complete"] = {
		[16788] = {
			["dwarf-male"] = "9323-complete-dwarf-male-standard",
			["troll-male"] = "9323-complete-troll-male-shaman",
			["human-female"] = "9323-complete-human-female-standard",
			["tauren-female"] = "9323-complete"
		}
	},
	["9386-complete"] = {
		[16788] = {
			["dwarf-male"] = "9386-complete-dwarf-male-standard",
			["troll-male"] = "9386-complete-troll-male-shaman",
			["human-female"] = "9386-complete-human-female-standard",
			["tauren-female"] = "9386-complete"
		}
	},
	["9388-complete"] = {
		[16788] = {
			["dwarf-male"] = "9388-complete-dwarf-male-standard",
			["troll-male"] = "9388-complete-troll-male-shaman",
			["human-female"] = "9388-complete-human-female-standard",
			["tauren-female"] = "9388-complete"
		}
	},
	["9389-complete"] = {
		[16788] = {
			["dwarf-male"] = "9389-complete-dwarf-male-standard",
			["troll-male"] = "9389-complete-troll-male-shaman",
			["human-female"] = "9389-complete-human-female-standard",
			["tauren-female"] = "9389-complete"
		}
	},
	["9319-progress"] = {
		[16788] = {
			["dwarf-male"] = "9319-progress-dwarf-male-standard",
			["troll-male"] = "9319-progress-troll-male-shaman",
			["human-female"] = "9319-progress-human-female-standard",
			["tauren-female"] = "9319-progress"
		}
	},
	["9322-progress"] = {
		[16788] = {
			["dwarf-male"] = "9322-progress-dwarf-male-standard",
			["troll-male"] = "9322-progress-troll-male-shaman",
			["human-female"] = "9322-progress-human-female-standard",
			["tauren-female"] = "9322-progress"
		}
	},
	["9323-progress"] = {
		[16788] = {
			["dwarf-male"] = "9323-progress-dwarf-male-standard",
			["troll-male"] = "9323-progress-troll-male-shaman",
			["human-female"] = "9323-progress-human-female-standard",
			["tauren-female"] = "9323-progress"
		}
	},
	["9386-progress"] = {
		[16788] = {
			["dwarf-male"] = "9386-progress-dwarf-male-standard",
			["troll-male"] = "9386-progress-troll-male-shaman",
			["human-female"] = "9386-progress-human-female-standard",
			["tauren-female"] = "9386-progress"
		}
	},
	["9388-progress"] = {
		[16788] = {
			["dwarf-male"] = "9388-progress-dwarf-male-standard",
			["troll-male"] = "9388-progress-troll-male-shaman",
			["human-female"] = "9388-progress-human-female-standard",
			["tauren-female"] = "9388-progress"
		}
	},
	["9389-progress"] = {
		[16788] = {
			["dwarf-male"] = "9389-progress-dwarf-male-standard",
			["troll-male"] = "9389-progress-troll-male-shaman",
			["human-female"] = "9389-progress-human-female-standard",
			["tauren-female"] = "9389-progress"
		}
	},
	["271-accept"] = {
		[1156] = {
			["nightelf-female"] = "271-accept",
			["bloodelf-female"] = "271-accept-bloodelf-female"
		}
	},
	["531-complete"] = {
		[1156] = {
			["nightelf-female"] = "531-complete",
			["bloodelf-female"] = "531-complete-bloodelf-female"
		}
	},
	["531-progress"] = {
		[1156] = {
			["nightelf-female"] = "531-progress",
			["bloodelf-female"] = "531-progress-bloodelf-female"
		}
	},
	["495-accept"] = {
		[2227] = {
			["model-144-male"] = "495-accept",
			["model-144-female"] = "495-accept"
		}
	},
	["521-complete"] = {
		[2227] = {
			["model-144-male"] = "521-complete",
			["model-144-female"] = "521-complete"
		}
	},
	["521-progress"] = {
		[2227] = {
			["model-144-male"] = "521-progress",
			["model-144-female"] = "521-progress"
		}
	},
	["717-accept"] = {
		[2888] = {
			["bloodelf-male"] = "717-accept-bloodelf-male",
			["model-317-male"] = "717-accept"
		}
	},
	["732-accept"] = {
		[2888] = {
			["bloodelf-male"] = "732-accept-bloodelf-male",
			["model-317-male"] = "732-accept"
		}
	},
	["717-complete"] = {
		[2888] = {
			["bloodelf-male"] = "717-complete-bloodelf-male",
			["model-317-male"] = "717-complete"
		}
	},
	["732-complete"] = {
		[2888] = {
			["bloodelf-male"] = "732-complete-bloodelf-male",
			["model-317-male"] = "732-complete"
		}
	},
	["717-progress"] = {
		[2888] = {
			["bloodelf-male"] = "717-progress-bloodelf-male",
			["model-317-male"] = "717-progress"
		}
	},
	["732-progress"] = {
		[2888] = {
			["bloodelf-male"] = "732-progress-bloodelf-male",
			["model-317-male"] = "732-progress"
		}
	},
	["878-accept"] = {
		[3430] = {
			["model-145-male"] = "878-accept",
			["tauren-male"] = "878-accept-tauren-male-warrior"
		}
	},
	["879-accept"] = {
		[3430] = {
			["model-145-male"] = "879-accept",
			["tauren-male"] = "879-accept-tauren-male-warrior"
		}
	},
	["906-accept"] = {
		[3430] = {
			["model-145-male"] = "906-accept",
			["tauren-male"] = "906-accept-tauren-male-warrior"
		}
	},
	["5052-accept"] = {
		[3430] = {
			["model-145-male"] = "5052-accept",
			["tauren-male"] = "5052-accept-tauren-male-warrior"
		}
	},
	["878-complete"] = {
		[3430] = {
			["model-145-male"] = "878-complete",
			["tauren-male"] = "878-complete-tauren-male-warrior"
		}
	},
	["879-complete"] = {
		[3430] = {
			["model-145-male"] = "879-complete",
			["tauren-male"] = "879-complete-tauren-male-warrior"
		}
	},
	["889-complete"] = {
		[3430] = {
			["model-145-male"] = "889-complete",
			["tauren-male"] = "889-complete-tauren-male-warrior"
		}
	},
	["5042-complete"] = {
		[3430] = {
			["model-145-male"] = "5042-complete",
			["tauren-male"] = "5042-complete-tauren-male-warrior"
		}
	},
	["5043-complete"] = {
		[3430] = {
			["model-145-male"] = "5043-complete",
			["tauren-male"] = "5043-complete-tauren-male-warrior"
		}
	},
	["5044-complete"] = {
		[3430] = {
			["model-145-male"] = "5044-complete",
			["tauren-male"] = "5044-complete-tauren-male-warrior"
		}
	},
	["5045-complete"] = {
		[3430] = {
			["model-145-male"] = "5045-complete",
			["tauren-male"] = "5045-complete-tauren-male-warrior"
		}
	},
	["5046-complete"] = {
		[3430] = {
			["model-145-male"] = "5046-complete",
			["tauren-male"] = "5046-complete-tauren-male-warrior"
		}
	},
	["5052-complete"] = {
		[3430] = {
			["model-145-male"] = "5052-complete",
			["tauren-male"] = "5052-complete-tauren-male-warrior"
		}
	},
	["878-progress"] = {
		[3430] = {
			["model-145-male"] = "878-progress",
			["tauren-male"] = "878-progress-tauren-male-warrior"
		}
	},
	["879-progress"] = {
		[3430] = {
			["model-145-male"] = "879-progress",
			["tauren-male"] = "879-progress-tauren-male-warrior"
		}
	},
	["889-progress"] = {
		[3430] = {
			["model-145-male"] = "889-progress",
			["tauren-male"] = "889-progress-tauren-male-warrior"
		}
	},
	["5042-progress"] = {
		[3430] = {
			["model-145-male"] = "5042-progress",
			["tauren-male"] = "5042-progress-tauren-male-warrior"
		}
	},
	["5043-progress"] = {
		[3430] = {
			["model-145-male"] = "5043-progress",
			["tauren-male"] = "5043-progress-tauren-male-warrior"
		}
	},
	["5044-progress"] = {
		[3430] = {
			["model-145-male"] = "5044-progress",
			["tauren-male"] = "5044-progress-tauren-male-warrior"
		}
	},
	["5045-progress"] = {
		[3430] = {
			["model-145-male"] = "5045-progress",
			["tauren-male"] = "5045-progress-tauren-male-warrior"
		}
	},
	["5046-progress"] = {
		[3430] = {
			["model-145-male"] = "5046-progress",
			["tauren-male"] = "5046-progress-tauren-male-warrior"
		}
	},
	["5052-progress"] = {
		[3430] = {
			["model-145-male"] = "5052-progress",
			["tauren-male"] = "5052-progress-tauren-male-warrior"
		}
	},
	["898-accept"] = {
		[3465] = {
			["nightelf-male"] = "898-accept",
			["bloodelf-male"] = "898-accept-bloodelf-male"
		}
	},
	["945-accept"] = {
		[3584] = {
			["model-77-male"] = "945-accept",
			["model-77-female"] = "945-accept"
		}
	},
	["945-complete"] = {
		[3585] = {
			["model-77-male"] = "945-complete",
			["model-77-female"] = "945-complete"
		}
	},
	["1021-accept"] = {
		[3901] = {
			["model-77-male"] = "1021-accept",
			["model-77-female"] = "1021-accept"
		}
	},
	["1032-accept"] = {
		[3901] = {
			["model-77-male"] = "1032-accept",
			["model-77-female"] = "1032-accept"
		}
	},
	["1031-complete"] = {
		[3901] = {
			["model-77-male"] = "1031-complete",
			["model-77-female"] = "1031-complete"
		}
	},
	["1032-complete"] = {
		[3901] = {
			["model-77-male"] = "1032-complete",
			["model-77-female"] = "1032-complete"
		}
	},
	["1031-progress"] = {
		[3901] = {
			["model-77-male"] = "1031-progress",
			["model-77-female"] = "1031-progress"
		}
	},
	["1032-progress"] = {
		[3901] = {
			["model-77-male"] = "1032-progress",
			["model-77-female"] = "1032-progress"
		}
	},
	["1026-accept"] = {
		[3916] = {
			["model-77-male"] = "1026-accept",
			["model-77-female"] = "1026-accept"
		}
	},
	["1027-accept"] = {
		[3916] = {
			["model-77-male"] = "1027-accept",
			["model-77-female"] = "1027-accept"
		}
	},
	["1028-accept"] = {
		[3916] = {
			["model-77-male"] = "1028-accept",
			["model-77-female"] = "1028-accept"
		}
	},
	["1029-accept"] = {
		[3916] = {
			["model-77-male"] = "1029-accept",
			["model-77-female"] = "1029-accept"
		}
	},
	["1024-complete"] = {
		[3916] = {
			["model-77-male"] = "1024-complete",
			["model-77-female"] = "1024-complete"
		}
	},
	["1026-complete"] = {
		[3916] = {
			["model-77-male"] = "1026-complete",
			["model-77-female"] = "1026-complete"
		}
	},
	["1027-complete"] = {
		[3916] = {
			["model-77-male"] = "1027-complete",
			["model-77-female"] = "1027-complete"
		}
	},
	["1055-complete"] = {
		[3916] = {
			["model-77-male"] = "1055-complete",
			["model-77-female"] = "1055-complete"
		}
	},
	["1024-progress"] = {
		[3916] = {
			["model-77-male"] = "1024-progress",
			["model-77-female"] = "1024-progress"
		}
	},
	["1026-progress"] = {
		[3916] = {
			["model-77-male"] = "1026-progress",
			["model-77-female"] = "1026-progress"
		}
	},
	["1027-progress"] = {
		[3916] = {
			["model-77-male"] = "1027-progress",
			["model-77-female"] = "1027-progress"
		}
	},
	["1031-accept"] = {
		[3920] = {
			["model-77-male"] = "1031-accept",
			["model-77-female"] = "1031-accept"
		}
	},
	["1021-complete"] = {
		[3920] = {
			["model-77-male"] = "1021-complete",
			["model-77-female"] = "1021-complete"
		}
	},
	["1087-accept"] = {
		[4198] = {
			["nightelf-female"] = "1087-accept",
			["bloodelf-female"] = "1087-accept-bloodelf-female"
		}
	},
	["1088-accept"] = {
		[4198] = {
			["nightelf-female"] = "1088-accept",
			["bloodelf-female"] = "1088-accept-bloodelf-female"
		}
	},
	["1089-accept"] = {
		[4198] = {
			["nightelf-female"] = "1089-accept",
			["bloodelf-female"] = "1089-accept-bloodelf-female"
		}
	},
	["1087-complete"] = {
		[4198] = {
			["nightelf-female"] = "1087-complete",
			["bloodelf-female"] = "1087-complete-bloodelf-female"
		}
	},
	["1088-complete"] = {
		[4198] = {
			["nightelf-female"] = "1088-complete",
			["bloodelf-female"] = "1088-complete-bloodelf-female"
		}
	},
	["1087-progress"] = {
		[4198] = {
			["nightelf-female"] = "1087-progress",
			["bloodelf-female"] = "1087-progress-bloodelf-female"
		}
	},
	["1088-progress"] = {
		[4198] = {
			["nightelf-female"] = "1088-progress",
			["bloodelf-female"] = "1088-progress-bloodelf-female"
		}
	},
	["1133-accept"] = {
		[4456] = {
			["nightelf-female"] = "1133-accept",
			["bloodelf-female"] = "1133-accept-bloodelf-female"
		}
	},
	["1135-accept"] = {
		[4456] = {
			["nightelf-female"] = "1135-accept",
			["bloodelf-female"] = "1135-accept-bloodelf-female"
		}
	},
	["1132-complete"] = {
		[4456] = {
			["nightelf-female"] = "1132-complete",
			["bloodelf-female"] = "1132-complete-bloodelf-female"
		}
	},
	["1135-complete"] = {
		[4456] = {
			["nightelf-female"] = "1135-complete",
			["bloodelf-female"] = "1135-complete-bloodelf-female"
		}
	},
	["1135-progress"] = {
		[4456] = {
			["nightelf-female"] = "1135-progress",
			["bloodelf-female"] = "1135-progress-bloodelf-female"
		}
	},
	["3512-accept"] = {
		[5353] = {
			["model-315-male"] = "3512-accept",
			["bloodelf-male"] = "3512-accept-bloodelf-male"
		}
	},
	["3374-complete"] = {
		[5353] = {
			["model-315-male"] = "3374-complete",
			["bloodelf-male"] = "3374-complete-bloodelf-male"
		}
	},
	["3374-progress"] = {
		[5353] = {
			["model-315-male"] = "3374-progress",
			["bloodelf-male"] = "3374-progress-bloodelf-male"
		}
	},
	["1370-accept"] = {
		[5397] = {
			["model-492-male"] = "1370-accept",
			["model-492-female"] = "1370-accept"
		}
	},
	["1373-accept"] = {
		[5397] = {
			["model-492-male"] = "1373-accept",
			["model-492-female"] = "1373-accept"
		}
	},
	["1374-accept"] = {
		[5397] = {
			["model-492-male"] = "1374-accept",
			["model-492-female"] = "1374-accept"
		}
	},
	["1380-accept"] = {
		[5397] = {
			["model-492-male"] = "1380-accept",
			["model-492-female"] = "1380-accept"
		}
	},
	["1384-accept"] = {
		[5397] = {
			["model-492-male"] = "1384-accept",
			["model-492-female"] = "1384-accept"
		}
	},
	["1368-complete"] = {
		[5397] = {
			["model-492-male"] = "1368-complete",
			["model-492-female"] = "1368-complete"
		}
	},
	["1370-complete"] = {
		[5397] = {
			["model-492-male"] = "1370-complete",
			["model-492-female"] = "1370-complete"
		}
	},
	["1373-complete"] = {
		[5397] = {
			["model-492-male"] = "1373-complete",
			["model-492-female"] = "1373-complete"
		}
	},
	["1374-complete"] = {
		[5397] = {
			["model-492-male"] = "1374-complete",
			["model-492-female"] = "1374-complete"
		}
	},
	["1380-complete"] = {
		[5397] = {
			["model-492-male"] = "1380-complete",
			["model-492-female"] = "1380-complete"
		}
	},
	["1382-complete"] = {
		[5397] = {
			["model-492-male"] = "1382-complete",
			["model-492-female"] = "1382-complete"
		}
	},
	["1384-complete"] = {
		[5397] = {
			["model-492-male"] = "1384-complete",
			["model-492-female"] = "1384-complete"
		}
	},
	["1368-progress"] = {
		[5397] = {
			["model-492-male"] = "1368-progress",
			["model-492-female"] = "1368-progress"
		}
	},
	["1370-progress"] = {
		[5397] = {
			["model-492-male"] = "1370-progress",
			["model-492-female"] = "1370-progress"
		}
	},
	["1373-progress"] = {
		[5397] = {
			["model-492-male"] = "1373-progress",
			["model-492-female"] = "1373-progress"
		}
	},
	["1374-progress"] = {
		[5397] = {
			["model-492-male"] = "1374-progress",
			["model-492-female"] = "1374-progress"
		}
	},
	["1380-progress"] = {
		[5397] = {
			["model-492-male"] = "1380-progress",
			["model-492-female"] = "1380-progress"
		}
	},
	["1382-progress"] = {
		[5397] = {
			["model-492-male"] = "1382-progress",
			["model-492-female"] = "1382-progress"
		}
	},
	["1384-progress"] = {
		[5397] = {
			["model-492-male"] = "1384-progress",
			["model-492-female"] = "1384-progress"
		}
	},
	["2581-accept"] = {
		[7505] = {
			["nightelf-male"] = "2581-accept-nightelf-male-standard",
			["bloodelf-male"] = "2581-accept"
		}
	},
	["2582-accept"] = {
		[7505] = {
			["nightelf-male"] = "2582-accept-nightelf-male-standard",
			["bloodelf-male"] = "2582-accept"
		}
	},
	["2583-accept"] = {
		[7505] = {
			["nightelf-male"] = "2583-accept-nightelf-male-standard",
			["bloodelf-male"] = "2583-accept"
		}
	},
	["2584-accept"] = {
		[7505] = {
			["nightelf-male"] = "2584-accept-nightelf-male-standard",
			["bloodelf-male"] = "2584-accept"
		}
	},
	["2585-accept"] = {
		[7505] = {
			["nightelf-male"] = "2585-accept-nightelf-male-standard",
			["bloodelf-male"] = "2585-accept"
		}
	},
	["2586-accept"] = {
		[7505] = {
			["nightelf-male"] = "2586-accept-nightelf-male-standard",
			["bloodelf-male"] = "2586-accept"
		}
	},
	["2581-complete"] = {
		[7505] = {
			["nightelf-male"] = "2581-complete-nightelf-male-standard",
			["bloodelf-male"] = "2581-complete"
		}
	},
	["2582-complete"] = {
		[7505] = {
			["nightelf-male"] = "2582-complete-nightelf-male-standard",
			["bloodelf-male"] = "2582-complete"
		}
	},
	["2583-complete"] = {
		[7505] = {
			["nightelf-male"] = "2583-complete-nightelf-male-standard",
			["bloodelf-male"] = "2583-complete"
		}
	},
	["2584-complete"] = {
		[7505] = {
			["nightelf-male"] = "2584-complete-nightelf-male-standard",
			["bloodelf-male"] = "2584-complete"
		}
	},
	["2585-complete"] = {
		[7505] = {
			["nightelf-male"] = "2585-complete-nightelf-male-standard",
			["bloodelf-male"] = "2585-complete"
		}
	},
	["2586-complete"] = {
		[7505] = {
			["nightelf-male"] = "2586-complete-nightelf-male-standard",
			["bloodelf-male"] = "2586-complete"
		}
	},
	["2581-progress"] = {
		[7505] = {
			["nightelf-male"] = "2581-progress-nightelf-male-standard",
			["bloodelf-male"] = "2581-progress"
		}
	},
	["2582-progress"] = {
		[7505] = {
			["nightelf-male"] = "2582-progress-nightelf-male-standard",
			["bloodelf-male"] = "2582-progress"
		}
	},
	["2583-progress"] = {
		[7505] = {
			["nightelf-male"] = "2583-progress-nightelf-male-standard",
			["bloodelf-male"] = "2583-progress"
		}
	},
	["2584-progress"] = {
		[7505] = {
			["nightelf-male"] = "2584-progress-nightelf-male-standard",
			["bloodelf-male"] = "2584-progress"
		}
	},
	["2585-progress"] = {
		[7505] = {
			["nightelf-male"] = "2585-progress-nightelf-male-standard",
			["bloodelf-male"] = "2585-progress"
		}
	},
	["2586-progress"] = {
		[7505] = {
			["nightelf-male"] = "2586-progress-nightelf-male-standard",
			["bloodelf-male"] = "2586-progress"
		}
	},
	["2601-accept"] = {
		[7506] = {
			["nightelf-female"] = "2601-accept-nightelf-female-standard",
			["bloodelf-female"] = "2601-accept"
		}
	},
	["2602-accept"] = {
		[7506] = {
			["nightelf-female"] = "2602-accept-nightelf-female-standard",
			["bloodelf-female"] = "2602-accept"
		}
	},
	["2603-accept"] = {
		[7506] = {
			["nightelf-female"] = "2603-accept-nightelf-female-standard",
			["bloodelf-female"] = "2603-accept"
		}
	},
	["2604-accept"] = {
		[7506] = {
			["nightelf-female"] = "2604-accept-nightelf-female-standard",
			["bloodelf-female"] = "2604-accept"
		}
	},
	["2601-complete"] = {
		[7506] = {
			["nightelf-female"] = "2601-complete-nightelf-female-standard",
			["bloodelf-female"] = "2601-complete"
		}
	},
	["2602-complete"] = {
		[7506] = {
			["nightelf-female"] = "2602-complete-nightelf-female-standard",
			["bloodelf-female"] = "2602-complete"
		}
	},
	["2603-complete"] = {
		[7506] = {
			["nightelf-female"] = "2603-complete-nightelf-female-standard",
			["bloodelf-female"] = "2603-complete"
		}
	},
	["2604-complete"] = {
		[7506] = {
			["nightelf-female"] = "2604-complete-nightelf-female-standard",
			["bloodelf-female"] = "2604-complete"
		}
	},
	["2601-progress"] = {
		[7506] = {
			["nightelf-female"] = "2601-progress-nightelf-female-standard",
			["bloodelf-female"] = "2601-progress"
		}
	},
	["2602-progress"] = {
		[7506] = {
			["nightelf-female"] = "2602-progress-nightelf-female-standard",
			["bloodelf-female"] = "2602-progress"
		}
	},
	["2603-progress"] = {
		[7506] = {
			["nightelf-female"] = "2603-progress-nightelf-female-standard",
			["bloodelf-female"] = "2603-progress"
		}
	},
	["2604-progress"] = {
		[7506] = {
			["nightelf-female"] = "2604-progress-nightelf-female-standard",
			["bloodelf-female"] = "2604-progress"
		}
	},
	["77-accept"] = {
		[7801] = {
			["nightelf-male"] = "77-accept-nightelf-male-standard",
			["bloodelf-male"] = "77-accept"
		}
	},
	["81-accept"] = {
		[7801] = {
			["nightelf-male"] = "81-accept-nightelf-male-standard",
			["bloodelf-male"] = "81-accept"
		}
	},
	["77-complete"] = {
		[7801] = {
			["nightelf-male"] = "77-complete-nightelf-male-standard",
			["bloodelf-male"] = "77-complete"
		}
	},
	["650-complete"] = {
		[7801] = {
			["nightelf-male"] = "650-complete-nightelf-male-standard",
			["bloodelf-male"] = "650-complete"
		}
	},
	["77-progress"] = {
		[7801] = {
			["nightelf-male"] = "77-progress-nightelf-male-standard",
			["bloodelf-male"] = "77-progress"
		}
	},
	["3381-accept"] = {
		[8395] = {
			["nightelf-male"] = "3381-accept-nightelf-male-standard",
			["bloodelf-male"] = "3381-accept"
		}
	},
	["3381-complete"] = {
		[8395] = {
			["nightelf-male"] = "3381-complete-nightelf-male-standard",
			["bloodelf-male"] = "3381-complete"
		}
	},
	["3503-complete"] = {
		[8395] = {
			["nightelf-male"] = "3503-complete-nightelf-male-standard",
			["bloodelf-male"] = "3503-complete"
		}
	},
	["8250-complete"] = {
		[8395] = {
			["nightelf-male"] = "8250-complete-nightelf-male-standard",
			["bloodelf-male"] = "8250-complete"
		}
	},
	["3381-progress"] = {
		[8395] = {
			["nightelf-male"] = "3381-progress-nightelf-male-standard",
			["bloodelf-male"] = "3381-progress"
		}
	},
	["5150-complete"] = {
		[9274] = {
			["model-1071-male"] = "5150-complete",
			["model-1071-female"] = "5150-complete"
		}
	},
	["5150-progress"] = {
		[9274] = {
			["model-1071-male"] = "5150-progress",
			["model-1071-female"] = "5150-progress"
		}
	},
	["4463-complete"] = {
		[9836] = {
			["model-315-male"] = "4463-complete",
			["bloodelf-male"] = "4463-complete-bloodelf-male"
		}
	},
	["4481-complete"] = {
		[9836] = {
			["model-315-male"] = "4481-complete",
			["bloodelf-male"] = "4481-complete-bloodelf-male"
		}
	},
	["4482-complete"] = {
		[9836] = {
			["model-315-male"] = "4482-complete",
			["bloodelf-male"] = "4482-complete-bloodelf-male"
		}
	},
	["4483-complete"] = {
		[9836] = {
			["model-315-male"] = "4483-complete",
			["bloodelf-male"] = "4483-complete-bloodelf-male"
		}
	},
	["4484-complete"] = {
		[9836] = {
			["model-315-male"] = "4484-complete",
			["bloodelf-male"] = "4484-complete-bloodelf-male"
		}
	},
	["4463-progress"] = {
		[9836] = {
			["model-315-male"] = "4463-progress",
			["bloodelf-male"] = "4463-progress-bloodelf-male"
		}
	},
	["4481-progress"] = {
		[9836] = {
			["model-315-male"] = "4481-progress",
			["bloodelf-male"] = "4481-progress-bloodelf-male"
		}
	},
	["4482-progress"] = {
		[9836] = {
			["model-315-male"] = "4482-progress",
			["bloodelf-male"] = "4482-progress-bloodelf-male"
		}
	},
	["4483-progress"] = {
		[9836] = {
			["model-315-male"] = "4483-progress",
			["bloodelf-male"] = "4483-progress-bloodelf-male"
		}
	},
	["4484-progress"] = {
		[9836] = {
			["model-315-male"] = "4484-progress",
			["bloodelf-male"] = "4484-progress-bloodelf-male"
		}
	},
	["5246-accept"] = {
		[10304] = {
			["model-312-male"] = "5246-accept",
			["model-312-female"] = "5246-accept",
			["bloodelf-female"] = "5246-accept-bloodelf-female"
		}
	},
	["5247-accept"] = {
		[10304] = {
			["model-312-male"] = "5247-accept",
			["model-312-female"] = "5247-accept",
			["bloodelf-female"] = "5247-accept-bloodelf-female"
		}
	},
	["5248-accept"] = {
		[10304] = {
			["model-312-male"] = "5248-accept",
			["model-312-female"] = "5248-accept",
			["bloodelf-female"] = "5248-accept-bloodelf-female"
		}
	},
	["5245-complete"] = {
		[10304] = {
			["model-312-male"] = "5245-complete",
			["model-312-female"] = "5245-complete",
			["bloodelf-female"] = "5245-complete-bloodelf-female"
		}
	},
	["5246-complete"] = {
		[10304] = {
			["model-312-male"] = "5246-complete",
			["model-312-female"] = "5246-complete",
			["bloodelf-female"] = "5246-complete-bloodelf-female"
		}
	},
	["5247-complete"] = {
		[10304] = {
			["model-312-male"] = "5247-complete",
			["model-312-female"] = "5247-complete",
			["bloodelf-female"] = "5247-complete-bloodelf-female"
		}
	},
	["5245-progress"] = {
		[10304] = {
			["model-312-male"] = "5245-progress",
			["model-312-female"] = "5245-progress",
			["bloodelf-female"] = "5245-progress-bloodelf-female"
		}
	},
	["5246-progress"] = {
		[10304] = {
			["model-312-male"] = "5246-progress",
			["model-312-female"] = "5246-progress",
			["bloodelf-female"] = "5246-progress-bloodelf-female"
		}
	},
	["5247-progress"] = {
		[10304] = {
			["model-312-male"] = "5247-progress",
			["model-312-female"] = "5247-progress",
			["bloodelf-female"] = "5247-progress-bloodelf-female"
		}
	},
	["5252-accept"] = {
		[10684] = {
			["model-144-male"] = "5252-accept",
			["model-144-female"] = "5252-accept"
		}
	},
	["5248-complete"] = {
		[10684] = {
			["model-144-male"] = "5248-complete",
			["model-144-female"] = "5248-complete"
		}
	},
	["5248-progress"] = {
		[10684] = {
			["model-144-male"] = "5248-progress",
			["model-144-female"] = "5248-progress"
		}
	},
	["5149-accept"] = {
		[10926] = {
			["model-80-male"] = "5149-accept",
			["model-80-female"] = "5149-accept"
		}
	},
	["5152-accept"] = {
		[10926] = {
			["model-80-male"] = "5152-accept",
			["model-80-female"] = "5152-accept"
		}
	},
	["5241-accept"] = {
		[10926] = {
			["model-80-male"] = "5241-accept",
			["model-80-female"] = "5241-accept"
		}
	},
	["5942-accept"] = {
		[10926] = {
			["model-80-male"] = "5942-accept",
			["model-80-female"] = "5942-accept"
		}
	},
	["5142-complete"] = {
		[10926] = {
			["model-80-male"] = "5142-complete",
			["model-80-female"] = "5142-complete"
		}
	},
	["5149-complete"] = {
		[10926] = {
			["model-80-male"] = "5149-complete",
			["model-80-female"] = "5149-complete"
		}
	},
	["5601-complete"] = {
		[10926] = {
			["model-80-male"] = "5601-complete",
			["model-80-female"] = "5601-complete"
		}
	},
	["5721-complete"] = {
		[10926] = {
			["model-80-male"] = "5721-complete",
			["model-80-female"] = "5721-complete"
		}
	},
	["5149-progress"] = {
		[10926] = {
			["model-80-male"] = "5149-progress",
			["model-80-female"] = "5149-progress"
		}
	},
	["5721-progress"] = {
		[10926] = {
			["model-80-male"] = "5721-progress",
			["model-80-female"] = "5721-progress"
		}
	},
	["5161-accept"] = {
		[10929] = {
			["model-312-male"] = "5161-accept",
			["bloodelf-female"] = "5161-accept-bloodelf-female"
		}
	},
	["5162-accept"] = {
		[10929] = {
			["model-312-male"] = "5162-accept",
			["bloodelf-female"] = "5162-accept-bloodelf-female"
		}
	},
	["6502-accept"] = {
		[10929] = {
			["model-312-male"] = "6502-accept",
			["bloodelf-female"] = "6502-accept-bloodelf-female"
		}
	},
	["5160-complete"] = {
		[10929] = {
			["model-312-male"] = "5160-complete",
			["bloodelf-female"] = "5160-complete-bloodelf-female"
		}
	},
	["5161-complete"] = {
		[10929] = {
			["model-312-male"] = "5161-complete",
			["bloodelf-female"] = "5161-complete-bloodelf-female"
		}
	},
	["6501-complete"] = {
		[10929] = {
			["model-312-male"] = "6501-complete",
			["bloodelf-female"] = "6501-complete-bloodelf-female"
		}
	},
	["6502-complete"] = {
		[10929] = {
			["model-312-male"] = "6502-complete",
			["bloodelf-female"] = "6502-complete-bloodelf-female"
		}
	},
	["5160-progress"] = {
		[10929] = {
			["model-312-male"] = "5160-progress",
			["bloodelf-female"] = "5160-progress-bloodelf-female"
		}
	},
	["6501-progress"] = {
		[10929] = {
			["model-312-male"] = "6501-progress",
			["bloodelf-female"] = "6501-progress-bloodelf-female"
		}
	},
	["6502-progress"] = {
		[10929] = {
			["model-312-male"] = "6502-progress",
			["bloodelf-female"] = "6502-progress-bloodelf-female"
		}
	},
	["7064-accept"] = {
		[13699] = {
			["model-77-male"] = "7064-accept",
			["model-77-female"] = "7064-accept"
		}
	},
	["7064-complete"] = {
		[13699] = {
			["model-77-male"] = "7064-complete",
			["model-77-female"] = "7064-complete"
		}
	},
	["7064-progress"] = {
		[13699] = {
			["model-77-male"] = "7064-progress",
			["model-77-female"] = "7064-progress"
		}
	},
	["8312-accept"] = {
		[15309] = {
			["model-2031-male"] = "8312-accept",
			["model-2031-female"] = "8312-accept"
		}
	},
	["8312-complete"] = {
		[15309] = {
			["model-2031-male"] = "8312-complete",
			["model-2031-female"] = "8312-complete"
		}
	},
	["8312-progress"] = {
		[15309] = {
			["model-2031-male"] = "8312-progress",
			["model-2031-female"] = "8312-progress"
		}
	},
	["8599-accept"] = {
		[15526] = {
			["model-531-male"] = "8599-accept",
			["model-531-female"] = "8599-accept"
		}
	},
	["7044-accept"] = {
		[13697] = {
			["model-77-male"] = "7044-accept",
			["model-77-female"] = "7044-accept"
		}
	},
	["92473-complete"] = {
		[257551] = {
			["skybourneelf-female"] = "92473-complete",
			["bloodelf-female"] = "92473-complete-bloodelf-female"
		}
	},
	["92473-progress"] = {
		[257551] = {
			["skybourneelf-female"] = "92473-progress",
			["bloodelf-female"] = "92473-progress-bloodelf-female"
		}
	},
	["92473-accept"] = {
		[257551] = {
			["skybourneelf-female"] = "92473-accept",
			["bloodelf-female"] = "92473-accept-bloodelf-female"
		}
	},
	["92463-complete"] = {
		[251368] = {
			["skybourneelf-male"] = "92463-complete",
			["bloodelf-male"] = "92463-complete-bloodelf-male"
		}
	},
	["92544-accept"] = {
		[252095] = {
			["skybourneelf-female"] = "92544-accept-skybourneelf-female-3773",
			["bloodelf-female"] = "92544-accept"
		}
	},
	["92544-complete"] = {
		[252095] = {
			["skybourneelf-female"] = "92544-complete-skybourneelf-female-3773",
			["bloodelf-female"] = "92544-complete"
		}
	},
	["95803-complete"] = {
		[10181] = {
			["skybourneelf-female"] = "95803-complete-skybourneelf-female-3773",
			["nightelf-female"] = "95803-complete-nightelf-female-standard"
		}
	},
	["95803-progress"] = {
		[10181] = {
			["skybourneelf-female"] = "95803-progress-skybourneelf-female-3773",
			["nightelf-female"] = "95803-progress-nightelf-female-standard"
		}
	},
	["92463-accept"] = {
		[251368] = {
			["skybourneelf-male"] = "92463-accept",
			["bloodelf-male"] = "92463-accept-bloodelf-male"
		}
	},
	["92462-complete"] = {
		[251368] = {
			["skybourneelf-male"] = "92462-complete",
			["bloodelf-male"] = "92462-complete-bloodelf-male"
		}
	},
	["92463-progress"] = {
		[251368] = {
			["skybourneelf-male"] = "92463-progress",
			["bloodelf-male"] = "92463-progress-bloodelf-male"
		}
	},
	["92462-accept"] = {
		[251368] = {
			["skybourneelf-male"] = "92462-accept",
			["bloodelf-male"] = "92462-accept-bloodelf-male"
		}
	},
	["98512-accept"] = {
		[273017] = {
			["skybourneelf-male"] = "98512-accept",
			["bloodelf-male"] = "98512-accept-bloodelf-male"
		}
	},
	["98512-progress"] = {
		[273017] = {
			["skybourneelf-male"] = "98512-progress",
			["bloodelf-male"] = "98512-progress-bloodelf-male"
		}
	},
	["92462-progress"] = {
		[251368] = {
			["skybourneelf-male"] = "92462-progress",
			["bloodelf-male"] = "92462-progress-bloodelf-male"
		}
	},
	["98512-complete"] = {
		[273017] = {
			["skybourneelf-male"] = "98512-complete",
			["bloodelf-male"] = "98512-complete-bloodelf-male"
		}
	},
	["93165-accept"] = {
		[254151] = {
			["nightelf-male"] = "93165-accept",
			["skybourneelf-male"] = "93165-accept-skybourneelf-male-3776"
		}
	},
	["93459-progress"] = {
		[254151] = {
			["nightelf-male"] = "93459-progress",
			["skybourneelf-male"] = "93459-progress-skybourneelf-male-3776"
		}
	},
	["93165-complete"] = {
		[254151] = {
			["nightelf-male"] = "93165-complete",
			["skybourneelf-male"] = "93165-complete-skybourneelf-male-3776"
		}
	},
	["93165-progress"] = {
		[254151] = {
			["nightelf-male"] = "93165-progress",
			["skybourneelf-male"] = "93165-progress-skybourneelf-male-3776"
		}
	},
	["93459-complete"] = {
		[254151] = {
			["nightelf-male"] = "93459-complete",
			["skybourneelf-male"] = "93459-complete-skybourneelf-male-3776"
		}
	},
	["92544-progress"] = {
		[252095] = {
			["skybourneelf-female"] = "92544-progress-skybourneelf-female-3773",
			["bloodelf-female"] = "92544-progress"
		}
	},
	["96779-accept"] = {
		[13085] = {
			["nightelf-male"] = "96779-accept",
			["bloodelf-male"] = "96779-accept-bloodelf-male"
		}
	},
	["96781-accept"] = {
		[13085] = {
			["nightelf-male"] = "96781-accept",
			["bloodelf-male"] = "96781-accept-bloodelf-male"
		}
	},
	["96783-accept"] = {
		[13085] = {
			["nightelf-male"] = "96783-accept",
			["bloodelf-male"] = "96783-accept-bloodelf-male"
		}
	},
	["96779-complete"] = {
		[13085] = {
			["nightelf-male"] = "96779-complete",
			["bloodelf-male"] = "96779-complete-bloodelf-male"
		}
	},
	["96779-progress"] = {
		[13085] = {
			["nightelf-male"] = "96779-progress",
			["bloodelf-male"] = "96779-progress-bloodelf-male"
		}
	},
	["96781-progress"] = {
		[13085] = {
			["nightelf-male"] = "96781-progress",
			["bloodelf-male"] = "96781-progress-bloodelf-male"
		}
	},
	["93034-accept"] = {
		[5397] = {
			["model-492-male"] = "93034-accept",
			["model-492-female"] = "93034-accept"
		}
	},
	["96782-accept"] = {
		[13085] = {
			["nightelf-male"] = "96782-accept",
			["bloodelf-male"] = "96782-accept-bloodelf-male"
		}
	},
	["96773-progress"] = {
		[20735] = {
			["nightelf-male"] = "96773-progress",
			["bloodelf-male"] = "96773-progress-bloodelf-male"
		}
	},
	["96786-complete"] = {
		[13085] = {
			["nightelf-male"] = "96786-complete",
			["bloodelf-male"] = "96786-complete-bloodelf-male"
		}
	},
	["96772-accept"] = {
		[20735] = {
			["nightelf-male"] = "96772-accept",
			["bloodelf-male"] = "96772-accept-bloodelf-male"
		}
	},
	["96773-complete"] = {
		[20735] = {
			["nightelf-male"] = "96773-complete",
			["bloodelf-male"] = "96773-complete-bloodelf-male"
		}
	},
	["96609-accept"] = {
		[29049] = {
			["nightelf-male"] = "96609-accept",
			["bloodelf-male"] = "96609-accept-bloodelf-male"
		}
	},
	["96782-progress"] = {
		[13085] = {
			["nightelf-male"] = "96782-progress",
			["bloodelf-male"] = "96782-progress-bloodelf-male"
		}
	},
	["96781-complete"] = {
		[13085] = {
			["nightelf-male"] = "96781-complete",
			["bloodelf-male"] = "96781-complete-bloodelf-male"
		}
	},
	["96782-complete"] = {
		[13085] = {
			["nightelf-male"] = "96782-complete",
			["bloodelf-male"] = "96782-complete-bloodelf-male"
		}
	},
	["96786-progress"] = {
		[13085] = {
			["nightelf-male"] = "96786-progress",
			["bloodelf-male"] = "96786-progress-bloodelf-male"
		}
	},
	["94242-progress"] = {
		[3536] = {
			["human-male"] = "94242-progress-human-male-standard",
			["human-female"] = "94242-progress"
		}
	},
	["96772-progress"] = {
		[20735] = {
			["nightelf-male"] = "96772-progress",
			["bloodelf-male"] = "96772-progress-bloodelf-male"
		}
	},
	["94242-complete"] = {
		[3536] = {
			["human-male"] = "94242-complete-human-male-standard",
			["human-female"] = "94242-complete"
		}
	},
	["93044-accept"] = {
		[5397] = {
			["model-492-male"] = "93044-accept",
			["model-492-female"] = "93044-accept"
		}
	},
	["93045-accept"] = {
		[5397] = {
			["model-492-male"] = "93045-accept",
			["model-492-female"] = "93045-accept"
		}
	},
	["94273-progress"] = {
		[12024] = {
			["nightelf-male"] = "94273-progress-nightelf-male-standard",
			["nightelf-female"] = "94273-progress"
		}
	},
	["91882-accept"] = {
		[7826] = {
			["nightelf-male"] = "91882-accept",
			["bloodelf-male"] = "91882-accept-bloodelf-male"
		}
	},
	["98109-accept"] = {
		[2614] = {
			["dwarf-male"] = "98109-accept",
			["dwarf-female"] = "98109-accept-dwarf-female-maternal"
		}
	},
	["94320-progress"] = {
		[11706] = {
			["nightelf-male"] = "94320-progress",
			["bloodelf-male"] = "94320-progress-bloodelf-male"
		}
	},
	["94320-complete"] = {
		[11706] = {
			["nightelf-male"] = "94320-complete",
			["bloodelf-male"] = "94320-complete-bloodelf-male"
		}
	},
	["7848-complete"] = {
		[14387] = {
			["nightelf-male"] = "7848-complete",
			["bloodelf-male"] = "7848-complete"
		}
	},
	["7848-progress"] = {
		[14387] = {
			["nightelf-male"] = "7848-progress",
			["bloodelf-male"] = "7848-progress"
		}
	},
	["93041-progress"] = {
		[5397] = {
			["model-492-male"] = "93041-progress",
			["model-492-female"] = "93041-progress"
		}
	},
	["93128-complete"] = {
		[5397] = {
			["model-492-male"] = "93128-complete",
			["model-492-female"] = "93128-complete"
		}
	},
	["93041-complete"] = {
		[5397] = {
			["model-492-male"] = "93041-complete",
			["model-492-female"] = "93041-complete"
		}
	},
	["93044-complete"] = {
		[5397] = {
			["model-492-male"] = "93044-complete",
			["model-492-female"] = "93044-complete"
		}
	},
	["93044-progress"] = {
		[5397] = {
			["model-492-male"] = "93044-progress",
			["model-492-female"] = "93044-progress"
		}
	},
	["2783-accept"] = {
		[7826] = {
			["nightelf-male"] = "2783-accept",
			["bloodelf-male"] = "2783-accept-bloodelf-male"
		}
	},
	["96773-accept"] = {
		[20735] = {
			["nightelf-male"] = "96773-accept",
			["bloodelf-male"] = "96773-accept-bloodelf-male"
		}
	},
	["96770-accept"] = {
		[20735] = {
			["nightelf-male"] = "96770-accept",
			["bloodelf-male"] = "96770-accept-bloodelf-male"
		}
	},
	["94285-complete"] = {
		[12029] = {
			["nightelf-male"] = "94285-complete-nightelf-male-standard",
			["nightelf-female"] = "94285-complete"
		}
	},
	["94285-progress"] = {
		[12029] = {
			["nightelf-male"] = "94285-progress-nightelf-male-standard",
			["nightelf-female"] = "94285-progress"
		}
	},
	["94292-progress"] = {
		[2888] = {
			["bloodelf-male"] = "94292-progress-bloodelf-male",
			["model-317-male"] = "94292-progress"
		}
	},
	["94292-complete"] = {
		[2888] = {
			["bloodelf-male"] = "94292-complete-bloodelf-male",
			["model-317-male"] = "94292-complete"
		}
	},
	["96770-complete"] = {
		[20735] = {
			["nightelf-male"] = "96770-complete",
			["bloodelf-male"] = "96770-complete-bloodelf-male"
		}
	},
	["96770-progress"] = {
		[20735] = {
			["nightelf-male"] = "96770-progress",
			["bloodelf-male"] = "96770-progress-bloodelf-male"
		}
	},
	["96772-complete"] = {
		[20735] = {
			["nightelf-male"] = "96772-complete",
			["bloodelf-male"] = "96772-complete-bloodelf-male"
		}
	},
	["96609-complete"] = {
		[29049] = {
			["nightelf-male"] = "96609-complete",
			["bloodelf-male"] = "96609-complete-bloodelf-male"
		}
	},
	["96609-progress"] = {
		[29049] = {
			["nightelf-male"] = "96609-progress",
			["bloodelf-male"] = "96609-progress-bloodelf-male"
		}
	}
}
