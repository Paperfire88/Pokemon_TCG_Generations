; have AI choose an attack to use, but do not execute it.
; return carry if an attack is chosen.
AIProcessButDontUseAttack:
	ld a, $01
	ld [wAIExecuteProcessedAttack], a

; backup wPlayAreaAIScore in wTempPlayAreaAIScore.
	ld de, wTempPlayAreaAIScore
	ld hl, wPlayAreaAIScore
	ld b, MAX_PLAY_AREA_POKEMON
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop

; copies wAIScore to wTempAIScore
	ld a, [wAIScore]
	ld [de], a
	jr AIProcessAttacks

; copies wTempPlayAreaAIScore to wPlayAreaAIScore
; and loads wAIScore with value in wTempAIScore.
; identical to RetrievePlayAreaAIScoreFromBackup1.
RetrievePlayAreaAIScoreFromBackup2:
	push af
	ld de, wPlayAreaAIScore
	ld hl, wTempPlayAreaAIScore
	ld b, MAX_PLAY_AREA_POKEMON
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .loop

	ld a, [hl]
	ld [wAIScore], a
	pop af
	ret

; have AI choose and execute an attack.
; return carry if an attack was chosen and attempted.
AIProcessAndTryToUseAttack:
	xor a
	ld [wAIExecuteProcessedAttack], a
	; fallthrough

; checks which of the Active card's attacks for AI to use.
; If any of the attacks has enough AI score to be used,
; AI will use it if wAIExecuteProcessedAttack is 0.
; in either case, return carry if an attack is chosen to be used.
AIProcessAttacks:
; if AI used Pluspower, load its attack index
	ld a, [wPreviousAIFlags]
	and AI_FLAG_USED_PLUSPOWER
	jr z, .no_pluspower
	ld a, [wAIPluspowerAttack]
	ld [wSelectedAttack], a
	jr .attack_chosen

.no_pluspower
; if Player is running MewtwoLv53 mill deck,
; skip attack if Barrier counter is 0.
	ld a, [wAIBarrierFlagCounter]
	cp AI_MEWTWO_MILL + 0
	jp z, .dont_attack

; determine AI score of both attacks.
	xor a ; FIRST_ATTACK_OR_PKMN_POWER
	call GetAIScoreOfAttack
	ld a, [wAIScore]
	ld [wFirstAttackAIScore], a
	ld a, SECOND_ATTACK
	call GetAIScoreOfAttack

; compare both attack scores
	ld c, SECOND_ATTACK
	ld a, [wFirstAttackAIScore]
	ld b, a
	ld a, [wAIScore]
	cp b
	jr nc, .check_score
	; first attack has higher score
	dec c
	ld a, b

; c holds the attack index chosen by AI,
; and a holds its AI score.
; first check if chosen attack has at least minimum score.
; then check if first attack is better than second attack
; in case the second one was chosen.
.check_score
	cp $50 ; minimum score to use attack
	jr c, .dont_attack
	; enough score, proceed

	ld a, c
	ld [wSelectedAttack], a
	or a
	call nz, CheckWhetherToSwitchToFirstAttack
.attack_chosen
; check whether to execute the attack chosen
	ld a, [wAIExecuteProcessedAttack]
	or a
	jr z, .execute

; set carry and reset Play Area AI score
; to the previous values.
	scf
	jp RetrievePlayAreaAIScoreFromBackup2

.execute
	ld a, AI_TRAINER_CARD_PHASE_14
	call AIProcessHandTrainerCards

; load this attack's damage output against
; the current Defending Pokemon.
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	ld a, [wSelectedAttack]
	call EstimateDamage_VersusDefendingCard
	ld a, [wDamage]

	or a
	jr z, .check_damage_bench
	; if damage is not 0, fallthrough

.can_damage
	xor a
	ld [wAIRetreatScore], a
	jr .use_attack

.check_damage_bench
; check if it can otherwise damage player's bench
	ld a, ATTACK_FLAG1_ADDRESS | DAMAGE_TO_OPPONENT_BENCH_F
	call CheckLoadedAttackFlag
	jr c, .can_damage

; cannot damage either Defending Pokemon or Bench
	ld hl, wAIRetreatScore
	inc [hl]

; return carry if attack is chosen
; and AI tries to use it.
.use_attack
	ld a, TRUE
	ld [wAITriedAttack], a
	call AITryUseAttack
	retscf

.dont_attack
	ld a, [wAIExecuteProcessedAttack]
	or a
	jr z, .failed_to_use
; reset Play Area AI score
; to the previous values.
	jp RetrievePlayAreaAIScoreFromBackup2

; return no carry if no viable attack.
.failed_to_use
	ld hl, wAIRetreatScore
	inc [hl]
	or a
	ret

; determines the AI score of attack index in a
; of card in Play Area location hTempPlayAreaLocation_ff9d.
GetAIScoreOfAttack:
; initialize AI score.
	ld [wSelectedAttack], a
	ld a, $50
	ld [wAIScore], a

	xor a
	ldh [hTempPlayAreaLocation_ff9d], a
	call CheckIfSelectedAttackIsUnusable
	jr nc, .usable

; return zero AI score.
.unusable
	xor a
	ld [wAIScore], a
	jp .done

; load arena card IDs
.usable
	xor a
	ld [wAICannotDamage], a
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	ld a, e
	ld [wTempTurnDuelistCardID + 0], a
	ld a, d
	ld [wTempTurnDuelistCardID + 1], a
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	ld a, e
	ld [wTempNonTurnDuelistCardID + 0], a
	ld a, d
	ld [wTempNonTurnDuelistCardID + 1], a

; handle the case where the player has No Damage substatus.
; in the case the player does, check if this attack
; has a residual effect, or if it can damage the opposing bench.
; If none of those are true, render the attack unusable.
; also if it's a PKMN power, consider it unusable as well.
	bank1call HandleNoDamageOrEffectSubstatus
	call SwapTurn
	jr nc, .check_if_can_ko

	; player is under No Damage substatus
	ld a, $01
	ld [wAICannotDamage], a
	ld a, [wSelectedAttack]
	call EstimateDamage_VersusDefendingCard
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	jr z, .unusable
	and RESIDUAL
	jr nz, .check_if_can_ko
	ld a, ATTACK_FLAG1_ADDRESS | DAMAGE_TO_OPPONENT_BENCH_F
	call CheckLoadedAttackFlag
	jr nc, .unusable

; calculate damage to player to check if attack can KO.
; encourage attack if it's able to KO.
.check_if_can_ko
	ld a, [wSelectedAttack]
	call EstimateDamage_VersusDefendingCard
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	ld hl, wDamage
	sub [hl]
	jr c, .can_ko
	jr z, .can_ko
	jr .check_damage
.can_ko
	ld a, 50
	call AddToAIScore

; raise AI score by the number of damage counters that this attack deals.
; if no damage is dealt, subtract AI score. in case wDamage is zero
; but wMaxDamage is not, then encourage attack afterwards.
; otherwise, if wMaxDamage is also zero, check for damage against
; player's bench, and encourage attack in case there is.
.check_damage
	xor a
	ld [wAIAttackIsNonDamaging], a
	ld a, [wDamage]
	ld [wTempAI], a
	or a
	jr z, .no_damage
	call CalculateByteTensDigit
	call AddToAIScore
	jr .check_recoil
.no_damage
	ld a, $01
	ld [wAIAttackIsNonDamaging], a
	call SubFromAIScore
	ld a, [wAIMaxDamage]
	or a
	jr z, .no_max_damage
	ld a, 5
	call AddToAIScore
	xor a
	ld [wAIAttackIsNonDamaging], a
.no_max_damage
	ld a, ATTACK_FLAG1_ADDRESS | DAMAGE_TO_OPPONENT_BENCH_F
	call CheckLoadedAttackFlag
	jr nc, .check_recoil
	ld a, 2
	call AddToAIScore

; handle recoil attacks (low and high recoil).
.check_recoil
	ld a, ATTACK_FLAG1_ADDRESS | LOW_RECOIL_F
	call CheckLoadedAttackFlag
	jr c, .is_recoil
	ld a, ATTACK_FLAG1_ADDRESS | HIGH_RECOIL_F
	call CheckLoadedAttackFlag
	jp nc, .check_defending_can_ko
.is_recoil
	; sub from AI score number of damage counters
	; that attack deals to itself.
	ld a, [wLoadedAttackEffectParam]
	or a
	jp z, .check_defending_can_ko
	ld [wDamage], a
	call ApplyDamageModifiers_DamageToSelf
	ld a, e
	call CalculateByteTensDigit
	call SubFromAIScore

	push de
	ld a, ATTACK_FLAG1_ADDRESS | HIGH_RECOIL_F
	call CheckLoadedAttackFlag
	pop de
	jr c, .high_recoil

	; if LOW_RECOIL KOs self, decrease AI score
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	cp e
	jr c, .kos_self
	jp nz, .check_defending_can_ko
.kos_self
	ld a, 10
	call SubFromAIScore

.high_recoil
	; dismiss this attack if no benched Pokémon
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	cp 2
	jr c, .dismiss_high_recoil_atk
	; has benched Pokémon

; here the AI handles high recoil attacks differently
; depending on what deck it's playing.
	ld a, [wOpponentDeckID]
	cp ROCK_CRUSHER_DECK_ID
	jr z, .rock_crusher_deck
	cp ZAPPING_SELFDESTRUCT_DECK_ID
	jr z, .zapping_selfdestruct_deck
	cp BOOM_BOOM_SELFDESTRUCT_DECK_ID
	jr z, .encourage_high_recoil_atk
	; Boom Boom Selfdestruct deck always encourages
	cp POWER_GENERATOR_DECK_ID
	jr nz, .high_recoil_generic_checks
	; Power Generator deck always dismisses

.dismiss_high_recoil_atk
	xor a
	ld [wAIScore], a
	jp .done

.encourage_high_recoil_atk
	ld a, 20
	call AddToAIScore
	jp .done

; Zapping Selfdestruct deck only uses this attack
; if number of cards in deck >= 30 and
; HP of active card is < half max HP.
.zapping_selfdestruct_deck
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	cp 31
	jr nc, .high_recoil_generic_checks
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	sla a
	cp c
	jr c, .high_recoil_generic_checks
	ld b, 0
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 MAGNEMITE
	jr z, .magnemite1
	ld b, 10 ; bench damage
.magnemite1
	ld a, 10
	add b
	ld b, a ; 20 bench damage if not MagnemiteLv13

; if this attack causes player to win the duel by
; knocking out own Pokémon, dismiss attack.
	ld a, 1 ; count active Pokémon as KO'd
	call .check_if_kos_bench
	jr c, .dismiss_high_recoil_atk
	jr .encourage_high_recoil_atk

; Rock Crusher Deck only uses this attack if
; prize count is below 4 and attack wins (or potentially draws) the duel,
; (i.e. at least gets KOs equal to prize cards left).
.rock_crusher_deck
	call CountPrizes
	cp 4
	jr nc, .dismiss_high_recoil_atk
	; prize count < 4
	ld b, 20 ; damage dealt to bench
	call SwapTurn
	xor a
	call .check_if_kos_bench
	call SwapTurn
	jr c, .encourage_high_recoil_atk

; generic checks for all other deck IDs.
; encourage attack if it wins (or potentially draws) the duel,
; (i.e. at least gets KOs equal to prize cards left).
; dismiss it if it causes the player to win.
.high_recoil_generic_checks
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	cp16 STANTLER
	jr z, .chansey
	cp16 MAGNEMITE
	jr z, .magnemite1_or_weezing
	cp16 FERROTHORN
	jr z, .magnemite1_or_weezing
	ld b, 20 ; bench damage
	jr .check_bench_kos
.magnemite1_or_weezing
	ld b, 10 ; bench damage
	jr .check_bench_kos
.chansey
	ld b, 0 ; no bench damage

.check_bench_kos
	push bc
	call SwapTurn
	xor a
	call .check_if_kos_bench
	call SwapTurn
	pop bc
	jr c, .wins_the_duel
	push de
	ld a, 1
	call .check_if_kos_bench
	pop bc
	jr nc, .count_own_ko_bench

; attack causes player to draw all prize cards
	xor a
	ld [wAIScore], a
	jp .done

; attack causes CPU to draw all prize cards
.wins_the_duel
	ld a, 20
	call AddToAIScore
	jp .done

; subtract from AI score number of own benched Pokémon KO'd
.count_own_ko_bench
	push bc
	ld a, d
	or a
	jr z, .count_player_ko_bench
	dec a
	call SubFromAIScore

; add to AI score number of player benched Pokémon KO'd
.count_player_ko_bench
	pop bc
	ld a, b
	call AddToAIScore
	jr .check_defending_can_ko

; local function that gets called to determine damage to
; benched Pokémon caused by a HIGH_RECOIL attack.
; return carry if using attack causes number of benched Pokémon KOs
; equal to or larger than remaining prize cards.
; this function is independent on duelist turn, so whatever
; turn it is when this is called, it's that duelist's
; bench/prize cards that get checked.
; input:
;	a = initial number of KO's beside benched Pokémon,
;		so that if the active Pokémon is KO'd by the attack,
;		this counts towards the prize cards collected
;	b = damage dealt to bench Pokémon
.check_if_kos_bench
	ld d, a
	ld a, DUELVARS_BENCH
	get_turn_duelist_var
	ld e, PLAY_AREA_ARENA
.loop
	inc e
	ld a, [hli]
	cp $ff
	jr z, .exit_loop
	ld a, e
	add DUELVARS_ARENA_CARD_HP
	push hl
	get_turn_duelist_var
	pop hl
	cp b
	jr z, .increase_count
	jr nc, .loop
.increase_count
	; increase d if damage dealt KOs
	inc d
	jr .loop
.exit_loop
	push de
	call SwapTurn
	call CountPrizes
	call SwapTurn
	pop de
	cp d
	jp c, .set_carry
	jp z, .set_carry
	or a
	ret
.set_carry
	retscf

; if defending card can KO, encourage attack
; unless attack is non-damaging.
.check_defending_can_ko
	ld a, [wSelectedAttack]
	push af
	call CheckIfDefendingPokemonCanKnockOut
	pop bc
	ld a, b
	ld [wSelectedAttack], a
	jr nc, .check_discard
	ld a, 5
	call AddToAIScore
	ld a, [wAIAttackIsNonDamaging]
	or a
	jr z, .check_discard
	ld a, 5
	call SubFromAIScore

; subtract from AI score if this attack requires
; discarding any energy cards.
.check_discard
	ld a, [wSelectedAttack]
	ld e, a
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld d, a
	call CopyAttackDataAndDamage_FromDeckIndex
	ld a, ATTACK_FLAG2_ADDRESS | DISCARD_ENERGY_F
	call CheckLoadedAttackFlag
	jr nc, .asm_16ca6
	ld a, 1
	call SubFromAIScore
	ld a, [wLoadedAttackEffectParam]
	call SubFromAIScore

.asm_16ca6
	ld a, ATTACK_FLAG2_ADDRESS | FLAG_2_BIT_6_F
	call CheckLoadedAttackFlag
	jr nc, .check_nullify_flag
	ld a, [wLoadedAttackEffectParam]
	call AddToAIScore

; encourage attack if it has a nullify or weaken attack effect.
.check_nullify_flag
	ld a, ATTACK_FLAG2_ADDRESS | NULLIFY_OR_WEAKEN_ATTACK_F
	call CheckLoadedAttackFlag
	jr nc, .check_draw_flag
	ld a, 1
	call AddToAIScore

; encourage attack if it has an effect to draw a card.
.check_draw_flag
	ld a, ATTACK_FLAG1_ADDRESS | DRAW_CARD_F
	call CheckLoadedAttackFlag
	jr nc, .check_energy_boost_flag
	ld a, 1
	call AddToAIScore

.check_energy_boost_flag
	ld a, ATTACK_FLAG2_ADDRESS | ATTACHED_ENERGY_BOOST_F
	call CheckLoadedAttackFlag
	jr nc, .check_heal_flag
	ld a, 3
	call AddToAIScore
.check_heal_flag
	ld a, ATTACK_FLAG2_ADDRESS | HEAL_USER_F
	call CheckLoadedAttackFlag
	jr nc, .check_status_effect
	ld a, [wLoadedAttackEffectParam]
	cp 1
	jr z, .tally_heal_score
	ld a, [wTempAI]
	call CalculateByteTensDigit
	ld b, a
	ld a, [wLoadedAttackEffectParam]
	cp 3
	jr z, .asm_16cec
	srl b
	jr nc, .asm_16cec
	inc b
.asm_16cec
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	call CalculateByteTensDigit
	cp b
	jr c, .tally_heal_score
	ld a, b
.tally_heal_score
	push af
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	call CalculateByteTensDigit
	pop bc
	cp b ; wLoadedAttackEffectParam
	jr c, .add_heal_score
	ld a, b
.add_heal_score
	call AddToAIScore

.check_status_effect
	ld a, DUELVARS_ARENA_CARD
	call GetNonTurnDuelistVariable
	call SwapTurn
	call GetCardIDFromDeckIndex
	call SwapTurn
	; skip if player has Snorlax
	cp16 GARGANACL
	jp z, .handle_special_atks

	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	ld [wTempAI], a

.check_burn
	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_BURN_F
	call CheckLoadedAttackFlag
	jr nc, .check_poison
	ld a, 2
	call AddToAIScore

; encourage a poison inflicting attack if opposing Pokémon
; isn't (doubly) poisoned already.
; if opposing Pokémon is only poisoned and not double poisoned,
; and this attack has FLAG_2_BIT_6 set, discourage it
; (possibly to make Volbeat's Toxic attack less likely to be chosen
; if the other Pokémon is poisoned.)
.check_poison
	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_POISON_F
	call CheckLoadedAttackFlag
	jr nc, .check_sleep
	ld a, [wTempAI]
	and DOUBLE_POISONED
	jr z, .add_poison_score
	and $40 ; only double poisoned?
	jr z, .check_sleep
	ld a, ATTACK_FLAG2_ADDRESS | FLAG_2_BIT_6_F
	call CheckLoadedAttackFlag
	jr nc, .check_sleep
	ld a, 2
	call SubFromAIScore
	jr .check_sleep
.add_poison_score
	ld a, 2
	call AddToAIScore

; encourage sleep-inducing attack if other Pokémon isn't asleep.
.check_sleep
	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_SLEEP_F
	call CheckLoadedAttackFlag
	jr nc, .check_paralysis
	ld a, [wTempAI]
	and CNF_SLP_PRZ
	cp ASLEEP
	jr z, .check_paralysis
	ld a, 1
	call AddToAIScore

; encourage paralysis-inducing attack if other Pokémon isn't asleep.
; otherwise, if other Pokémon is asleep, discourage attack.
.check_paralysis
	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_PARALYSIS_F
	call CheckLoadedAttackFlag
	jr nc, .check_confusion
	ld a, [wTempAI]
	and CNF_SLP_PRZ
	cp ASLEEP
	jr z, .sub_prz_score
	ld a, 1
	call AddToAIScore
	jr .check_confusion
.sub_prz_score
	ld a, 1
	call SubFromAIScore

; encourage confuse-inducing attack if other Pokémon isn't asleep
; or confused already.
; otherwise, if other Pokémon is asleep or confused,
; discourage attack instead.
.check_confusion
	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_CONFUSION_F
	call CheckLoadedAttackFlag
	jr nc, .check_if_confused
	ld a, [wTempAI]
	and CNF_SLP_PRZ
	cp ASLEEP
	jr z, .sub_cnf_score
	ld a, [wTempAI]
	and CNF_SLP_PRZ
	cp CONFUSED
	jr z, .check_if_confused
	ld a, 1
	call AddToAIScore
	jr .check_if_confused
.sub_cnf_score
	ld a, 1
	call SubFromAIScore

; if this Pokémon is confused, subtract from score.
.check_if_confused
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	cp CONFUSED
	jr nz, .handle_special_atks
	ld a, 1
	call SubFromAIScore

; SPECIAL_AI_HANDLING marks attacks that the AI handles individually.
; each attack has its own checks and modifies AI score accordingly.
.handle_special_atks
	ld a, ATTACK_FLAG3_ADDRESS | SPECIAL_AI_HANDLING_F
	call CheckLoadedAttackFlag
	jr nc, .done
	call HandleSpecialAIAttacks
	cp $80
	jr c, .negative_score
	sub $80
	call AddToAIScore
	jr .done
.negative_score
	ld b, a
	ld a, $80
	sub b
	call SubFromAIScore

.done
	ret

; adds a to wAIScore
; if there's overflow, it's capped at $ff
; output:
;	a = a + wAIScore (capped at $ff)
AddToAIScore4:
	push hl
	ld hl, wAIScore
	add [hl]
	jr nc, .no_cap
	ld a, $ff
.no_cap
	ld [hl], a
	pop hl
	ret

; subs a from wAIScore
; if there's underflow, it's capped at $00
SubFromAIScore4:
	push hl
	push de
	ld e, a
	ld hl, wAIScore
	ld a, [hl]
	or a
	jr z, .done
	sub e
	ld [hl], a
	jr nc, .done
	ld [hl], $00
.done
	pop de
	pop hl
	ret

AddToAIScoreGeneticMemory:
	push hl
	ld hl, wAIScoreGeneticMemory
	add [hl]
	jr nc, .no_cap
	ld a, $ff
.no_cap
	ld [hl], a
	pop hl
	ret

SubFromAIScoreGeneticMemory:
	push hl
	push de
	ld e, a
	ld hl, wAIScoreGeneticMemory
	ld a, [hl]
	or a
	jr z, .done
	sub e
	ld [hl], a
	jr nc, .done
	ld [hl], $00
.done
	pop de
	pop hl
	ret

ScoreGeneticMemory:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld [wTempPlayAreaLocation_cceb], a ; store mews location

	xor a
	ld [wPreviousAIScoreGeneticMemory], a
	ld [wAIScoreGeneticMemory], a
	ld [wCurCardCanKO], a
	ld [wAIGeneticMemoryExpectedDamage], a

	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
	ld c, -1 ;skip mew/arena ; actually, do check arena too =-1

.loop_OwnplayArea
	inc c
	ld a, c
	cp b
	jr z, .loop_own_playArea_Done

	ldh [hTempPlayAreaLocation_ff9d], a
	push bc

	;skip mew for ai
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	ld a, e
	cp16 MEW
	jr nz, .notmew
	pop bc
	jr .loop_OwnplayArea

.notmew
	xor a ; first attack
	call CheckIfAttackKnocksOutDefendingCard_geneticmemory
	jr nc, .skipscore_attack1_OKs_OwnplayArea
	call GetScoreOfAttack_KO
	jr c, .skipscore_attack1_OKs_OwnplayArea

	call StoreGeneticMemoryInformation
	xor a
	ld [wGeneticMemoryDuelistSide], a
	ld a, 1
	ld [wCurCardCanKO], a

.skipscore_attack1_OKs_OwnplayArea
	ld a, SECOND_ATTACK
	call CheckIfAttackKnocksOutDefendingCard_geneticmemory
	jr nc, .skipscore_attack2_OKs_OwnplayArea
	call GetScoreOfAttack_KO
	jr c, .skipscore_attack2_OKs_OwnplayArea

	call StoreGeneticMemoryInformation
	xor a
	ld [wGeneticMemoryDuelistSide], a
	ld a, 1
	ld [wCurCardCanKO], a

.skipscore_attack2_OKs_OwnplayArea
;reset score
	xor a
	ld [wAIScoreGeneticMemory], a
	pop bc
	jr .loop_OwnplayArea

.loop_own_playArea_Done
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ld b, a
	ld c, -1

.loop_OpponentsplayArea
	inc c
	ld a, c
	cp b
	jp z, .loop_Opponent_playArea_Done

	ldh [hTempPlayAreaLocation_ff9d], a
	push bc

	call SwapTurn
	ld a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	ld a, e
	cp16 MEW
	jr nz, .notmew_2
	call SwapTurn

	pop bc
	jr .loop_OpponentsplayArea

.notmew_2
	call SwapTurn
	; call CheckIfAnyAttackKnocksOutDefendingCard_geneticmemory_swapped

	xor a ; first attack
	call CheckIfAttackKnocksOutDefendingCard_geneticmemory_swapped
	jr nc, .second_attack_ko
	call GetScoreOfAttack_KO
	jr c, .second_attack_ko

	call StoreGeneticMemoryInformation
	ld a, 1
	ld [wCurCardCanKO], a ;store ko
	ld [wGeneticMemoryDuelistSide], a ;store side

.second_attack_ko
	ld a, SECOND_ATTACK
	call CheckIfAttackKnocksOutDefendingCard_geneticmemory_swapped
	jr nc, .skipscore_second_attack_ko

	call GetScoreOfAttack_KO
	jr c, .skipscore_second_attack_ko

	call StoreGeneticMemoryInformation
	ld a, 1
	ld [wCurCardCanKO], a ;store ko
	ld [wGeneticMemoryDuelistSide], a ;store side

.skipscore_second_attack_ko
	xor a
	ld [wAIScoreGeneticMemory], a
	pop bc
	jr .loop_OpponentsplayArea

.loop_Opponent_playArea_Done
;check if an attack ko´s
	ld a, [wCurCardCanKO]
	or a
	jr z, .loop2

;attack Ko´s, return ai Value for SPECIAL_AI_HANDLING
	ld a, [wPreviousAIScoreGeneticMemory]
	add $80
	ret

;otherwise find the best attack to use
.loop2

	xor a
	ld [wPreviousAIScoreGeneticMemory], a
	ld [wAIScoreGeneticMemory], a

	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetTurnDuelistVariable
	ld b, a
	ld c, -1

.loop_OwnplayArea_2
	inc c
	ld a, c
	cp b
	jr z, .loop_own_playArea_Done_2
	ldh [hTempPlayAreaLocation_ff9d], a
	push bc

	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	ld a, e
	cp16 MEW
	jr nz, .notmew_3

	pop bc
	jr .loop_OwnplayArea_2

.notmew_3
	xor a ; first attack
	call EstimateDamage_VersusDefendingCard_geneticmemory
	call GetScoreOfAttack_No_KO
	jr c, .second_attack_no_KO ; skip storeing, if score is lower

	call StoreGeneticMemoryInformation
	xor a
	ld [wGeneticMemoryDuelistSide], a ;store side

.second_attack_no_KO
	xor a
	ld [wAIScoreGeneticMemory], a

	ld a, SECOND_ATTACK
	call EstimateDamage_VersusDefendingCard_geneticmemory
	call GetScoreOfAttack_No_KO
	jr c, .skipscore_attack2_no_KO

	call StoreGeneticMemoryInformation
	xor a
	ld [wGeneticMemoryDuelistSide], a ;store side

.skipscore_attack2_no_KO
	xor a
	ld [wAIScoreGeneticMemory], a

	pop bc
	jr .loop_OwnplayArea_2


.loop_own_playArea_Done_2
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ld b, a
	ld c, 0

.loop_OpponentsplayArea_2
	ld a, c
	cp b
	jp z, .loop_Opponent_playArea_Done_2
	ldh [hTempPlayAreaLocation_ff9d], a
	push bc

	call SwapTurn
	ld a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call GetCardIDFromDeckIndex
	ld a, e
	cp16 MEW
	jr nz, .notmew_4


	call SwapTurn
	pop bc
	inc c
	jr .loop_OpponentsplayArea_2

.notmew_4
	call SwapTurn
;Attack_1
	;_____________________________________________________
	xor a ; first attack
	call EstimateDamage_VersusDefendingCard_geneticmemory_swapped
	call GetScoreOfAttack_No_KO
	jr c, .second_attack_no_KO_opponent

	call StoreGeneticMemoryInformation
	ld a, 1
	ld [wGeneticMemoryDuelistSide], a ;store side

.second_attack_no_KO_opponent
	xor a
	ld [wAIScoreGeneticMemory], a
	;_____________________________________________________


;Attack_2
	;_____________________________________________________
	ld a, SECOND_ATTACK
	call EstimateDamage_VersusDefendingCard_geneticmemory_swapped
	call GetScoreOfAttack_No_KO
	jr c, .skipscore_attack2_no_KO_opponent

	call StoreGeneticMemoryInformation
	ld a, 1
	ld [wGeneticMemoryDuelistSide], a ;store side

.skipscore_attack2_no_KO_opponent
	xor a
	ld [wAIScoreGeneticMemory], a
	;_____________________________________________________

	pop bc
	inc c
	jr .loop_OpponentsplayArea_2

.loop_Opponent_playArea_Done_2
	ld a, [wPreviousAIScoreGeneticMemory]
	add $80
	ret




GeneticMemoryAttack_AIEffectCont:
	; push hl
	; push de
	; push bc
	; push af

;dunno why i need this, but it works
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetTurnDuelistVariable
	and CNF_SLP_PRZ
	cp CONFUSED
	jr z, .skip_print_attack_text
	call PrintPokemonsAttackText
	call WaitForWideTextBoxInput

.skip_print_attack_text
	call ScoreGeneticMemory

.attack
	; pop hl
	; pop de
	; pop bc
	; pop af

	ld a, 3
	ld [wMetronomeEnergyCost], a

	ld a, [wGeneticMemoryDuelistSide]
	or a
	jr nz, .swapped

	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	ldh [hTempCardIndex_ff98], a
	call LoadCardDataToBuffer1_FromDeckIndex
	jr .store

.swapped
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	ldh [hTempCardIndex_ff98], a
	call LoadCardDataToBuffer1_FromDeckIndex
	call SwapTurn

.store
    ; energy cost of this attack
    ld a, 3
    ld [wMetronomeEnergyCost], a
    ldh a, [hTempCardIndex_ff98]
	ld d, a
; 	ld a, [wSelectedAttack]
; 	ld e, a

	; ld hl, wMetronomeSelectedAttack
	; ld [hl], d
; 	inc hl
; 	ld [hl], e

	ld hl, wMetronomeSelectedAttack
;	ld d, [hl]
	inc hl
	ld e, [hl]


; compare selected attack's name with
; the attack that is loaded, which is Metronome.
; if equal, then cannot select it.
; (i.e. cannot use Metronome with Metronome.)
	ld hl, wLoadedAttackName
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl

	ld a, [wGeneticMemoryDuelistSide]
	or a
	jr nz, .swapped2

	call CopyAttackDataAndDamage_FromDeckIndex
	jr .cont

.swapped2
	call SwapTurn
	call CopyAttackDataAndDamage_FromDeckIndex;CopyAttackDataAndDamage_FromCardID
	call SwapTurn

.cont
	pop de
	ld hl, wLoadedAttackName
	ld a, e

.try_use
; run the attack checks to determine
; whether it can be used.
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_1
	call TryExecuteEffectCommandFunction
	jr c, .set_carry
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_2
	call TryExecuteEffectCommandFunction
	jr c, .set_carry
	; successful

	ld a, EFFECTCMDTYPE_AI_SELECTION
	call TryExecuteEffectCommandFunction

	ld a, EFFECTCMDTYPE_DISCARD_ENERGY
	call TryExecuteEffectCommandFunction

	ldh a, [hTempCardIndex_ff9f]
	ld [wPlayerAttackingCardIndex], a
	ld a, [wSelectedAttack]
	ld [wPlayerAttackingAttackIndex], a
	ld a, [wTempCardID_ccc2]
	;ldh a, [hTempCardID_ff9b]
	ld [wPlayerAttackingCardID], a
	or a
	ret

.set_carry
	scf
	ret

;::::::::::::::::::GENETIC MEMORY SUB FUNCTIONS:::::::::::::::::::::::::::::
add1toscore:
	ld a, 1
	call AddToAIScoreGeneticMemory
	ret

sub1fromscore:
	ld a, 1
	call SubFromAIScoreGeneticMemory
	ret

; input: a = wAIScoreGeneticMemory
StoreGeneticMemoryInformation:
; store score
	ld [wPreviousAIScoreGeneticMemory], a
;store area location
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
;Store attack
	ld a, [wSelectedAttack]
	ld hl, wMetronomeSelectedAttack
	inc hl
	ld [hl], a
	ret

; output: a = wAIScoreGeneticMemory
; returns carry, if old score was higher
GetScoreOfAttack_KO:
	ld a, 5 ; base value for KO
	ld [wAIScoreGeneticMemory], a	 ;new score
	call flagCheck1

	ld a, [wPreviousAIScoreGeneticMemory] ;old score
	ld b, a
	ld a, [wAIScoreGeneticMemory]	 ;new score
	cp b 				 ;if old score > new score, return carry
	ret

GetScoreOfAttack_No_KO:
	ld a, [wDamage]
	ld [wAIGeneticMemoryExpectedDamage], a
	call AddToAIScoreGeneticMemory
	call FlagCheck2
	ld a, [wPreviousAIScoreGeneticMemory]
	ld b, a
	ld a, [wAIScoreGeneticMemory]
	cp b
	ret

;scores attack according to its set flags
flagCheck1:
	; ld a, ATTACK_FLAG1_ADDRESS
	; or a
	; jr z, .flag2

	ld a, ATTACK_FLAG1_ADDRESS | LOW_RECOIL_F
	call CheckLoadedAttackFlag
	call c, sub1fromscore

	ld a, ATTACK_FLAG1_ADDRESS | HIGH_RECOIL_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, SubFromAIScoreGeneticMemory

	ld a, ATTACK_FLAG1_ADDRESS | DRAW_CARD_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, AddToAIScoreGeneticMemory;add1toscore

	ld a, ATTACK_FLAG1_ADDRESS | DAMAGE_TO_OPPONENT_BENCH_F
	call CheckLoadedAttackFlag
	call c, add1toscore

; .flag2
	; ld a, ATTACK_FLAG2_ADDRESS
	; or a
	; jr z, .flag3

	ld a, ATTACK_FLAG2_ADDRESS | HEAL_USER_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, AddToAIScoreGeneticMemory

	ld a, ATTACK_FLAG2_ADDRESS | NULLIFY_OR_WEAKEN_ATTACK_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, AddToAIScoreGeneticMemory

	ld a, ATTACK_FLAG2_ADDRESS | DISCARD_ENERGY_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, SubFromAIScoreGeneticMemory

; .flag3
	ret
	; ld a, ATTACK_FLAG3_ADDRESS
	; jr z, .flagcheck_done
	; ld a, ATTACK_FLAG3_ADDRESS | EFFECTIVE_AGAINST_WATER_F
	; call CheckLoadedAttackFlag

FlagCheck2:
	; ld a, ATTACK_FLAG1_ADDRESS
	; or a
	; jr z, .flag2_2

	ld a, ATTACK_FLAG1_ADDRESS | LOW_RECOIL_F
	call CheckLoadedAttackFlag
	call c, sub1fromscore

	ld a, ATTACK_FLAG1_ADDRESS | HIGH_RECOIL_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, SubFromAIScoreGeneticMemory

	ld a, ATTACK_FLAG1_ADDRESS | DRAW_CARD_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, AddToAIScoreGeneticMemory

	ld a, ATTACK_FLAG1_ADDRESS | DAMAGE_TO_OPPONENT_BENCH_F
	call CheckLoadedAttackFlag
	call c, add1toscore

	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_SLEEP_F
	call CheckLoadedAttackFlag
	jr nc, .skip_sleep

	ld a, [wTempNonTurnDuelistCardID]
	call add1toscore

.skip_sleep
	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_PARALYSIS_F
	call CheckLoadedAttackFlag
	jr nc, .skip_para

	ld a, 1;2
	call AddToAIScoreGeneticMemory

.skip_para
	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_CONFUSION_F
	call CheckLoadedAttackFlag
	jr nc, .skip_confusion
	ld a, 3
	call SubFromAIScoreGeneticMemory
	jr .skip_confusion
.not_ape
	call add1toscore


.skip_confusion
	ld a, ATTACK_FLAG1_ADDRESS | INFLICT_POISON_F
	call CheckLoadedAttackFlag
	jr nc, .skip_poison

	ld a, 5
	call SubFromAIScoreGeneticMemory
	jr .skip_poison
.not_muk
	call add1toscore

.skip_poison

	ld a, ATTACK_FLAG2_ADDRESS | HEAL_USER_F
	call CheckLoadedAttackFlag
	call c, add1toscore

	ld a, ATTACK_FLAG2_ADDRESS | NULLIFY_OR_WEAKEN_ATTACK_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, AddToAIScoreGeneticMemory

	ld a, ATTACK_FLAG2_ADDRESS | SWITCH_OPPONENT_POKEMON_F
	call CheckLoadedAttackFlag
	call c, add1toscore

	ld a, ATTACK_FLAG2_ADDRESS | DISCARD_ENERGY_F
	call CheckLoadedAttackFlag
	ld a, 2
	call c, SubFromAIScoreGeneticMemory

.flag3_2

	ret

CheckIfAttackKnocksOutDefendingCard_geneticmemory_swapped:
	call EstimateDamage_VersusDefendingCard_geneticmemory_swapped
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	ld hl, wDamage
	sub [hl]
	ret c
	ret nz
	scf
	ret

; stores in wDamage, wAIMinDamage and wAIMaxDamage the calculated damage
; done to the defending Pokémon by a given card and attack
; input:
;	a = attack index to take into account
;	[hTempPlayAreaLocation_ff9d] = location of attacking card to consider
EstimateDamage_VersusDefendingCard_geneticmemory_swapped:
	ld [wSelectedAttack], a
	ld e, a
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	ld d, a
	call CopyAttackDataAndDamage_FromDeckIndex
	call SwapTurn
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	jr nz, .is_attack

; is a Pokémon Power
; set wDamage, wAIMinDamage and wAIMaxDamage to zero
	ld hl, wDamage
	xor a
	ld [hli], a
	ld [hl], a
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ld e, a
	ld d, a
	ret

.is_attack
; set wAIMinDamage and wAIMaxDamage to damage of attack
; these values take into account the range of damage
; that the attack can span (e.g. min and max number of hits)
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ld a, EFFECTCMDTYPE_AI
	call TryExecuteEffectCommandFunction ;i think this is ok without swapturn
	ld a, [wAIMinDamage]
	ld hl, wAIMaxDamage
	or [hl]
	jr nz, .calculation
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a

.calculation
; if temp. location is active, damage calculation can be done directly...
	ld a, [wTempPlayAreaLocation_cceb];	ldh a, [hTempPlayAreaLocation_ff9d]
	or a
	jp z, CalculateDamage_VersusDefendingPokemon_geneticmemory;_swapped

; ...otherwise substatuses need to be temporarily reset to account
; for the switching, to obtain the right damage calculation...
	; reset substatus1
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	call GetTurnDuelistVariable
	push af
	push hl
	ld [hl], $00
	; reset substatus2
	ld l, DUELVARS_ARENA_CARD_SUBSTATUS2
	ld a, [hl]
	push af
	push hl
	ld [hl], $00
	; reset changed resistance
	ld l, DUELVARS_ARENA_CARD_CHANGED_RESISTANCE
	ld a, [hl]
	push af
	push hl
	ld [hl], $00
	call CalculateDamage_VersusDefendingPokemon_geneticmemory;_swapped
; ...and subsequently recovered to continue the duel normally
	pop hl
	pop af
	ld [hl], a
	pop hl
	pop af
	ld [hl], a
	pop hl
	pop af
	ld [hl], a
	ret

CheckIfAttackKnocksOutDefendingCard_geneticmemory:
	call EstimateDamage_VersusDefendingCard_geneticmemory
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	ld hl, wDamage
	sub [hl]
	ret c
	ret nz
	scf
	ret

; stores in wDamage, wAIMinDamage and wAIMaxDamage the calculated damage
; done to the defending Pokémon by a given card and attack
; input:
;	a = attack index to take into account
;	[hTempPlayAreaLocation_ff9d] = location of attacking card to consider
EstimateDamage_VersusDefendingCard_geneticmemory:
	ld [wSelectedAttack], a
	ld e, a
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	ld d, a
	call CopyAttackDataAndDamage_FromDeckIndex
	ld a, [wLoadedAttackCategory]
	cp POKEMON_POWER
	jr nz, .is_attack

; is a Pokémon Power
; set wDamage, wAIMinDamage and wAIMaxDamage to zero
	ld hl, wDamage
	xor a
	ld [hli], a
	ld [hl], a
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ld e, a
	ld d, a
	ret

.is_attack
; set wAIMinDamage and wAIMaxDamage to damage of attack
; these values take into account the range of damage
; that the attack can span (e.g. min and max number of hits)
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ld a, EFFECTCMDTYPE_AI
	call TryExecuteEffectCommandFunction
	ld a, [wAIMinDamage]
	ld hl, wAIMaxDamage
	or [hl]
	jr nz, .calculation
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a

.calculation
; if temp. location is active, damage calculation can be done directly...
	ld a, [wTempPlayAreaLocation_cceb];	ldh a, [hTempPlayAreaLocation_ff9d]
	or a
	jr z, CalculateDamage_VersusDefendingPokemon_geneticmemory

; ...otherwise substatuses need to be temporarily reset to account
; for the switching, to obtain the right damage calculation...
	; reset substatus1
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	call GetTurnDuelistVariable
	push af
	push hl
	ld [hl], $00
	; reset substatus2
	ld l, DUELVARS_ARENA_CARD_SUBSTATUS2
	ld a, [hl]
	push af
	push hl
	ld [hl], $00
	; reset changed resistance
	ld l, DUELVARS_ARENA_CARD_CHANGED_RESISTANCE
	ld a, [hl]
	push af
	push hl
	ld [hl], $00
	call CalculateDamage_VersusDefendingPokemon_geneticmemory
; ...and subsequently recovered to continue the duel normally
	pop hl
	pop af
	ld [hl], a
	pop hl
	pop af
	ld [hl], a
	pop hl
	pop af
	ld [hl], a
	ret


; calculates the damage that will be dealt to the player's active card
; using the card that is located in hTempPlayAreaLocation_ff9d
; taking into account weakness/resistance/pluspowers/defenders/etc
; and outputs the result capped at a max of $ff
; input:
;	[wAIMinDamage] = base damage
;	[wAIMaxDamage] = base damage
;	[wDamage]      = base damage
;	[hTempPlayAreaLocation_ff9d] = turn holder's card location as the attacker
CalculateDamage_VersusDefendingPokemon_geneticmemory: ; 14453 (5:4453)
	ld hl, wAIMinDamage
	call _CalculateDamage_VersusDefendingPokemon_geneticmemory
	ld hl, wAIMaxDamage
	call _CalculateDamage_VersusDefendingPokemon_geneticmemory
	ld hl, wDamage
;	fallthrough

_CalculateDamage_VersusDefendingPokemon_geneticmemory: ; 14462 (5:4462)
	ld e, [hl]
	ld d, $00
	push hl

	; load this card's data (genetic memory target) ; no, from here on out its mew, not target
	ld a, [wTempPlayAreaLocation_cceb];ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2ID]
	ld [wTempTurnDuelistCardID], a

	; load player's arena card data
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	call GetTurnDuelistVariable
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2ID]
	ld [wTempNonTurnDuelistCardID], a
	call SwapTurn

	push de
	call HandleNoDamageOrEffectSubstatus
	pop de
	jr nc, .vulnerable
	; invulnerable to damage
	ld de, $0
	jp .done
.vulnerable
	ld a, [wTempPlayAreaLocation_cceb]
	or a
	call z, HandleDoubleDamageSubstatus

	ld a, [wDamage + 1]
	or a
	jr nz, .not_resistant

.handle_weakness
	ld a, [wTempPlayAreaLocation_cceb];ldh a, [hTempPlayAreaLocation_ff9d]
	call GetPlayAreaCardColor
	call TranslateColorToWR
	ld b, a
	call SwapTurn
	call GetArenaCardWeakness
	call SwapTurn
	and b
	jr z, .not_weak
	; double de
	sla e
	rl d

.not_weak
; handle resistance
	call SwapTurn
	call GetArenaCardResistance
	call SwapTurn
	and b
	jr z, .not_resistant
	; farcall Check_DragonBreath
	; jr c, .not_resistant
	ld hl, -30
	add hl, de
	ld e, l
	ld d, h

.not_resistant
	; bit UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, d
	; res UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, d
	or a
	; apply pluspower and defender boosts
	ld a, [wTempPlayAreaLocation_cceb]
	add CARD_LOCATION_ARENA
	ld b, a
	call ApplyAttachedPluspower
	call SwapTurn
	ld b, CARD_LOCATION_ARENA
	call ApplyAttachedDefender
	call HandleDamageReduction
	; test if de underflowed
	bit 7, d
	jr z, .no_underflow
	ld de, $0

.no_underflow

	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetTurnDuelistVariable
	and DOUBLE_POISONED
	jr z, .not_poisoned

	ld c, 20
	and DOUBLE_POISONED & (POISONED ^ $ff)
	jr nz, .add_poison
	ld c, 10
.add_poison
	ld a, c
	add e
	ld e, a
	ld a, $00
	adc d
	ld d, a
.not_poisoned
	call SwapTurn

.done
	pop hl
	ld [hl], e
	ld a, d
	or a
	ret z
	; cap damage
	ld a, $ff
	ld [hl], a
	ret