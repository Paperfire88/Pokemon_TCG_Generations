; // Status Inflicting Effects
EvolutionaryFlameEffect:
	call BurnEffect
	jp Quickfreeze_Paralysis50PercentEffect.animation
DragonsVenom50PercentEffect:
	ldtx de, DragonsVenomCheckText
	call TossCoin_BankB
	ret nc ; return if tails
	call PoisonEffect
	call BurnEffect
	ret c
	ld a, BURNED | POISONED
	ld [wNoEffectFromWhichStatus], a
	ret
SearingFlameEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz
	call IsPlayerTurn
	jr nc, .noPlayer
	call PlayerPickFireEnergyCardToDiscard	
.noPlayer	
	call DiscardSelectedEnergyEffect
	jr BurnEffect
FairyPollenEffect:
	call SleepEffect
	call SwapTurn
	call CreateEnergyCardListFromDiscardPile_OnlyBasic
	call SwapTurn
	ret c
	call CountCardsInDuelTempList
	cp 3
	ret c
	jr BurnEffect	
PumpkinTrickEffect:
	call SwapTurn
	call CreatePokemonCardListFromDiscardPile
	call SwapTurn
	ret c
	ld a, c
	cp 4
	ret c
	jr BurnEffect
JetAssaultEffect:
	call CheckIfyouhaveanFireEnergyEffect
	cp 1
	ret c ; no T attached
	jr BurnEffect
FirePunchEffect:
	ldtx de, IfHeadsplus10IfTailsBurnText
	call TossCoin_BankB
	jp c, Add10damageEffect
	jr BurnEffect
IgniteEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	jr BurnEffect
BurningPoisonEffect:
	call PoisonEffect
	jr BurnEffect	
Burn50PercentEffect:
	ldtx de, BurnCheckText
	call TossCoin_BankB
	ret nc ;Falltrough		
BurnEffect:
	call CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
	jr c, .burn
	ld de, SKELEDIRGE
	call CountPokemonIDInBothPlayAreas
	jr nc, .burn
	call ConfusionEffect
.burn	
	lb bc, BRN_STATUS, BURNED
	jp QueueStatusCondition
TwineedleEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 2
	call TossCoinATimes_BankB
	ld b, a
	ld e, a
	add a
	add e
	call ATimes10
	call SetDefiniteDamage
	ld a, b
	cp 2
	ret c
	jr PoisonEffect	
; If heads, defending Pokemon becomes poisoned
SpitPoison_Poison50PercentEffect:
	ldtx de, PoisonCheckText
	call TossCoin_BankB
	jr c, PoisonEffect
	ld a, ATK_ANIM_SPIT_POISON_SUCCESS
	ld [wLoadedAttackAnimation], a
	jp SetNoEffectFromStatus		
PoisonSporeEffect:
	call SleepEffect
	call OPcontrolsEvolvedpkmnCheck
	ret z
	jr PoisonEffect 	
ExtraEffectIfTEnergiesEffect:
	call CheckIfyouhaveanFightingEnergyEffect
	cp 1
	ret c ; no T attached, falltrough	
Poison50PercentEffect:
	ldtx de, PoisonCheckText
	call TossCoin_BankB
	ret nc
PoisonEffect:
	lb bc, CNF_SLP_PRZ, POISONED
	jp QueueStatusCondition
TEsffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin_BankB
	ret nc ; tails
	jr DoublePoisonEffect	
DoublePoisonEffect:
	lb bc, CNF_SLP_PRZ, DOUBLE_POISONED
	jp QueueStatusCondition
DeadlyToxinEffect:
	call IsPoisoned
	jr z, BurningPoisonEffect
	call PoisonEffect
	call CountNumberOfStatusOnDefendingPKMN
	ret z
	cp 2
	ret c
	jr ParalysisEffect
DoubleShockEffect:
	farcall FindElekid
	jr nc, Paralysis50PercentEffect
	ldtx de, ParalysisCheckText
	ld a, 2
	call TossCoinATimes_BankB
	ret nc
	jr ParalysisEffect
StunNeedleEffect:
	ld a, DUELVARS_ARENA_CARD_STAGE
	call GetNonTurnDuelistVariable
	ld a, [wLoadedCard2Stage]
	cp STAGE2
	ret nz
	call Deal20DamageToSelfEffect
	jr ParalysisEffect
; If heads, defending Pokemon becomes poisoned. If tails, defending Pokemon becomes confused
PunkRock_PoisonOrConfusionEffect:
	ldtx de, PoisonedIfHeadsParalysedIfTailsText
	call TossCoin_BankB
	jp c, PoisonEffect
	jr ParalysisEffect	
GigavoltEffect:
	ldtx de, IfHeadsplus30IfTailsParalysisText
	call TossCoin_BankB
	jr nc, ParalysisEffect
	jp Add30damageEffect
ElectroWebEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	call Deal10DamageToSelfEffect
	jr ParalysisEffect		
Paralysis50PercentEffect:
	ldtx de, ParalysisCheckText
	call TossCoin_BankB
	ret nc
ParalysisEffect:
	lb bc, PSN_DBLPSN, PARALYZED
	jp QueueStatusCondition
Rampage_Confusion50PercentEffect:
	call GetArenaCardDamageAndMaxHP
	call AddToDamage
	ldtx de, IfTailsYourPokemonBecomesConfusedText
	call TossCoin_BankB
	ret c ; heads
	jr SelfConfuseEffect	
MegatonHammerEffect:
	ldtx de, IfTailsYourPokemonBecomesConfusedText
	call TossCoin_BankB
	jp c, Add40damageEffect
	jr SelfConfuseEffect	
RageFistAfterDamageEffect:
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret z
	jr SelfConfuseEffect	
; Defending Pokemon and user become confused
FoulOdorEffect:
	call ConfusionEffect
	;falltrough	
SelfConfuseEffect:
	call SwapTurn
	call ConfusionEffect
	jp SwapTurn
; Defending Pokemon and user become confused
RoxieEffect:
	call FetchEffect
	call CheckIfyouhaveanDarknessEnergyEffect
	cp 1
	ret c ; no T attached
	call SwapTurn
	call SelfPoisonEffect
	call SwapTurn
	;falltrough	
SelfPoisonEffect:
	ld a, ATK_ANIM_OWN_CONFUSION
	call Func_2fea9
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and PSN_DBLPSN
	or POISONED
	ld [hl], a
	bank1call DrawDuelHUDs
	ret
; If heads, defending Pokemon becomes poisoned. If tails, defending Pokemon becomes confused
VenomPowder_PoisonConfusion50PercentEffect:
	call OPcontrolsEvolvedpkmnCheck
	jp nz, .heads
	ldtx de, VenomPowderCheckText
	call TossCoin_BankB
	ret nc ; return if tails

.heads
	call PoisonEffect
	call ConfusionEffect
	ret c
	ld a, CONFUSED | POISONED
	ld [wNoEffectFromWhichStatus], a
	ret
PsychicZenEffect:
	call IsActiveDamaged
	jr nz, ConfusionEffect
	jp Add30damageEffect
MagicalLeafEffect:
	call SwapTurn
	call CreateEnergyCardListFromDiscardPile_OnlyBasic
	call SwapTurn
	ret c
	call CountCardsInDuelTempList
	cp 3
	ret c
	jr Heal20Effect
MaliceTentacleEffect:
	call IsActiveDamaged
	jr z, ConfusionEffect
	;falltrough
Heal20Effect:
	ld de, 20
	jp ApplyAndAnimateHPRecovery
Heal10Effect:
	ld de, 10
	jp ApplyAndAnimateHPRecovery		
AbraConfusionEffect:
	call IsActiveDamaged
	jr z, ConfusionEffect
	ret
SuperPsiEffect:
	call AbraConfusionEffect
	cp 30
	ret c
	jp Add20damageEffect	
FoulGas_PoisonOrConfusionEffect:
	ldtx de, PoisonedIfHeadsConfusedIfTailsText
	call TossCoin_BankB
	jp c, PoisonEffect
	jr ConfusionEffect
CrabHammerEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
	jp ConfusionEffect			
ChemicalScaleEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	call BurnEffect
	jr ConfusionEffect	
AttractEffect:
	call VictreebelLure_SwitchDefendingPokemon
	jr ConfusionEffect
Confusion50PercentEffect:
	ldtx de, ConfusionCheckText
	call TossCoin_BankB
	ret nc
ConfusionEffect:
	lb bc, PSN_DBLPSN, CONFUSED
	jp QueueStatusCondition
DreamMistEffect:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	call DrowzeeLongDistanceHypnosisEffect
	;fallthrough
PlayAnimationPkmnpower:
	bank1call WaitAttackAnimation	
	bank1call ApplyStatusConditionQueue
	bank1call PrintFailedEffectText
	bank1call DrawDuelHUDs
	call c, WaitForWideTextBoxInput 
	ret
DrowzeeLongDistanceHypnosisEffect:
	ldtx de, SleepCheckText
	call TossCoin_BankB
	jr nc, .self
	jp SleepEffect
.self
	jp SelfSleepEffect
GaintBloomEffect:
	call CheckIfyouhaveanGrassEnergyEffect
	cp 4
	ret c ; no T attached
Bloom_ParalyzedOrSleepEffect:
	ldtx de, ParalyzedIfHeadsAsleepIfTailsText
	call TossCoin_BankB
	jp c, ParalysisEffect
	jr SleepEffect			
ToxicVibration_PoisonOrSleepEffect:
	ldtx de, PoisonedIfHeadsAsleepIfTailsText
	call TossCoin_BankB
	jp c, PoisonEffect
	jr SleepEffect	
ChaoticNoise_ConfusionOrSleepEffect:
	ldtx de, ConfusedIfHeadsAsleepIfTailsText
	call TossCoin_BankB
	jp c, ConfusionEffect
	jr SleepEffect
CryoMouthEffect:
	call OPcontrolsEvolvedpkmnCheck
	ret z
	jr SleepEffect				
IfAsleppHalfHP:
	call IsAsleep
	jr c, SleepEffect
	jp Add20damageEffect
IfAsleppHealHP:
	call IsAsleep
	jr c, SleepEffect
	jp HealingWind_PlayAreaHealEffect
PetalSpikeEffect:
	call CountHealedPKMN
	cp 1
	jp c, SleepingPoisonEffect.heads
	jr SleepEffect
DarkSlumberEffect:
	call IsAsleep
	jp z, SleepingPoisonEffect.heads
	jr SleepEffect		
Sleep50PercentEffect:
	ldtx de, SleepCheckText
	call TossCoin_BankB
	ret nc
SleepEffect:
	lb bc, PSN_DBLPSN, ASLEEP
;	fallthrough
QueueStatusCondition:
	ldh a, [hWhoseTurn]
	ld hl, wWhoseTurn
	cp [hl]
	jr nz, .can_induce_status
	ld hl, wTempNonTurnDuelistCardID
	cphl SUBSTITUTE_DOLL
	jr z, .cant_induce_status
	cphl MYSTERIOUS_FOSSIL
	jr z, .cant_induce_status
	; Snorlax Thick Skinned prevents it from being statused...
	cphl GARGANACL
	jr nz, .can_induce_status
	call SwapTurn
	xor a
	; ...unless already so, or if affected by Muk's Toxic Gas
	call CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
	call SwapTurn
	jr c, .can_induce_status

.cant_induce_status
	ld a, c
	ld [wNoEffectFromWhichStatus], a
	call SetNoEffectFromStatus
	or a
	ret

.can_induce_status
	ld hl, wStatusConditionQueueIndex
	push hl
	ld e, [hl]
	ld d, $0
	ld hl, wStatusConditionQueue
	add hl, de
	call SwapTurn
	ldh a, [hWhoseTurn]
	ld [hli], a
	call SwapTurn
	ld [hl], b ; mask of status conditions not to discard on the target
	inc hl
	ld [hl], c ; status condition to inflict to the target
	pop hl
	; advance wStatusConditionQueueIndex
	inc [hl]
	inc [hl]
	inc [hl]
	retscf
;TossCoin	
TossCoin_BankB:
	jp TossCoin
TossCoinATimes_BankB:
	jp TossCoinATimes
Func_2c08a:
	ld a, $1
	push de
	push af
	ld a, OPPACTION_TOSS_COIN_A_TIMES
	ldh [hOppActionTableIndex], a
	pop af
	pop de
	jp TossCoinATimes
SleepingGasEffect:
	call Sleep50PercentEffect
	jr nc, SetNoEffectFromStatus
	ret	
SetNoEffectFromStatus:
	ld a, EFFECT_FAILED_NO_EFFECT
	ld [wEffectFailed], a
	ret
HornHazard_NoDamage50PercentEffect:
	ldtx de, DamageCheckIfTailsNoDamageText
	call TossCoin_BankB
	jr c, .heads
	xor a
	call SetDefiniteDamage
	jr SetWasUnsuccessful
.heads
	ld a, ATK_ANIM_HIT
	ld [wLoadedAttackAnimation], a
	ret	
; If heads, prevent all damage done to user next turn
StiffenEffect:
	ld a, ATK_ANIM_PROTECT
	ld [wLoadedAttackAnimation], a
	ld a, SUBSTATUS1_NO_DAMAGE
	jp ApplySubstatus1ToDefendingCard
LeerEffect:
	ldtx de, IfHeadsOpponentCannotAttackText
	call TossCoin_BankB
	jr nc, SetWasUnsuccessful
	ld a, ATK_ANIM_LEER
	ld [wLoadedAttackAnimation], a
	ld a, SUBSTATUS2_CANNOT_ATTACK
	jp ApplySubstatus2ToDefendingCard	
TailWagEffect:
	ldtx de, IfHeadsOpponentCannotAttackText
	call TossCoin_BankB
	jr nc, SetWasUnsuccessful
	ld a, ATK_ANIM_LURE
	ld [wLoadedAttackAnimation], a
	ld a, SUBSTATUS2_CANNOT_ATTACK_THIS
	jp ApplySubstatus2ToDefendingCard				
SetWasUnsuccessful:
	ld a, EFFECT_FAILED_UNSUCCESSFUL
	ld [wEffectFailed], a
	ret
PutInPlayAreaAndDamageEffect:
	call NoTarget
	jr z, PutInPlayAreaEffect.shuffle
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	ld e, a
	call Put1DamageCounterOnTarget
	call IsPlayerTurn
	jr c, PutInPlayAreaEffect.shuffle
	ret	
PutInPlayAreaEffect:
	call NoTarget
	jr z, .shuffle
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	call IsPlayerTurn
	jr c, .shuffle
.display_card
	ldh a, [hTemp_ffa0]
	ldtx hl, PlacedOnTheBenchText
	bank1call DisplayCardDetailScreen
.shuffle
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	jr Func_2c0bd
EnergySearch_AddToHandEffect:
	call NoTarget
	jr z, Func_2c0bd
; add to hand
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
; display card in screen
	ldh a, [hTemp_ffa0]
	ldtx hl, WasPlacedInTheHandText
	bank1call DisplayCardDetailScreen
; falltrough
Func_2c0bd: ;Shuffle Deck and Play Animation	
	bank1call Func_4f2d
	jp ShuffleDeck
; return carry if Player is the Turn Duelist
IsPlayerTurn:
	ld a, DUELVARS_DUELIST_TYPE
	get_turn_duelist_var
	cp DUELIST_TYPE_PLAYER
	jr z, .player
	or a
	ret
.player
	retscf
; preserves bc
; //AiDamage//
Toxic_AIEffect:
	ld a, 20
	lb de, 20, 20
	jr UpdateExpectedAIDamage_AccountForPoison
ScoutFool_AIEffect:
	call CheckIfyouhaveanDarknessEnergyEffect
	cp 2
	ret c
; preserves bc
InflictPoison_AIEffect:
	ld a, 10
	lb de, 10, 10
	jr UpdateExpectedAIDamage_AccountForPoison
InflictBurn_AIEffect:
	ld a, 10
	lb de, 20, 20
	jr UpdateExpectedAIDamage_AccountForPoison
; preserves bc
PunkRock_AIEffect:
	ld a, 5
	lb de, 0, 10
	jr UpdateExpectedAIDamage
MayInflictPoison_AIEffect:
	ld a, 5
	lb de, 0, 10
;	fallthrough

; Stores information about the attack damage for AI purposes
; taking into account poison damage between turns.
; if target poisoned
;	[wAIMinDamage] <- [wDamage]
;	[wAIMaxDamage] <- [wDamage]
; else
;	[wAIMinDamage] <- [wDamage] + d
;	[wAIMaxDamage] <- [wDamage] + e
;	[wDamage]	  <- [wDamage] + a
UpdateExpectedAIDamage_AccountForPoison:
	push af
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and POISONED | DOUBLE_POISONED
	jr z, UpdateExpectedAIDamage.skip_push_af
	pop af
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ret
; Sets some variables for AI use
;	[wAIMinDamage] <- [wDamage] + d
;	[wAIMaxDamage] <- [wDamage] + e
;	[wDamage]      <- [wDamage] + a
UpdateExpectedAIDamage:
	push af
.skip_push_af
	ld hl, wDamage
	ld a, [hl]
	add d
	ld [wAIMinDamage], a
	ld a, [hl]
	add e
	ld [wAIMaxDamage], a
	pop af
	add [hl]
	ld [hl], a
	ret
Twineedle_AIEffect:
	ld a, 60 / 2
	lb de, 0, 60
	jp SetExpectedAIDamage	
FurySwipes10_AIEffect:
	ld a, 30 / 2
	lb de, 0, 30
	jp SetExpectedAIDamage	
HornHazard_AIEffect:
	ld a, 30 / 2
	lb de, 0, 30
	jr SetExpectedAIDamage
DoubleKick30_AIEffect:
	ld a, 60 / 2
	lb de, 0, 60
	jr SetExpectedAIDamage	
QuickAttack_AIEffect:
	ld a, (10 + 30) / 2
	lb de, 10, 30
	jr SetExpectedAIDamage
Burstinginferno_AIEffect:
	ld a, 70
	lb de, 70, 70
	jr SetExpectedAIDamage
StoneBarrage_AIEffect:
	ld a, 10
	lb de, 0, 100
	jr SetExpectedAIDamage	
FurySwipes20_AIEffect:
	ld a, 60 / 2
	lb de, 0, 60
	jr SetExpectedAIDamage
Thunderpunch_AIEffect:
	ld a, (20 + 30) / 2
	lb de, 20, 30
	jr SetExpectedAIDamage	
FuryAttack_AIEffect:
	ld a, (10 * 2) / 2
	lb de, 0, 20
	jr SetExpectedAIDamage
MachPunch_AIEffect:
	ld a, (10 + 10) / 2
	lb de, 10, 20
	jr SetExpectedAIDamage
EmberB_AIEffect:
	ld a, (20 + 30) / 2
	lb de, 20, 30 ; The AI now knows it will do either 30 or 60 damage.
	jr SetExpectedAIDamage
FlamethrowerB_AIEffect:
	ld a, 40
	lb de, 30, 50 
	jr SetExpectedAIDamage			
TDCommandAIEffect:
	call TDCommandEffect
	jr SetExpectedAIDamage	
ZCommand_AIEffect:
	call ZCommand_DamageBoostEffect
	jr SetExpectedAIDamage	
SatelliteBeam_AIEffect:
	call SatelliteBeam_DamageBoostEffect
	jr SetExpectedAIDamage	
CriticalStrikeEffectAIEffect:
	call CriticalStrikeEffect
	jr SetExpectedAIDamage
HexAIEffect:
	call HexEffect
	jr SetExpectedAIDamage
PoisonBoostAIEffect:
	call PoisonBoostEffect
	jr SetExpectedAIDamage	
BurnBoostAIEffect:
	call BurnBoostEffect
	jr SetExpectedAIDamage	
EnergyBurst_AIEffect:
	call EnergyBurst_MultiplierEffect
	jr SetExpectedAIDamage
IceShardEffectAIEffect:
	call IceShardEffect
	jr SetExpectedAIDamage
XScissor_AIEffect:
	call  XScissorEffect
	jr SetExpectedAIDamage		
BlackwingVengeance_AIEffect:
	call BlackwingVengeance_DamageBoostEffect
	jr SetExpectedAIDamage									
; Stores information about the attack damage for AI purposes
; [wDamage]      <- a (average amount of damage)
; [wAIMinDamage] <- d (minimum)
; [wAIMaxDamage] <- e (maximum)
SetExpectedAIDamage:
	ld [wDamage], a
	xor a
	ld [wDamage + 1], a
	ld a, d
	ld [wAIMinDamage], a
	ld a, e
	ld [wAIMaxDamage], a
	ret
Func_2c10b:
	ldh [hTempPlayAreaLocation_ff9d], a
	bank1call Func_61a1
	bank1call PrintPlayAreaCardList_EnableLCD
	bank1call Func_6194
	ret
; deal damage to all the turn holder's benched Pokemon
; input: a = amount of damage to deal to each Pokemon
DealDamageToAllBenchedPokemon:
	ld e, a
	ld d, $00
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	ld b, PLAY_AREA_ARENA
	jr .skip_to_bench
.loop
	push bc
	call DealDamageToPlayAreaPokemon_RegularAnim
	pop bc
.skip_to_bench
	inc b
	dec c
	jr nz, .loop
	ret

Func_2c12e:
	ld [wLoadedAttackAnimation], a
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld c, $0 ; neither WEAKNESS nor RESISTANCE
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call WaitAttackAnimation
	ret

; apply a status condition of type 1 identified by register a to the target
ApplySubstatus1ToDefendingCard:
	push af
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	pop af
	ld [hli], a
	ret

; apply a status condition of type 2 identified by register a to the target,
; unless prevented by wNoDamageOrEffect
ApplySubstatus2ToDefendingCard:
	push af
	call CheckNoDamageOrEffect
	jr c, .no_damage_orEffect
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS2
	call GetNonTurnDuelistVariable
	pop af
	ld [hl], a
	ld l, DUELVARS_ARENA_CARD_LAST_TURN_SUBSTATUS2
	ld [hl], a
	ret

.no_damage_orEffect
	pop af
	push hl
	bank1call DrawDuelMainScene
	pop hl
	ld a, l
	or h
	call nz, DrawWideTextBox_PrintText
	ret

; overwrites in wDamage, wAIMinDamage and wAIMaxDamage
; with the value in a.
SetDefiniteDamage:
	ld [wDamage], a
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	xor a
	ld [wDamage + 1], a
	ret

; overwrites wAIMinDamage and wAIMaxDamage
; with value in wDamage.
SetDefiniteAIDamage:
	ld a, [wDamage]
	ld [wAIMinDamage], a
	ld [wAIMaxDamage], a
	ret

; returns in a some random occupied Play Area location
; in Turn Duelist's Play Area.
PickRandomPlayAreaCard:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	call Random
	or a
	ret

; outputs in hl the next position
; in hTempList to place a new card,
; and increments hCurSelectionItem.
GetNextPositionInTempList:
	push de
	ld hl, hCurSelectionItem
	ld a, [hl]
	inc [hl]
	ld e, a
	ld d, $00
	ld hl, hTempList
	add hl, de
	pop de
	ret

CreateListOfLightningEnergyAttachedToArena:
	ld a, TYPE_ENERGY_LIGHTNING
	jr CreateListOfEnergyAttachedToArena

; creates in wDuelTempList list of attached Fire Energy cards
; that are attached to the Turn Duelist's Arena card.
CreateListOfFireEnergyAttachedToArena:
	ld a, TYPE_ENERGY_FIRE
	; fallthrough
; creates in wDuelTempList a list of cards that
; are in the Arena of the same type as input a.
; this is called to list Energy cards of a specific type
; that are attached to the Arena Pokemon.
; input:
;	a = TYPE_ENERGY_* constant
; output:
;	a = number of cards in list;
;	wDuelTempList filled with cards, terminated by $ff
CreateListOfEnergyAttachedToArena:
	ld b, a
	ld c, 0
	ld de, wDuelTempList
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next
	push de
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	pop de
	cp b
	jr nz, .next ; is same as input type?
	ld a, l
	ld [de], a
	inc de
	inc c
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop

	ld a, $ff
	ld [de], a
	ld a, c
	ret

; prints the text "<X> devolved to <Y>!" with
; the proper card names and levels.
; input:
;	d = deck index of the lower stage card
;	e = deck index of card that was devolved
PrintDevolvedCardNameAndLevelText:
	push de
	ld a, e
	call LoadCardDataToBuffer1_FromDeckIndex
	ld bc, wTxRam2
	ld hl, wLoadedCard1Name
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	ld [bc], a

	inc bc ; wTxRam2_b
	xor a
	ld [bc], a
	inc bc
	ld [bc], a

	ld a, d
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, 18
	call CopyCardNameAndLevel
	ld [hl], $00
	ldtx hl, PokemonDevolvedToText
	call DrawWideTextBox_WaitForInput
	pop de
	ret

HandleSwitchDefendingPokemonEffect:
	ld e, a
	cp $ff
	ret z

; check Defending Pokemon's HP
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	jr nz, .switch

; if 0, handle Destiny Bond first
	push de
	bank1call HandleDestinyBondSubstatus
	pop de

.switch
	call HandleNoDamageOrEffect
	ret c

; attack was successful, switch Defending Pokemon
	call SwapTurn
	call SwapArenaWithBenchPokemon

	xor a
	ld [wccc5], a
	ld [wDuelDisplayedScreen], a
	inc a
	ld [wDefendingWasForcedToSwitch], a
	call FerroCheck
	jp SwapTurn

; returns carry if Defending has No Damage or Effect
; if so, print its appropriate text.
HandleNoDamageOrEffect:
	call CheckNoDamageOrEffect
	ret nc
	ld a, l
	or h
	call nz, DrawWideTextBox_PrintText
	retscf

; applies HP recovery on Pokemon after an attack
; with HP recovery effect, and handles its animation.
; input:
;	d = damage effectiveness
;	e = HP amount to recover
ApplyAndAnimateHPRecovery:
	ld c, e
	ld b, d
	call MiracleScalesEffect
	jr c, .nobeauti
	jr .beauti
.nobeauti
	ld e, c	
	ld d, b
.beauti
	srl a
	bit 0, a
	jr z, .rounded
	add 5 ; round up HP to nearest 10
.rounded
	push de
	ld hl, wccbd
	ld [hl], e
	inc hl
	ld [hl], d

; get Arena card's damage
	call GetArenaCardDamageAndMaxHP
	pop de
	or a
	ret z ; return if no damage

; load correct animation
	push de
	ld a, ATK_ANIM_HEAL
	ld [wLoadedAttackAnimation], a
	lb bc, PLAY_AREA_ARENA, $1 ; arrow
	bank1call PlayAttackAnimation

; compare HP to be restored with max HP
; if HP to be restored would cause HP to
; be larger than max HP, cap it accordingly
	call GetArenaCardDamageAndMaxHP
	ld b, $00
	pop de
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	add e
	ld e, a
	ld a, 0
	adc d
	ld d, a
	; de = damage dealt + current HP
	; bc = max HP of card
	call CompareDEtoBC
	jr c, .skip_cap
	; cap de to value in bc
	ld e, c
	ld d, b

.skip_cap
	ld [hl], e ; apply new HP to arena card
	bank1call WaitAttackAnimation
	;fallthrough
SetHealedThisTurn:
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set HEALED_THIS_TURN_F, [hl]
	ret

MiracleScalesEffect:
	call CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
	jr c, .no_miracle
	ld de, BEAUTIFLY
	call CountPokemonIDInPlayArea
	jr z, .no_miracle
	ld a, e
	add 15
	ld e, a
	ret
.no_miracle
	retscf
EnergySwitch_PreconditionCheck:
	call Teleport_CheckBench
	ret c
CheckIfPlayAreaHasAnyEnergies:
	call CheckIfThereAreAnyEnergyCardsAttached
	ldtx hl, NoEnergyCardsAttachedToPokemonInYourPlayAreaText
	ret
; returns carry if Play Area has no damage counters.
CheckIfPlayAreaHasAnyDamage:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a
	ld e, PLAY_AREA_ARENA
.loop_play_area
	call GetCardDamageAndMaxHP
	or a
	ret nz ; found damage
	inc e
	dec d
	jr nz, .loop_play_area
	; no damage found
	retscf

; makes a list in wDuelTempList with the deck indices
; of Trainer cards found in Turn Duelist's Discard Pile.
; returns carry set if no Trainer cards found, and loads
; corresponding text to notify this.
CreateTrainerCardListFromDiscardPile:
; get number of cards in Discard Pile
; and have hl point to the end of the
; Discard Pile list in wOpponentDeckCards.
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	get_turn_duelist_var
	ld b, a
	add DUELVARS_DECK_CARDS
	ld l, a
	ld c, 0

	ld de, wDuelTempList
	inc b
	jr .next_card

.check_trainer
	ld a, [hl]
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_TRAINER
	jr nz, .next_card
	inc c
	ld a, [hl]
	ld [de], a
	inc de

.next_card
	dec l
	dec b
	jr nz, .check_trainer

	ld a, $ff ; terminating byte
	ld [de], a
	ld a, [wDuelTempList]
	cp $ff
	jr z, .no_trainers
	or a
	ret
.no_trainers
	ldtx hl, ThereAreNoTrainerCardsInDiscardPileText
	retscf
CreateSupporterCardListFromDiscardPile:
; get number of cards in Discard Pile
; and have hl point to the end of the
; Discard Pile list in wOpponentDeckCards.
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	call GetNonTurnDuelistVariable
	ld b, a
	add DUELVARS_DECK_CARDS
	ld l, a
	ld c, 0

	ld de, wDuelTempList
	inc b
	jr .next_card

.check_trainer
	ld a, [hl]
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_SUPPORTER
	jr nz, .next_card
	inc c
	ld a, [hl]
	ld [de], a
	inc de

.next_card
	dec l
	dec b
	jr nz, .check_trainer

	ld a, $ff ; terminating byte
	ld [de], a
	ld a, [wDuelTempList]
	cp $ff
	jr z, .no_trainers
	or a
	ret
.no_trainers
	ldtx hl, ThereAreNoTrainerCardsInDiscardPileText
	retscf
; makes a list in wDuelTempList with the deck indices
; of all basic energy cards found in Turn Duelist's Discard Pile.
CreateEnergyCardListFromDiscardPile_OnlyBasic:
	ld c, $01
	jr CreateEnergyCardListFromDiscardPile

; makes a list in wDuelTempList with the deck indices
; of all energy cards (including Double Colorless)
; found in Turn Duelist's Discard Pile.
CreateEnergyCardListFromDiscardPile_AllEnergy:
	ld c, $00
;	fallthrough

; makes a list in wDuelTempList with the deck indices
; of energy cards found in Turn Duelist's Discard Pile.
; if (c == 0), all energy cards are allowed;
; if (c != 0), double colorless energy cards are not included.
; returns carry if no energy cards were found.
CreateEnergyCardListFromDiscardPile:
; get number of cards in Discard Pile
; and have hl point to the end of the
; Discard Pile list in wOpponentDeckCards.
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	get_turn_duelist_var
	ld b, a
	add DUELVARS_DECK_CARDS
	ld l, a

	ld de, wDuelTempList
	inc b
	jr .next_card

.check_energy
	ld a, [hl]
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	and TYPE_ENERGY
	jr z, .next_card

; if (c != $00), then we dismiss Double Colorless
; energy cards found.
	ld a, c
	or a
	jr z, .copy
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr nc, .next_card

.copy
	ld a, [hl]
	ld [de], a
	inc de

; goes through Discard Pile list
; in wOpponentDeckCards in descending order.
.next_card
	dec l
	dec b
	jr nz, .check_energy

.terminating_byte
	ld a, $ff
	ld [de], a

; check if any energy card was found
; by checking whether the first byte
; in wDuelTempList is $ff.
; if none were found, return carry.
	ld a, [wDuelTempList]
	cp $ff
	jp z, SetCarryEF
	or a
	ret
; returns carry if Deck is empty
CheckIfDeckIsEmpty:
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ldtx hl, NoCardsLeftInTheDeckText
	cp DECK_SIZE
	ccf
	ret
; loads in hl the pointer to attack's name.
; input:
;	d = deck index of card
; 	e = attack index (0 = first attack, 1 = second attack)
GetAttackName:
	ld a, d
	call LoadCardDataToBuffer1_FromDeckIndex
	ld hl, wLoadedCard1Atk1Name
	inc e
	dec e
	jr z, .load_name
	ld hl, wLoadedCard1Atk2Name
.load_name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

; returns carry if Defending Pokemon
; doesn't have an attack.
CheckIfDefendingPokemonHasAnyAttack:
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Atk1Category]
	cp POKEMON_POWER
	jr nz, .has_attack
	ld hl, wLoadedCard2Atk2Name
	ld a, [hli]
	or [hl]
	jr nz, .has_attack
	call SwapTurn
	retscf
.has_attack
	call SwapTurn
	or a
	ret

; overwrites HP and Stage data of the card that was
; devolved in the Play Area to the values of new card.
; if the damage exceeds HP of pre-evolution,
; then HP is set to zero.
; input:
;	a = card index of pre-evolved card
UpdateDevolvedCardHPAndStage:
	push bc
	push de
	push af
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetCardDamageAndMaxHP
	ld b, a ; store damage
	ld a, e
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	pop af

	ld [hl], a
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, e
	add DUELVARS_ARENA_CARD_HP
	ld l, a
	ld a, [wLoadedCard2HP]
	sub b ; subtract damage from new HP
	jr nc, .got_hp
	; damage exceeds HP
	xor a ; 0 HP
.got_hp
	ld [hl], a
	ld a, e
; overwrite card stage
	add DUELVARS_ARENA_CARD_STAGE
	ld l, a
	ld a, [wLoadedCard2Stage]
	cp STAGE1
	jr nz, .got_stage
	ld a, [wAllStagesIndices]
	cp $ff
	ld a, [wLoadedCard2Stage]
	jr nz, .got_stage
	xor a
.got_stage
	ld [hl], a	
	pop de
	pop bc
	ret

; reset various status after devolving card.
ResetDevolvedCardStatus:
; if it's Arena card, clear status conditions
	ldh a, [hTempPlayAreaLocation_ff9d]
	or a
	call z, ClearAllStatusConditions
.skip_clear_status
; reset changed color status
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_CHANGED_TYPE
	get_turn_duelist_var
	ld [hl], $00
; reset C2 flags
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_FLAGS
	ld l, a
	ld [hl], $00
	ret

; prompts the Player with a Yes/No question
; whether to quit the screen, even though
; they can select more cards from list.
; [hCurSelectionItem] holds number of cards
; that were already selected by the Player.
; input:
;	- a = total number of cards that can be selected
; output:
;	- carry set if "No" was selected
AskWhetherToQuitSelectingCards:
	ld hl, hCurSelectionItem
	sub [hl]
	ld l, a
	ld h, $00
	call LoadTxRam3
	ldtx hl, YouCanSelectMoreCardsQuitText
	jp YesOrNoMenuWithText

; handles the selection of a forced switch by AI opponent or by the player.
; outputs the Play Area location of the chosen bench card in hTempPlayAreaLocation_ff9d.
DuelistSelectForcedSwitch:
	ld a, DUELVARS_DUELIST_TYPE
	call GetNonTurnDuelistVariable
	cp DUELIST_TYPE_PLAYER
	jr z, .player

; AI opponent
	call SwapTurn
	bank1call AIDoAction_ForcedSwitch
	call SwapTurn

	ld a, [wPlayerAttackingAttackIndex]
	ld c, a
	ld a, [wPlayerAttackingCardIndex]
	ld b, a
	ld a, [wPlayerAttackingCardID + 0]
	ld e, a
	ld a, [wPlayerAttackingCardID + 1]
	ld d, a
	call CopyAttackDataAndDamage_FromCardID
	jp UpdateArenaCardIDsAndClearTwoTurnDuelVars

.player
	ldtx hl, SelectPkmnOnBenchToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	bank1call HasAlivePokemonInBench
	ld a, $01
	ld [wPlayAreaSelectAction], a
.asm_2c4c0
	bank1call OpenPlayAreaScreenForSelection
	jr c, .asm_2c4c0
	jp SwapTurn

; returns in a the card index of energy card
; attached to Defending Pokemon
; that is to be discarded by the AI for an effect.
; outputs $ff is none was found.
; output:
;	a = deck index of attached energy card chosen
AIPickEnergyCardToDiscardFromDefendingPokemon:
	call SwapTurn
	call GetArenaCardAttachedEnergies

	xor a
	call CreateArenaOrBenchEnergyCardList
	jr nc, .has_energy
	; no energy, return
	ld a, $ff
	jr .done

.has_energy
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	ld e, COLORLESS
	ld a, [wAttachedEnergies + COLORLESS]
	or a
	jr nz, .pick_color ; has colorless attached?

	; no colorless energy attached.
	; if its colorless Pokemon, just
	; pick any energy card at random...
	ld a, [wLoadedCard1Type]
	cp COLORLESS
	jr nc, .choose_random

	; ...if not, check if it has its
	; own color energy attached.
	; if it doesnt, pick at random.
	ld e, a
	ld d, $00
	ld hl, wAttachedEnergies
	add hl, de
	ld a, [hl]
	or a
	jr z, .choose_random

; pick attached card with same color as e
.pick_color
	ld hl, wDuelTempList
.loop_energy
	ld a, [hli]
	cp $ff
	jr z, .choose_random
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	and TYPE_PKMN
	cp e
	jr nz, .loop_energy
	dec hl

.done_chosen
	ld a, [hl]
.done
	jp SwapTurn

.choose_random
	call CountCardsInDuelTempList
	ld hl, wDuelTempList
	call ShuffleCards
	jr .done_chosen

; handles AI logic to pick attack for Amnesia
AIPickAttackForAmnesia:
; load Defending Pokemon attacks
	call SwapTurn
	call GetArenaPkmnAttachedEnergiesColor
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld d, a
	call LoadCardDataToBuffer2_FromDeckIndex
; if has no attack 1 name, return
	ld hl, wLoadedCard2Atk1Name
	ld a, [hli]
	or [hl]
	jr z, .chosen

; if Defending Pokemon has enough energy for second attack, choose it
	ld e, SECOND_ATTACK
	bank1call _CheckIfEnoughEnergiesToAttack
	jr nc, .chosen
; otherwise if first attack isn't a Pkmn Power, choose it instead.
	ld e, FIRST_ATTACK_OR_PKMN_POWER
	ld a, [wLoadedCard2Atk1Category]
	cp POKEMON_POWER
	jr nz, .chosen
; if it is a Pkmn Power, choose second attack.
	ld e, SECOND_ATTACK
.chosen
	ld a, e
	jp SwapTurn
SweetSpike_AI_Selection:	
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	jr nz, GetBenchPokemonWithLowestHP2
	retscf
GetBenchPokemonWithLowestHP2:
	call SwapTurn
	call GetBenchPokemonWithLowestHP
	jp SwapTurn
; Return in a the PLAY_AREA_* of the non-turn holder's Pokemon card in bench with the lowest (remaining) HP.
; if multiple cards are tied for the lowest HP, the one with the highest PLAY_AREA_* is returned.
GetBenchPokemonWithLowestHP:
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	lb de, PLAY_AREA_ARENA, $ff
	ld b, d
	ld a, DUELVARS_BENCH1_CARD_HP
	get_turn_duelist_var
	jr .start
; find Play Area location with least amount of HP
.loop_bench
	ld a, e
	cp [hl]
	jr c, .next ; skip if HP is higher
	ld e, [hl]
	ld d, b

.next
	inc hl
.start
	inc b
	dec c
	jr nz, .loop_bench

	ld a, d
	jp SwapTurn

DrawSymbolOnPlayAreaCursor:
	ld c, a
	add a
	add c
	add 2
	; a = 3*a + 2
	ld c, a
	ld a, b
	ld b, 0
	jp WriteByteToBGMap0

PlayAreaSelectionMenuParameters:
	db 0, 0 ; cursor x, cursor y
	db 3 ; y displacement between items
	db MAX_PLAY_AREA_POKEMON ; number of items
	db SYM_CURSOR_R ; cursor tile number
	db SYM_SPACE ; tile behind cursor
	dw NULL ; function pointer if non-0

BenchSelectionMenuParameters:
	db 0, 3 ; cursor x, cursor y
	db 3 ; y displacement between items
	db MAX_PLAY_AREA_POKEMON ; number of items
	db SYM_CURSOR_R ; cursor tile number
	db SYM_SPACE ; tile behind cursor
	dw NULL ; function pointer if non-0
PutSelectedCardInDiscardPile:
	ld hl, hTempList
	ld a, [hli]
	call RemoveCardFromHand
	jp PutCardInDiscardPile
; outputs in hTemp_ffa0 the result of the coin toss (0 = tails, 1 = heads).
; in case it was heads, stores in hTempPlayAreaLocation_ffa1
; the PLAY_AREA_* location of the Bench Pokemon that was selected for switch.
TerrorStrike_50PercentSelectSwitchPokemon:
	xor a
	ldh [hTemp_ffa0], a

; return failure if no Pokemon to switch to
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	ret c

; toss coin and store whether it was tails (0) or heads (1) in hTemp_ffa0.
; return if it was tails.
	ldtx de, IfHeadsChangeOpponentsActivePokemonText
	call Func_2c08a
	ldh [hTemp_ffa0], a
	ret nc

	call DuelistSelectForcedSwitch
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

; if coin toss at hTemp_ffa0 was heads and its possible,
; switch the Defending Pokemon
TerrorStrike_SwitchDefendingPokemon:
	ldh a, [hTemp_ffa0]
	or a
	ret z
	ldh a, [hTempPlayAreaLocation_ffa1]
	jp HandleSwitchDefendingPokemonEffect

; return carry if there are no Pokemon cards in the non-turn holders bench
VictreebelLure_AssertPokemonInBench:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ldtx hl, EffectNoPokemonOnTheBenchText
	cp 2
	ret

DriveOff_SelectSwitchPokemon:
	ldtx de, IfHeadsHealIsSuccessfulText
	call TossCoin_BankB
	ldh [hTemp_ffa0], a ; store coin result
	ret nc
	;fallthrough
; return in hTempPlayAreaLocation_ffa1 the PLAY_AREA_* location
; of the Bench Pokemon that was selected for switch
VictreebelLure_SelectSwitchPokemon:
	call VictreebelLure_AssertPokemonInBench
	ret c
	ldtx hl, SelectPkmnOnBenchToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	bank1call HasAlivePokemonInBench
.select_pokemon
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select_pokemon
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	jp SwapTurn

; Return in hTemp_ffa0 the PLAY_AREA_* of the non-turn holders Pokemon card in bench with the lowest (remaining) HP.
; if multiple cards are tied for the lowest HP, the one with the highest PLAY_AREA_* is returned.
VictreebelLure_GetBenchPokemonWithLowestHP:
	call GetBenchPokemonWithLowestHP
	ldh [hTemp_ffa0], a
	ret

FlareCommand_GetBenchPokemonWithLowestHP:
	call GetBenchPokemonWithLowestHP
	ldh [hTemp_ffa0], a
	jp AIPickFireEnergyCardToDiscard

VinePullEffect:
	call VictreebelLure_AssertPokemonInBench
	ret c
; Defending Pokemon is swapped out for the one with the PLAY_AREA_* at hTemp_ffa0
; unless Mew's Neutralizing Shield or Haunter's Transparency prevents it.
VictreebelLure_SwitchDefendingPokemon:
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld e, a
	call HandleNShieldAndTransparency
	call nc, SwapArenaWithBenchPokemon
	call SwapTurn
	xor a
	ld [wDuelDisplayedScreen], a
	jp FerroCheck

; If heads, defending Pokemon cant retreat next turn
AcidEffect:
	ldtx de, AcidCheckText
	call TossCoin_BankB
	ret nc
	jp UnableRetreatEffect
; During your next turn, double damage
SwordsDanceEffect:
	ld hl, wTempTurnDuelistCardID + 1
	cphl SCYTHER
	ret nz
	ld a, SUBSTATUS1_NEXT_TURN_DOUBLE_DAMAGE
	jp ApplySubstatus1ToDefendingCard
LeechLifeEffect:
	ld hl, wDealtDamage
	ld e, [hl]
	inc hl
	ld d, [hl]
	jp ApplyAndAnimateHPRecovery
ExeggcuteLeechSeedEffect:
	ld hl, wDealtDamage
	ld a, [hli]
	or a
	ret z ; return if no damage dealt
	jp Heal10Effect
ImpactHealEffect:
	ld hl, wDealtDamage
	ld a, [hli]
	or a
	ret z ; return if no damage dealt
	jp Heal20Effect
SoulDrain_HealEffect:	
	call CountEachCardReturnedEffect
	ret z
	call ATimes10
	ld e, a
	inc a
	ld d, a
	jp ApplyAndAnimateHPRecovery
MagmaRecycle_DrawEffect: ; for each Returned card draw a card.
	call CountEachCardReturnedEffect
	ret z
	ld c, a
	jp BillEffect.loop_draw
FoulGas_AIEffect:
	ld a, 5
	lb de, 0, 10
	jp UpdateExpectedAIDamage
CheckDeckAndPlayArea2:
	farcall CheckDeckAndPlayArea
	ret
CheckPlayArea:	
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ldtx hl, NoSpaceOnTheBenchText
	cp MAX_PLAY_AREA_POKEMON
	ccf
	ret
PutInPlayAreEvoEffect:
	call PutInPlayAreaEffect
	; make it count as a Basic Pokémon
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	dec a
	add DUELVARS_ARENA_CARD_STAGE
	ld l, a
	xor a  ; BASIC
	ld [hl], a
	ret
EnergyCrushEffect:
	call Psychic_DamageBoostEffect
	; falltrough	
TeleportBlast_BeforeDamageEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret nz ; has switching
	ld a, ATK_ANIM_PSYCHIC_HIT
	ld [wLoadedAttackAnimation], a
	ret	
; returns carry if no Pokemon on Bench
Teleport_CheckBench:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ldtx hl, ThereAreNoPokemonOnBenchText
	cp 2
	ret
Teleport_PlayerSelectEffect2:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call Teleport_CheckBench
	ret c
	jr Teleport_PlayerSelectEffect.select
SilentFateEffect:
	call SleepEffect
	call IgniteEffect
	jr Teleport_PlayerSelectEffect
FrogadierAreEffect:
	call PutInPlayAreaEffect
	; falltrough	
Teleport_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call Teleport_CheckBench
	ret c
	; prompt player if they want to switch out
	ldtx hl, SwitchOutPromptText
	call YesOrNoMenuWithText
	ret c ; no selected
.select
	ldtx hl, SelectPkmnOnBenchToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInBench
.select_switch_in
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select_switch_in
	ldh [hTemp_ffa0], a
	ret
Teleport_AISelectEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	call Random
	ldh [hTemp_ffa0], a
	ret
FlipTurn_SwitchEffect:
	call Teleport_SwitchEffect
	lb de, 0, 20
	jp ApplyAndAnimateHPRecovery 
TeleportBlast_SwitchEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z ; no switching
	; falltrough
Teleport_SwitchEffect: ; Normal Switch effect, no optional.
	ldh a, [hTemp_ffa0]
	ld e, a
	call SwapArenaWithBenchPokemon
	xor a
	ld [wDuelDisplayedScreen], a
	jp FerroCheck
BigEggsplosion_AIEffect:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	call SetDamageToATimes20
	inc h
	jr nz, .capped
	ld l, 255
.capped
	ld a, l
	ld [wAIMaxDamage], a
	srl a
	ld [wDamage], a
	xor a
	ld [wAIMinDamage], a
	ret

; Flip coins equal to attached energies; deal 20x number of heads
BigEggsplosion_MultiplierEffect:
	call GetArenaCardAttachedEnergies
	ld hl, 20
	call LoadTxRam3
	ld a, [wTotalAttachedEnergies]
	ldtx de, DamageCheckIfHeadsXDamageText
	call TossCoinATimes_BankB
;	fallthrough

; set damage to 20*a. Also return result in hl
SetDamageToATimes20:
	ld l, a
	ld h, $00
	ld e, l
	ld d, h
	add hl, hl
	add hl, hl
	add hl, de
	add hl, hl
	add hl, hl
	ld a, l
	ld [wDamage], a
	ld a, h
	ld [wDamage + 1], a
	ret
BoyfriendsEffect:
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld c, 0
.loop
	ld a, [hl]
	cp $ff
	jr z, .done
	call GetCardIDFromDeckIndex
	cp16 VOLBEAT
	jr nz, .next
	inc c
.next
	inc hl
	jr .loop
.done
; c holds number of Volbeat found in Play Area
	ld a, c
	add a
	jp Atimes10AndAddtoDamage ; adds 2 * 10 * c
FurySwipes10_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 3
	call TossCoinATimes_BankB
	call ATimes10
	jp SetDefiniteDamage
WaveCrashEffect:
	ld a, 2
	call TossCoinATimes_BankB
	jp z, Discard2cardsfromyourDeck
	cp 2
	jp nc, Discard6Effect
	call SwapTurn
	call DiscardtopCardsffect
	call SwapTurn
	ld a, 3
	jp DiscardtopCardsffect
DefenderSearch_PlayerSelectEffect:
	farcall DefenderSearchEffect
	ret	
NidoranFCallForFamily_PlayerSelectEffect:
	farcall NidoranFCallForFamily_PlayerSelectEffect2
	ret
DoubleKick30_MultiplierEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 2
	call TossCoinATimes_BankB
	ld e, a
	add a
	add e
	call ATimes10
	jp SetDefiniteDamage

SwitchingCupsEffect:
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromHand
	call PutCardInDiscardPile
	call GlowAnimationsEffect
	ldtx hl, NoGrassEnergyText
	call DrawWideTextBox_WaitForInput
	call Whirlwind_SelectEffect
	jr c, .next
	; play whirlwind animation
	ld a, ATK_ANIM_GUST_OF_WIND
	call Func_2fea9
	call Whirlwind_SwitchEffect
.next
	call SwapTurn
	call GlowAnimationsEffect
	call Whirlwind_SelectEffect
	jr c, .end
	call Whirlwind_SwitchEffect
.end
	jp SwapTurn

Whirlwind_SelectEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp 2
	jr nc, .has_bench
	; no bench, do not do effect
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret
.has_bench
	call DuelistSelectForcedSwitch
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ret

Whirlwind_SwitchEffect:
	ldh a, [hTemp_ffa0]
	jp HandleSwitchDefendingPokemonEffect

ChikoritaLeechSeedEffect:
	ld hl, wDealtDamage
	ld a, [hli]
	or [hl]
	ret z ; return if no damage dealt
	lb de, 0, 30
	jp ApplyAndAnimateHPRecovery

SearchPlayAreaForXEnergy: ; search in Play Area for at least 1 Energy of X type loaded in b
.loop_deck
	ld a, [hl]
	and CARD_LOCATION_PLAY_AREA
	jr z, .next
	push hl
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	pop hl
	cp b
	ret z
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_deck	
; returns carry if no Grass Energy in Play Area
EnergyTrans_CheckPlayArea:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ldh a, [hTempPlayAreaLocation_ff9d]
	call CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
	ret c ; cannot use Pkmn Power

; search in Play Area for at least 1 Grass Energy type
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
	ld b, TYPE_ENERGY_GRASS
	call SearchPlayAreaForXEnergy
	ret nc

; none found
	ldtx hl, NoGrassEnergyText
	retscf
ShiftGear_PrintProcedure:
	ldtx hl, ProcedureForShiftGearText
	jr EnergyTrans_PrintProcedure.next
EnergyTrans_PrintProcedure:
	ldtx hl, ProcedureForEnergyTransferText
.next	
	bank1call DrawWholeScreenTextBox
	or a
	ret
TransferInitialEffect:
	ld a, DUELVARS_DUELIST_TYPE
	get_turn_duelist_var
	cp DUELIST_TYPE_PLAYER
	jr z, .player
; not player
	bank1call Func_61a1
	bank1call PrintPlayAreaCardList_EnableLCD
	ret
.player
	xor a
	ldh [hCurSelectionItem], a
	bank1call Func_61a1
	ret 
TransferTakeEnergyEffect:
	ldh [hAIEnergyTransEnergyCard], a
	; temporarily take card away to draw Play Area
	call AddCardToHand
	bank1call PrintPlayAreaCardList_EnableLCD
	ldh a, [hAIPkmnPowerEffectParam]
	ld e, a
	ldh a, [hAIEnergyTransEnergyCard]
	; give card back
	jp PutHandCardInPlayArea
MovingAnEnergyCardEffect:
.loop_input_put
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_put
	cp -1 ; b press?
	jr z, .remove_symbol

; a press
	ldh [hCurSelectionItem], a
	ldh [hAIEnergyTransPlayAreaLocation], a
	ld a, OPPACTION_6B15
	ldh [hOppActionTableIndex], a
	ldh a, [hAIEnergyTransPlayAreaLocation]
	ld e, a
	ldh a, [hAIEnergyTransEnergyCard]
	; give card being held to this Pokemon
	call AddCardToHand
	call PutHandCardInPlayArea

.remove_symbol
	ldh a, [hAIPkmnPowerEffectParam]
	ld b, SYM_SPACE
	call DrawSymbolOnPlayAreaCursor
	jp EraseCursor	
EnergyTrans_TransferEffect:
	call TransferInitialEffect
	.draw_play_area
	bank1call PrintPlayAreaCardList_EnableLCD
	push af
	ldh a, [hCurSelectionItem]
	ld hl, PlayAreaSelectionMenuParameters
	call InitializeMenuParameters
	pop af
	ld [wNumMenuItems], a
; handle the action of taking a Grass Energy card
.loop_input_take
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_take
	cp -1 ; b press?
	ret z

; a press
	ldh [hAIPkmnPowerEffectParam], a
	ldh [hCurSelectionItem], a
	call CheckIfCardHasGrassEnergyAttached
	jr c, .play_sfx ; no Grass attached
	call TransferTakeEnergyEffect
	; draw Grass symbol near cursor
	ldh a, [hAIPkmnPowerEffectParam]
	ld b, SYM_GRASS
	call DrawSymbolOnPlayAreaCursor

; handle the action of placing a Grass Energy card
	call MovingAnEnergyCardEffect
	jr .draw_play_area

.play_sfx
	call Func_3794
	jr .loop_input_take
ShiftGear_TransferEffect2:
	farcall ShiftGear_TransferEffect
	ret
EnergyTrans_AIEffect:
	ldh a, [hAIEnergyTransPlayAreaLocation]
	ld e, a
	ldh a, [hAIEnergyTransEnergyCard]
	call AddCardToHand
	call PutHandCardInPlayArea
	bank1call PrintPlayAreaCardList_EnableLCD
	ret
CheckIfCardHasGrassEnergyAttached:
	farcall CheckIfCardHasGrassEnergyAttached2
	ret
CompareRetreatCostBetweenActives:
	call _DamagePerOpponentRetreatCost
	xor a
	jr nz, .nonzero
	ld a, 1
.nonzero	
	ld b, a
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardRetreatCost
	ret	
SteelTackleEffect:
	call CompareRetreatCostBetweenActives
	cp b
	ret nc
	call GlowAnimationsEffect
	; falltrough	
ExpandEffect:
	ld a, SUBSTATUS1_REDUCE_BY_10
	jp ApplySubstatus1ToDefendingCard
AdamantinePressEffect:
	call ExpandEffect
	call CheckIfArenaPKMNhasAStatus
	ret z
	jr MinimizeEffect
Reduce20Damage50percentEffect:
	ldtx de, Reduce20DamageCheckText
	call TossCoin_BankB
	ret nc ;Falltrough	
MinimizeEffect:
	ld a, SUBSTATUS1_REDUCE_BY_20
	jp ApplySubstatus1ToDefendingCard
VenomPowder_AIEffect:
	ld a, 5
	lb de, 0, 10
	jp UpdateExpectedAIDamage
SolarPower_RemoveStatusEffect:
	ld a, ATK_ANIM_HEAL_BOTH_SIDES
	ld [wLoadedAttackAnimation], a
	bank1call Func_7415
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld c, $00
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call WaitAttackAnimation

	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	ld l, DUELVARS_ARENA_CARD_STATUS
	ld [hl], NO_STATUS

	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	ld [hl], NO_STATUS
	bank1call DrawDuelHUDs
	ret
GarchompWaterGunEffect:
	lb bc, 3, 0
	jp ApplyExtraWaterEnergyDamageBonus
HydroPumpEffect:
	lb bc, 3, 0 ; needs 3 water energy, 0 colorless
	farcall ApplyExtraWaterEnergyDamageBonus2
	ret

HydroPumpEffect2:
	lb bc, 1, 2
	farcall ApplyExtraWaterEnergyDamageBonus2
	ret

Flail_AIEffect:
	call Flail_HPCheck
	jp SetDefiniteAIDamage

Flail_HPCheck:
	call GetArenaCardDamageAndMaxHP
	jp SetDefiniteDamage
DarkForestEffect:
	call GetOppWeaknessType
	cp WR_PSYCHIC
	ret nz
	call GlowAnimationsEffect
	jr HeadacheEffect
PsychicLockEffect:	
	call EqualHandsCheck
	ret nz ; Falltrough
HeadacheEffect:
	ldtx hl, ItemLockEffectText
	call DrawWideTextBox_PrintText
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetNonTurnDuelistVariable
	set SUBSTATUS3_HEADACHE_F, [hl]
	ret
PreventPokePowers50PercentEffect:
	ldtx de, PowersCheckText
	call TossCoin_BankB
	ret nc ;Falltrough	
PreventPokePowersEffect:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS3
	call GetNonTurnDuelistVariable
	set SUBSTATUS3_NO_POKEPOWERS_F, [hl]
	ret
SeadraWaterGunEffect:
	lb bc, 1, 1
	jp ApplyExtraWaterEnergyDamageBonus

AgilityEffect:
	ldtx de, IfHeadsDoNotReceiveDamageOrEffectText
	call TossCoin_BankB
	ret nc ; return if tails
	ld a, ATK_ANIM_AGILITY_PROTECT
	ld [wLoadedAttackAnimation], a
	ld a, SUBSTATUS1_IMMUNITY
	jp ApplySubstatus1ToDefendingCard
VaporeonWaterGunEffect:
	lb bc, 2, 1
	jp ApplyExtraWaterEnergyDamageBonus

; returns carry if Arena card has no Water Energy attached
; or if it doesn't have any damage counters.
StarmieRecover_CheckEnergyHP:
	call Water_CheckEnergyEffect
	ret c ; return if not enough energy
	call GetCardDamageAndMaxHP
	ldtx hl, NoDamageCountersText
	cp 10
	ret ; return carry if no damage

StarmieRecover_PlayerSelectEffect:
	call IsPlayerTurn
	jp nc, StarmieRecover_AISelectEffect
	ld a, TYPE_ENERGY_WATER
	call CreateListOfEnergyAttachedToArena
	xor a ; PLAY_AREA_ARENA
	bank1call DisplayEnergyDiscardScreen
.loop_input
	bank1call HandleEnergyDiscardMenuInput
	ret c
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a ; store card chosen
	ret

StarmieRecover_AISelectEffect:
	ld a, TYPE_ENERGY_WATER
	call CreateListOfEnergyAttachedToArena
	ld a, [wDuelTempList] ; pick first card
	ldh [hTemp_ffa0], a
	ret

Water_CheckEnergyEffect:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + WATER]
	ldtx hl, NotEnoughWaterEnergyText
	cp 1
	ret ; return if not enough energy

BounceEnergy_BounceEffect:
  ldh a, [hTemp_ffa0]
  cp $ff
  ret z
  call PutCardInDiscardPile
  call MoveDiscardPileCardToHand
  call AddCardToHand
  ld d, a
  call IsPlayerTurn  ; preserves bc, de
  ld a, d
  ret c
  ldtx hl, WasPlacedInTheHandText
  bank1call DisplayCardDetailScreen
  ret

WaterDripEffect:
	call BounceEnergy_BounceEffect
	jp FetchEffect

AquaJetEffect:
	call BounceEnergy_BounceEffect
	jp Blizzard_BenchDamageEffect.opp_bench
AskThePlayerYesorNo:
	call PlayerYesNoEffect
	ldh a, [hTemp_ffa0]
	or a
	ret
StarmieRecover_DiscardEffect:
	ldh a, [hTemp_ffa0]
	jp PutCardInDiscardPile

StarmieRecover_HealEffect:
	call GetArenaCardDamageAndMaxHP
	ld e, a ; all damage for recovery
	ld d, 0
	jp ApplyAndAnimateHPRecovery

SmokescreenEffect:
	ld a, SUBSTATUS2_SMOKESCREEN
	jp ApplySubstatus2ToDefendingCard

PlayerPickAttackForAmnesia:
	ldtx hl, ChooseAttackOpponentWillNotBeAbleToUseText
	call DrawWideTextBox_WaitForInput
	farcall HandleDefendingPokemonAttackSelection
	ld a, e
	ldh [hTemp_ffa0], a
	ret

; applies the Amnesia effect on the defending Pokemon,
; for the attack index in hTemp_ffa0.
ApplyAmnesiaToAttack:
	ld a, SUBSTATUS2_AMNESIA
	call ApplySubstatus2ToDefendingCard
	ld a, [wNoDamageOrEffect]
	or a
	ret nz ; no effect

; set selected attack as disabled
	ld a, DUELVARS_ARENA_CARD_DISABLED_ATTACK_INDEX
	call GetNonTurnDuelistVariable
	ldh a, [hTemp_ffa0]
	ld [hl], a

	ld l, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	ld [hl], LAST_TURN_EFFECT_AMNESIA

	call IsPlayerTurn
	ret c ; return if Player

; the rest of the routine if for Opponent
; to announce which attack was used for Amnesia.
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld d, a
	ldh a, [hTemp_ffa0]
	ld e, a
	call GetAttackName
	call LoadTxRam2
	ldtx hl, WasChosenForTheEffectOfAmnesiaText
	call DrawWideTextBox_WaitForInput
	jp SwapTurn
WaterGunEffect:
	lb bc, 1, 0
	jp ApplyExtraWaterEnergyDamageBonus
Blizzard_BenchDamage50PercentEffect:
	ldtx de, DamageToOppBenchIfHeadsDamageToYoursIfTailsText
	call TossCoin_BankB
	ldh [hTemp_ffa0], a ; store coin result
	ret
Selfdestruct80DMGEffect:
	ld a, 80
	call DealRecoilDamageToSelf
	call Blizzard_BenchDamageEffect.opp_bench
	xor a
	ldh [hTemp_ffa0], a
	; falltrough
Blizzard_BenchDamageEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .opp_bench

; own bench
	ld a, $01
	ld [wIsDamageToSelf], a
	ld a, 10
	jp DealDamageToAllBenchedPokemon

.opp_bench
	call SwapTurn
	ld a, 10
	call DealDamageToAllBenchedPokemon
	jp SwapTurn

; return carry if can't use Cowardice
Cowardice_Check:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
	ret c ; return if cannot use

	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ldtx hl, EffectNoPokemonOnTheBenchText
	cp 2
	ret c ; return if no bench

	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	ldtx hl, CannotBeUsedInTurnWhichWasPlayedText
	and CAN_EVOLVE_THIS_TURN
	scf ;
	ret z ; return if was played this turn
	or a
	ret

Cowardice_PlayerSelectEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; return if not Arena card
	ldtx hl, SelectPokemonToPlaceInTheArenaText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hAIPkmnPowerEffectParam], a
	ret

Cowardice_RemoveFromPlayAreaEffect:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var

; put card in Discard Pile temporarily, so that
; all cards attached are discarded as well.
	push af
	ldh a, [hTemp_ffa0]
	ld e, a
	call MovePlayAreaCardToDiscardPile

; if card was in Arena, swap selected Bench
; Pokemon with Arena, otherwise skip.
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .skip_switch
	ldh a, [hAIPkmnPowerEffectParam]
	ld e, a
	call SwapArenaWithBenchPokemon
	call FerroCheck

.skip_switch
; move card back to Hand from Discard Pile
; and adjust Play Area
	pop af
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call ShiftAllPokemonToFirstPlayAreaSlots

	xor a
	ld [wDuelDisplayedScreen], a
	ret

Quickfreeze_InitialEffect:
	retscf
Quickfreeze_Paralysis50PercentEffect:
	ldtx de, ParalysisCheckText
	call TossCoin_BankB
	jr c, .heads

; tails
	call SetWasUnsuccessful
	bank1call DrawDuelMainScene
	bank1call PrintFailedEffectText
	jp WaitForWideTextBoxInput

.heads
	call ParalysisEffect
.animation	
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld c, $00
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call PlayStatusConditionQueueAnimations
	bank1call WaitAttackAnimation
	bank1call ApplyStatusConditionQueue
	bank1call DrawDuelHUDs
	bank1call PrintFailedEffectText
	call c, WaitForWideTextBoxInput
	ret
FocusEnergyEffect:
	ld a, SUBSTATUS1_NEXT_TURN_DOUBLE_DAMAGE
	jp ApplySubstatus1ToDefendingCard

PlayerPickLightningEnergyCardToDiscard:
	call CreateListOfLightningEnergyAttachedToArena
	xor a
	bank1call DisplayEnergyDiscardScreen
	bank1call HandleEnergyDiscardMenuInput
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempList], a
	ret

AIPickFireEnergyCardToDiscard:
	call CreateListOfFireEnergyAttachedToArena
	ld a, [wDuelTempList]
	ldh [hTempList], a ; pick first in list
	ret

PlayerPickFireEnergyCardToDiscard:
	call CreateListOfFireEnergyAttachedToArena
	xor a
	bank1call DisplayEnergyDiscardScreen
	bank1call HandleEnergyDiscardMenuInput
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempList], a
	ret

PlayerPickEnergyCardToDiscard:
	call CreateArenaOrBenchEnergyCardList
	xor a
	bank1call DisplayEnergyDiscardScreen
	bank1call HandleEnergyDiscardMenuInput
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempList], a
	ret

; returns carry if Arena card has no Fire Energy cards
Fire_CheckEnergy:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + FIRE]
	ldtx hl, NotEnoughFireEnergyText
	cp 1
	ret

Lightning_CheckEnergy:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + LIGHTNING]
	ldtx hl, NotEnoughLightningEnergyText
	cp 1
	ret

CheckEnergy:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies]
	ldtx hl, NotEnoughEnergyCardsText
	cp 1
	ret
TakeDownEffect:
	ld a, 30
	jp DealRecoilDamageToSelf
; return carry if has less than 2 Fire Energy cards
Fire_CheckEnergyx2:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies]
	ldtx hl, NotEnoughFireEnergyText
	cp 2
	ret
FlamesOfRage_PlayerSelectEffect:
	ldtx hl, ChooseAndDiscard2FireEnergyCardsText
	call DrawWideTextBox_WaitForInput
	jp PlayerPickEnergyCardToDiscard
FlamesOfRage_AISelectEffect:
	call AIPickFireEnergyCardToDiscard
	ld a, [wDuelTempList + 1]
	ldh [hTempList + 1], a
	ret
FlamesOfRage_DiscardEffect:
	ldh a, [hTempList]
	call PutCardInDiscardPile
	ldh a, [hTempList + 1]
	jp PutCardInDiscardPile
FlamesOfRage_AIEffect:
	call Rage_DamageBoostEffect
	jp SetDefiniteAIDamage

; returns carry if Opponent has no Pokemon in bench
Opp_CheckBench:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ldtx hl, EffectNoPokemonOnTheBenchText
	cp 2
	ret
NinetalesLure_PlayerSelectEffect:
	ldtx hl, SelectPkmnOnBenchToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	bank1call HasAlivePokemonInBench
.loop_input
	bank1call OpenPlayAreaScreenForSelection
	jr c, .loop_input
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	jp SwapTurn

Ember_PlayerSelectEffect:
	jp PlayerPickFireEnergyCardToDiscard

Ember_AISelectEffect:
	jp AIPickFireEnergyCardToDiscard

DiscardSelectedEnergyEffect:
	ldh a, [hTempList]
	cp $ff
	ret z
	jp DiscardCard

Wildfire_DiscardDeckEffect:
	ldh a, [hTemp_ffa0]
	ld c, a
	ld b, $00
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ld a, DECK_SIZE
	sub [hl]
	cp c
	jr nc, .start_discard
	; only discard number of cards that are left in deck
	ld c, a

.start_discard
	push bc
	inc c
	jr .check_remaining

.loop
	; discard top card from deck
	call DrawCardFromDeck
	call nc, PutCardInDiscardPile
.check_remaining
	dec c
	jr nz, .loop

	pop hl
	call LoadTxRam3
	ldtx hl, DiscardedCardsFromDeckText
	call DrawWideTextBox_PrintText
	jp SwapTurn

; return carry if has less than 2 Energy cards
FireSpin_CheckEnergy:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	call CountCardsInDuelTempList
	ldtx hl, NotEnoughEnergyCardsText
	cp 2
	ret

FireSpin_PlayerSelectEffect:
	ldtx hl, ChooseAndDiscard2EnergyCardsText
	call DrawWideTextBox_WaitForInput
	ld a, 2
; input:
;   a: how many energies
; output:
;   carry: set if the selection was cancelled
HandlePlayerSelection_EnergiesToDiscard:
	push af
	xor a
	ldh [hCurSelectionItem], a
	; xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	call SortCardsInDuelTempListByID
	xor a ; PLAY_AREA_ARENA
	bank1call DisplayEnergyDiscardScreen
	pop af
	ld [wEnergyDiscardMenuDenominator], a

.loop_input
	bank1call HandleEnergyDiscardMenuInput
	jr c, .loop_input
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	ld hl, wEnergyDiscardMenuNumerator
	inc [hl]
	ld a, [wEnergyDiscardMenuDenominator]
	ld c, a
	ldh a, [hCurSelectionItem]
	cp c
	jr nc, .done
	ldh a, [hTempCardIndex_ff98]
	call RemoveCardFromDuelTempList
	bank1call DisplayEnergyDiscardMenu
	jr .loop_input
.done
; return when 2 have been chosen
	or a
	ret

FireSpin_AISelectEffect:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	ld hl, wDuelTempList
	ld a, [hli]
	ldh [hTempList], a
	ld a, [hl]
	ldh [hTempList + 1], a
	ret

FireSpin_DiscardEffect:
	ld hl, hTempList
	ld a, [hli]
	call DiscardCard
	ld a, [hli]
	jp DiscardCard

Rage_AIEffect:
	call Rage_DamageBoostEffect
	jp SetDefiniteAIDamage
Rage_DamageBoostEffect:
	call GetArenaCardDamageAndMaxHP
	jp AddToDamage

Firegiver_InitialEffect:
	retscf
Firegiver_AddToHandEffect:
	farcall Firegiver_AddToHandEffect2
	ret
; draws list of Energy Cards in Discard Pile
; for Player to select from.
; the Player can select up to 2 cards from the list.
; these cards are given in $ff-terminated list
; in hTempList.
HandleEnergyCardsInDiscardPileSelection:
	push hl
	xor a
	ldh [hCurSelectionItem], a
	call CreateEnergyCardListFromDiscardPile_AllEnergy
	pop hl
	jr c, .finish

	call DrawWideTextBox_WaitForInput
.loop
; draws Discard Pile screen and textbox,
; and handles Player input
	bank1call InitAndDrawCardListScreenLayout
	ldtx hl, ChooseAnEnergyCardText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
	bank1call DisplayCardList
	jr nc, .selected

; Player is trying to exit screen,
; but can select up to 2 cards total.
; prompt Player to confirm exiting screen.
	ld a, 2
	call AskWhetherToQuitSelectingCards
	jr c, .loop
	jr .finish

.selected
; a card was selected, so add it to list
	call GetNextPositionInTempList
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	or a
	jr z, .finish ; no more cards?
	ldh a, [hCurSelectionItem]
	cp 2
	jr c, .loop ; already selected 2 cards?

.finish
; place terminating byte on list
	call GetNextPositionInTempList
	ld [hl], $ff
	or a
	ret

; returns carry if Pkmn Power cannot be used, and
; sets the correct text in hl for failure.
Curse_CheckDamageAndBench:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a

; fail if Pkmn Power has already been used
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	ldtx hl, OnlyOncePerTurnText
	and USED_PKMN_POWER_THIS_TURN
	jr nz, .set_carry

; fail if Opponent only has 1 Pokemon in Play Area
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	call SwapTurn
	ldtx hl, CannotUseSinceTheresOnly1PkmnText
	cp 2
	jr c, .set_carry

; fail if Opponent has no damage counters
	call SwapTurn
	call CheckIfPlayAreaHasAnyDamage
	call SwapTurn
	ldtx hl, NoPokemonWithDamageCountersText
	jr c, .set_carry

; return carry if Pkmn Power cannot be used due
; to Toxic Gas or status.
	ldh a, [hTempPlayAreaLocation_ff9d]
	jp CheckCannotUseDueToStatus_OnlyToxicGasIfANon0

.set_carry
	retscf

Curse_PlayerSelectEffect:
	ldtx hl, ProcedureForCurseText
	bank1call DrawWholeScreenTextBox
	call SwapTurn
	xor a
	ldh [hCurSelectionItem], a
	bank1call Func_61a1
.start
	bank1call PrintPlayAreaCardList_EnableLCD
	push af
	ldh a, [hCurSelectionItem]
	ld hl, PlayAreaSelectionMenuParameters
	call InitializeMenuParameters
	pop af
	ld [wNumMenuItems], a

; first pick a target to take 1 damage counter from.
.loop_input_first
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_first
	cp $ff
	jr z, .cancel
	ldh [hCurSelectionItem], a
	ldh [hTempPlayAreaLocation_ffa1], a
	call GetCardDamageAndMaxHP
	or a
	jr nz, .picked_first ; test if has damage
	; play sfx
	call Func_3794
	jr .loop_input_first

.picked_first
; give 10 HP to card selected, draw the scene,
; then immediately revert this.
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	push af
	push hl
	add 10
	ld [hl], a
	bank1call PrintPlayAreaCardList_EnableLCD
	pop hl
	pop af
	ld [hl], a

; draw damage counter on cursor
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld b, SYM_HP_NOK
	call DrawSymbolOnPlayAreaCursor

; handle input to pick the target to receive the damage counter.
.loop_input_second
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_second
	ldh [hPlayAreaEffectTarget], a
	cp $ff
	jr nz, .a_press ; was a pressed?

; b press
; erase the damage counter symbol
; and loop back up again.
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld b, SYM_SPACE
	call DrawSymbolOnPlayAreaCursor
	call EraseCursor
	jr .start

.a_press
	ld hl, hTempPlayAreaLocation_ffa1
	cp [hl]
	jr z, .loop_input_second ; same as first?
; a different Pokemon was picked,
; so store this Play Area location
; and erase the damage counter in the cursor.
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld b, SYM_SPACE
	call DrawSymbolOnPlayAreaCursor
	call EraseCursor
	call SwapTurn
	or a
	ret

.cancel
; return carry if operation was cancelled.
	call SwapTurn
	retscf

Curse_TransferDamageEffect:
; set Pkmn Power as used
	ldh a, [hTempList]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set USED_PKMN_POWER_THIS_TURN_F, [hl]

; figure out the type of duelist that used Curse.
; if it was the player, no need to draw the Play Area screen.
	call SwapTurn
	ld a, DUELVARS_DUELIST_TYPE
	call GetNonTurnDuelistVariable
	cp DUELIST_TYPE_PLAYER
	jr z, .vs_player

; vs. opponent
	bank1call Func_61a1
.vs_player
; transfer the damage counter to the targets that were selected.
	ldh a, [hPlayAreaEffectTarget]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	sub 10
	ld [hl], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD_HP
	ld l, a
	ld a, 10
	add [hl]
	ld [hl], a

	bank1call PrintPlayAreaCardList_EnableLCD
	ld a, DUELVARS_DUELIST_TYPE
	call GetNonTurnDuelistVariable
	cp DUELIST_TYPE_PLAYER
	jr z, .done
; vs. opponent
	ldh a, [hPlayAreaEffectTarget]
	ldh [hTempPlayAreaLocation_ff9d], a
	bank1call Func_6194

.done
	call SwapTurn
	bank1call Func_6e49
	ret
Psychic_CheckEnergy:
	call CheckIfyouhaveanPsychicEnergyEffect
	ldtx hl, NotEnoughPsychicEnergyText
	cp 1
	ret ; returns carry if no Energy cards in Discard Pile.

EnergyConversion_PlayerSelectEffect:
	ldtx hl, Choose2EnergyCardsFromDiscardPileForHandText
	jp HandleEnergyCardsInDiscardPileSelection

EnergyConversion_AISelectEffect:
	call CreateEnergyCardListFromDiscardPile_AllEnergy
	ld hl, wDuelTempList
	ld de, hTempList
	ld c, 2
; select the first two energy cards found in Discard Pile
.loop
	ld a, [hli]
	cp $ff
	jr z, .done
	ld [de], a
	inc de
	dec c
	jr nz, .loop
.done
	ld a, $ff
	ld [de], a
	ret

EnergyConversion_AddToHandEffect:
	call Deal10DamageToSelfEffect

; loop cards that were chosen
; until $ff is reached,
; and move them to the hand.
	ld hl, hTempList
	ld de, wDuelTempList
.loop_cards
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .done
	call MoveDiscardPileCardToHand
	call AddCardToHand
	jr .loop_cards

.done
	call IsPlayerTurn
	ret c
	bank1call Func_4b38
	ret

SaltWaterEffect:
	call OPcontrolsEvolvedpkmnCheck
	jp nz, .heads
	ldtx de, SuccessCheckIfHeadsAttackIsSuccessfulText
	call TossCoin_BankB
	ldh [hTemp_ffa0], a
	ret nc
.heads	
	farcall WaterEnergy_PlayerSelection
	ld hl, hTempList
.loop
	ld a, [hli]
	cp $ff
	ret z
	push hl
	call SearchCardInDeckAndAddToHand
	get_turn_duelist_var
	ld [hl], CARD_LOCATION_ARENA
	pop hl
	jr .loop
	ret
IfAsleepDrain:
	call IsAsleep
	ret c
	jp AbsorbEffect	
IsAsleep:
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and CNF_SLP_PRZ
	cp ASLEEP
	ret

; return carry if Defending Pokemon is not asleep
DreamEaterEffect:
	call IsAsleep
	ret z ; return if asleep
; not asleep, set carry and load text
	ldtx hl, OpponentIsNotAsleepText
	retscf

; returns carry if neither the Turn Duelist or
; the non-Turn Duelist have any deck cards.
Prophecy_CheckDeck:
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	cp DECK_SIZE
	jr c, .no_carry
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetNonTurnDuelistVariable
	cp DECK_SIZE
	jr c, .no_carry
	ldtx hl, NoCardsLeftInTheDeckText
	retscf
.no_carry
	or a
	ret

Prophecy_PlayerSelectEffect:
	ldtx hl, ProcedureForProphecyText
	bank1call DrawWholeScreenTextBox
.select_deck
	bank1call DrawDuelMainScene
	ldtx hl, PleaseSelectTheDeckText
	call TwoItemHorizontalMenu
	ldh a, [hKeysHeld]
	and B_BUTTON
	jr nz, Prophecy_PlayerSelectEffect ; loop back to start

	ldh a, [hCurMenuItem]
	ldh [hTempList], a ; store selection in first position in list
	or a
	jr z, .turn_duelist

; non-turn duelist
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	call GetNonTurnDuelistVariable
	cp DECK_SIZE
	jr nc, .select_deck ; no cards, go back to deck selection
	call SwapTurn
	call HandleProphecyScreen
	jp SwapTurn

.turn_duelist
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	cp DECK_SIZE
	jr nc, .select_deck ; no cards, go back to deck selection
	jp HandleProphecyScreen

Prophecy_ReorderDeckEffect:
	ld hl, hTempList
	ld a, [hli]
	or a
	jr z, .ReorderCards ; turn duelist's deck
	cp $ff
	ret z

	; non-turn duelist's deck
	call SwapTurn
	call .ReorderCards
	jp SwapTurn

.ReorderCards
	ld c, 0
; add selected cards to hand in the specified order
.loop_add_hand
	ld a, [hli]
	cp $ff
	jr z, .dec_hl
	call SearchCardInDeckAndAddToHand
	inc c
	jr .loop_add_hand

.dec_hl
; go to last card that was in the list
	dec hl
	dec hl

.loop_return_deck
; return the cards to the top of the deck
	ld a, [hld]
	call ReturnCardToDeck
	dec c
	jr nz, .loop_return_deck
	call IsPlayerTurn
	ret c
	; print text in case it was the opponent
	ldtx hl, ExchangedCardsInDuelistsHandText
	jp DrawWideTextBox_WaitForInput

; draw and handle Player selection for reordering
; the top 3 cards of Deck.
; the resulting list is output in order in hTempList.
HandleProphecyScreen:
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ld b, a
	ld a, DECK_SIZE
	sub [hl] ; a = number of cards in deck

; store in c the number of cards that will be reordered.
; this number is 3, unless the deck as fewer cards than
; that in which case it will be the number of cards remaining.
	ld c, 3
	cp c
	jr nc, .got_number_cards
	ld c, a ; store number of remaining cards in c
.got_number_cards
	ld a, c
	inc a
	ld [wNumberOfCardsToOrder], a

; store in wDuelTempList the cards
; at top of Deck to be reordered.
	ld a, b
	add DUELVARS_DECK_CARDS
	ld l, a
	ld de, wDuelTempList
.loop_top_cards
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop_top_cards
	ld a, $ff ; terminating byte
	ld [de], a

.start
	call CountCardsInDuelTempList
	ld b, a
	ld a, 1 ; start at 1
	ldh [hCurSelectionItem], a

; initialize buffer ahead in wDuelTempList.
	ld hl, wDuelTempList + 10
	xor a
.loop_init_buffer
	ld [hli], a
	dec b
	jr nz, .loop_init_buffer
	ld [hl], $ff

	bank1call InitAndDrawCardListScreenLayout
	ldtx hl, ChooseTheOrderOfTheCardsText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
	bank1call Func_5735

.loop_selection
	bank1call DisplayCardList
	jr c, .clear

; first check if this card was already selected
	ldh a, [hCurMenuItem]
	ld e, a
	ld d, $00
	ld hl, wDuelTempList + 10
	add hl, de
	ld a, [hl]
	or a
	jr nz, .loop_selection ; already chosen

; being here means card hasn't been selected yet,
; so add its order number to buffer and increment
; the sort number for the next card.
	ldh a, [hCurSelectionItem]
	ld [hl], a
	inc a
	ldh [hCurSelectionItem], a
	bank1call Func_5744
	ldh a, [hCurSelectionItem]
	ld hl, wNumberOfCardsToOrder
	cp [hl]
	jr c, .loop_selection ; still more cards

; confirm that the ordering has been completed
	call EraseCursor
	ldtx hl, IsThisOKText
	call YesOrNoMenuWithText_LeftAligned
	jr c, .start ; if not, return back to beginning of selection

; write in hTempList the card list
; in order that was selected.
	ld hl, wDuelTempList + 10
	ld de, wDuelTempList
	ld c, 0
.loop_order
	ld a, [hli]
	cp $ff
	jr z, .done
	push hl
	push bc
	ld c, a
	ld b, $00
	ld hl, hTempList
	add hl, bc
	ld a, [de]
	ld [hl], a
	pop bc
	pop hl
	inc de
	inc c
	jr .loop_order
; now hTempList has the list of card deck indices
; in the order selected to be place on top of the deck.

.done
	ld b, $00
	ld hl, hTempList + 1
	add hl, bc
	ld [hl], $ff ; terminating byte
	or a
	ret

.clear
; check if any reordering was done.
	ld hl, hCurSelectionItem
	ld a, [hl]
	cp 1
	jr z, .loop_selection ; none done, go back
; clear the order that was selected thus far.
	dec a
	ld [hl], a
	ld c, a
	ld hl, wDuelTempList + 10
.loop_clear
	ld a, [hli]
	cp c
	jr nz, .loop_clear
	; clear this byte
	dec hl
	ld [hl], $00
	bank1call Func_5744
	jr .loop_selection

; returns carry if Damage Swap cannot be used.
DamageSwap_CheckDamage:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call CheckIfPlayAreaHasAnyDamage
	jr c, .no_damage
	ldh a, [hTempPlayAreaLocation_ff9d]
	jp CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
.no_damage
	ldtx hl, NoPokemonWithDamageCountersText
	retscf

DamageSwap_SelectAndSwapEffect:
	ld a, DUELVARS_DUELIST_TYPE
	get_turn_duelist_var
	cp DUELIST_TYPE_PLAYER
	jr z, .player
; non-player
	bank1call Func_61a1
	bank1call PrintPlayAreaCardList_EnableLCD
	ret

.player
	ldtx hl, ProcedureForDamageSwapText
	bank1call DrawWholeScreenTextBox
	xor a
	ldh [hCurSelectionItem], a
	bank1call Func_61a1

.start
	bank1call PrintPlayAreaCardList_EnableLCD
	push af
	ldh a, [hCurSelectionItem]
	ld hl, PlayAreaSelectionMenuParameters
	call InitializeMenuParameters
	pop af
	ld [wNumMenuItems], a

; handle selection of Pokemon to take damage from
.loop_input_first
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_first
	cp $ff
	ret z ; quit when B button is pressed

	ldh [hTempPlayAreaLocation_ffa1], a
	ldh [hCurSelectionItem], a

; if card has no damage, play sfx and return to start
	call GetCardDamageAndMaxHP
	or a
	jr z, .no_damage

; take damage away temporarily to draw UI.
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	push af
	push hl
	add 10
	ld [hl], a
	bank1call PrintPlayAreaCardList_EnableLCD
	pop hl
	pop af
	ld [hl], a

; draw damage counter in cursor
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld b, SYM_HP_NOK
	call DrawSymbolOnPlayAreaCursor

; handle selection of Pokemon to give damage to
.loop_input_second
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_second
	; if B is pressed, return damage counter
	; to card that it was taken from
	cp $ff
	jr z, .update_ui

; try to give the card selected the damage counter
; if it would KO, ignore it.
	ldh [hPlayAreaEffectTarget], a
	ldh [hCurSelectionItem], a
	call TryGiveDamageCounter_DamageSwap
	jr c, .loop_input_second

	ld a, OPPACTION_6B15
	ldh [hOppActionTableIndex], a

.update_ui
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld b, SYM_SPACE
	call DrawSymbolOnPlayAreaCursor
	call EraseCursor
	jr .start

.no_damage
	call Func_3794
	jr .loop_input_first

; tries to give damage counter to hPlayAreaEffectTarget,
; and if successful updates UI screen.
DamageSwap_SwapEffect:
	call TryGiveDamageCounter_DamageSwap
	ret c
	bank1call PrintPlayAreaCardList_EnableLCD
	or a
	ret

; tries to give the damage counter to the target
; chosen by the Player (hPlayAreaEffectTarget).
; if the damage counter would KO card, then do
; not give the damage counter and return carry.
TryGiveDamageCounter_DamageSwap:
	ldh a, [hPlayAreaEffectTarget]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	sub 10
	jr z, .set_carry ; would bring HP to zero?
; has enough HP to receive a damage counter
	ld [hl], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD_HP
	ld l, a
	ld a, 10
	add [hl]
	ld [hl], a
	or a
	ret
.set_carry
	retscf

PsywaveEffect:
	farcall GetEnergyAttachedMultiplierDamage2
	ld hl, wDamage
	ld [hl], e
	inc hl
	ld [hl], d
	ret

; returns carry if neither Duelist has evolved Pokemon.
DevolutionBeam_CheckPlayArea:
	call CheckIfTurnDuelistHasEvolvedCards
	ret nc
	call SwapTurn
	call CheckIfTurnDuelistHasEvolvedCards
	call SwapTurn
	ldtx hl, ThereAreNoStage1PokemonText
	ret

; returns carry of Player cancelled selection.
; otherwise, output in hTemp_ffa0 which Play Area
; was selected ($0 = own Play Area, $1 = opp. Play Area)
; and in hTempPlayAreaLocation_ffa1 selected card.
DevolutionBeam_PlayerSelectEffect:
	call SwapTurn
	call CheckIfTurnDuelistHasEvolvedCards
	call SwapTurn
	ret c
	ldtx hl, ProcedureForDevolutionBeamText
	bank1call DrawWholeScreenTextBox

.start
	bank1call DrawDuelMainScene
	ldtx hl, PleaseSelectThePlayAreaText
	call TwoItemHorizontalMenu
	ldh a, [hKeysHeld]
	and B_BUTTON
	jr nz, .set_carry

; a Play Area was selected
	ldh a, [hCurMenuItem]
	or a
	jr nz, .opp_chosen

; player chosen
	call HandleEvolvedCardSelection
	jr c, .start

	xor a
.store_selection
	ld hl, hTemp_ffa0
	ld [hli], a ; store which Duelist Play Area selected
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld [hl], a ; store which card selected
	or a
	ret

.opp_chosen
	call SwapTurn
	call HandleEvolvedCardSelection
	call SwapTurn
	jr c, .start
	ld a, $01
	jr .store_selection

.set_carry
	retscf

DevolutionBeam_AISelectEffect:
	ld a, $01
	ldh [hTemp_ffa0], a
	call SwapTurn
	call FindFirstNonBasicCardInPlayArea
	call SwapTurn
	jr c, .found
	xor a
	ldh [hTemp_ffa0], a
	call FindFirstNonBasicCardInPlayArea
.found
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

DevolutionBeam_LoadAnimation:
	xor a ; ATK_ANIM_NONE
	ld [wLoadedAttackAnimation], a
	ret

TimeStreamEffect:
	call DevolutionBeam_DevolveEffect
	ld de, MYSTERIOUS_FOSSIL
	call CountPokemonIDInBothPlayAreas
	call c, ImposterProfessorOakEffect
	ret

DevoFlashSelect:
	call SwapTurn
	call CheckIfTurnDuelistHasEvolvedCards
	call SwapTurn
	ret c
	call DevolutionBeam_PlayerSelectEffect
	;fallthrough
DevolutionBeam_DevolveEffect:
	ldh a, [hTemp_ffa0]
	or a
	jr z, .DevolvePokemon
	cp $ff
	ret z

;opponents Play Area
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	jr nz, .skip_handle_no_damage_effect
	call HandleNoDamageOrEffect
	jr c, .unaffected

.skip_handle_no_damage_effect
	call .DevolvePokemon
.unaffected
	jp SwapTurn

.DevolvePokemon
	ld a, ATK_ANIM_DEVOLUTION_BEAM
	ld [wLoadedAttackAnimation], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld b, a
	ld c, $00
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call WaitAttackAnimation

; load selected cards data
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTempPlayAreaLocation_ff9d], a
	ld [wTempPlayAreaLocation_cceb], a
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex

; check if car is affected
	ld a, [wLoadedCard1ID + 0]
	ld [wTempNonTurnDuelistCardID + 0], a
	ld a, [wLoadedCard1ID + 1]
	ld [wTempNonTurnDuelistCardID + 1], a
	ld de, $0
	ldh a, [hTempPlayAreaLocation_ff9d]
	or a
	jr nz, .skip_substatus_check
	call HandleNoDamageOrEffectSubstatus
	jr c, .check_no_damage_effect
	bank1call GetCardOneStageBelow
	jr c, .check_no_damage_effect
.skip_substatus_check
	call HandleDamageReductionOrNoDamageFromPkmnPowerEffects
.check_no_damage_effect
	call CheckNoDamageOrEffect
	jr nc, .devolve
	jp DrawWideTextBox_WaitForInput

.devolve
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTempPlayAreaLocation_ff9d], a
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	bank1call GetCardOneStageBelow
	call PrintDevolvedCardNameAndLevelText

	ld a, d
	call UpdateDevolvedCardHPAndStage
	call ResetDevolvedCardStatus

; add the evolved card to the hand
	ld a, e
	call AddCardToHand

; check if this devolution KO's card
	ldh a, [hTempPlayAreaLocation_ffa1]
	call PrintPlayAreaCardKnockedOutIfNoHP

	xor a
	ld [wDuelDisplayedScreen], a
	ret

; returns carry if Turn Duelist
; has no Stage1 or Stage2 cards in Play Area.
CheckIfTurnDuelistHasEvolvedCards:
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld d, h
	ld e, DUELVARS_ARENA_CARD_STAGE
.loop
	ld a, [hli]
	cp $ff
	jr z, .set_carry
	ld a, [de]
	inc de
	or a
	jr z, .loop ; is Basic Stage
	ret
.set_carry
	retscf

; handles Player selection of an evolved card in Play Area.
; returns carry if Player cancelled operation.
HandleEvolvedCardSelection:
	bank1call HasAlivePokemonInPlayArea
.loop
	bank1call OpenPlayAreaScreenForSelection
	ret c
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	jr z, .loop ; if Basic, loop
	ret

; finds first occurrence in Play Area
; of Stage 1 or 2 card, and outputs its
; Play Area location in a, with carry set.
; if none found, don't return carry set.
FindFirstNonBasicCardInPlayArea:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a

	ld b, PLAY_AREA_ARENA
	ld l, DUELVARS_ARENA_CARD_STAGE
.loop
	ld a, [hli]
	or a
	jr nz, .not_basic
	inc b
	dec c
	jr nz, .loop
	or a
	ret
.not_basic
	ld a, b
	retscf

Psychic_AIEffect:
	call Psychic_DamageBoostEffect
	jp SetDefiniteAIDamage

Psychic_DamageBoostEffect:
	farcall GetEnergyAttachedMultiplierDamage2
	ld hl, wDamage
	ld a, e
	add [hl]
	ld [hli], a
	ld a, d
	adc [hl]
	ld [hl], a
	ret

EnergyAbsorption_CheckDiscardPile:
	call CreateEnergyCardListFromDiscardPile_AllEnergy
	ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	ret

EnergyAbsorption_PlayerSelectEffect:
	ldtx hl, Choose2EnergyCardsFromDiscardPileToAttachText
	jp HandleEnergyCardsInDiscardPileSelection

EnergyAbsorption_AISelectEffect:
; AI picks first 2 energy cards
	call CreateEnergyCardListFromDiscardPile_AllEnergy
	ld hl, wDuelTempList
	ld de, hTempList
	ld c, 1
.loop
	ld a, [hli]
	cp $ff
	jr z, .done
	ld [de], a
	inc de
	dec c
	jr nz, .loop
.done
	ld a, $ff ; terminating byte
	ld [de], a
	ret
EnergyAbsorption_AddToHandEffect:
	ld hl, hTempList
.loop
	ld a, [hli]
	cp $ff
	ret z
	push hl
	call MoveDiscardPileCardToHand
	get_turn_duelist_var
	ld [hl], CARD_LOCATION_ARENA
	pop hl
	jr .loop

AttachEnergy_FromDiscardEffect2:
	ld hl, hTempList
.loop
	ld a, [hli]
	cp 2
	ret nc
	push hl
	call FireEnergyDiscardPileSelection2
	ldh a, [hTemp_ffa0]
	call MoveDiscardPileCardToHand
	call SelectAPKMNinyourfield
	call AttachEnergyEffect
	pop hl
	jr .loop

IsBurned:
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and BRN_STATUS
	cp BURNED
	ret

IsConfused:
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and CNF_SLP_PRZ
	cp CONFUSED
	ret

IsPoisoned:
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	and PSN_DBLPSN
	cp POISONED
	ret	
; returns carry if Strange Behavior cannot be used.
StrangeBehavior_CheckDamage:
; does Play Area have any damage counters?
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call PlayArea_DamageCheck
	jr c, .set_carry
; can Malamar receive any damage counters without KO-ing?
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	ldtx hl, CannotUseBecauseItWillBeKnockedOutText
	cp 10 + 10
	jr c, .set_carry
; can Pkmn Power be used?
	ldh a, [hTempPlayAreaLocation_ff9d]
	jp CheckCannotUseDueToStatus_OnlyToxicGasIfANon0

.set_carry
	retscf

StrangeBehavior_SelectAndSwapEffect:
	ld a, DUELVARS_DUELIST_TYPE
	get_turn_duelist_var
	cp DUELIST_TYPE_PLAYER
	jr z, .player

; not player
	bank1call Func_61a1
	bank1call PrintPlayAreaCardList_EnableLCD
	ret

.player
	ldtx hl, ProcedureForStrangeBehaviorText
	bank1call DrawWholeScreenTextBox

	xor a
	ldh [hCurSelectionItem], a
	bank1call Func_61a1
.start
	bank1call PrintPlayAreaCardList_EnableLCD
	push af
	ldh a, [hCurSelectionItem]
	ld hl, PlayAreaSelectionMenuParameters
	call InitializeMenuParameters
	pop af

	ld [wNumMenuItems], a
.loop_input
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input
	cp -1
	ret z ; return when B button is pressed

	ldh [hCurSelectionItem], a
	ldh [hTempPlayAreaLocation_ffa1], a
	ld hl, hTemp_ffa0
	cp [hl]
	jr z, .play_sfx ; can't select Malamar itself

	call GetCardDamageAndMaxHP
	or a
	jr z, .play_sfx ; can't select card without damage

	call TryGiveDamageCounter_StrangeBehavior
	jr c, .play_sfx
	ld a, OPPACTION_6B15
	ldh [hOppActionTableIndex], a
	jr .start

.play_sfx
	call Func_3794
	jr .loop_input

StrangeBehavior_SwapEffect:
	call TryGiveDamageCounter_StrangeBehavior
	ret c
	bank1call PrintPlayAreaCardList_EnableLCD
	or a
	ret

; tries to give the damage counter to the target
; chosen by the Player (hTemp_ffa0).
; if the damage counter would KO card, then do
; not give the damage counter and return carry.
TryGiveDamageCounter_StrangeBehavior:
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	sub 10
	jr z, .set_carry  ; would bring HP to zero?
; has enough HP to receive a damage counter
	ld [hl], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD_HP
	ld l, a
	ld a, 10
	add [hl]
	ld [hl], a
	or a
	ret
.set_carry
	retscf

; returns carry if has no damage counters.
SpacingOut_CheckDamage:
	call GetArenaCardDamageAndMaxHP
	ldtx hl, NoDamageCountersText
	cp 10
	ret
SpacingOut_HealEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z ; coin toss was tails
	call IsActiveDamaged
	ret z ; no damage counters
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	add 10
	ld [hl], a
	ret
SuperRodCheck:
	farcall CreateNoTrainerCardListFromDiscardPile
	ldtx hl, ThereAreNoPokemonOrEnergyCardsInDiscardPileText ; this is redundant
	ret
; sets carry if no Trainer cards in the Discard Pile.
Scavenge_CheckDiscardPile:
	call Psychic_CheckEnergy
	ret c ; return if no Psychic energy attached
	call CreateTrainerCardListFromDiscardPile
	ldtx hl, ThereAreNoTrainerCardsInDiscardPileText ; this is redundant
	ret

Scavenge_PlayerSelectEnergyEffect:
	ld a, TYPE_ENERGY_PSYCHIC
	call CreateListOfEnergyAttachedToArena
	xor a ; PLAY_AREA_ARENA
	bank1call DisplayEnergyDiscardScreen
	bank1call HandleEnergyDiscardMenuInput
	ret c
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	or a
	ret

Scavenge_AISelectEffect:
; AI picks first Energy card in list
	ld a, TYPE_ENERGY_PSYCHIC
	call CreateListOfEnergyAttachedToArena
	ld a, [wDuelTempList]
	ldh [hTemp_ffa0], a
; AI picks first Trainer card in list
	call CreateTrainerCardListFromDiscardPile
	ld a, [wDuelTempList]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

Scavenge_DiscardEffect:
	ldh a, [hTemp_ffa0]
	jp PutCardInDiscardPile

Scavenge_PlayerSelectTrainerEffect:
	call CreateTrainerCardListFromDiscardPile
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, PleaseSelectCardText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
.loop_input
	bank1call DisplayCardList
	jr c, .loop_input
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

Scavenge_AddToHandEffect:
	ldh a, [hTempPlayAreaLocation_ffa1]
	call MoveDiscardPileCardToHand
	call AddCardToHand
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldtx hl, WasPlacedInTheHandText
	bank1call DisplayCardDetailScreen
	ret

; returns carry if Defending Pokemon has no attacks
Amnesia_CheckAttacks:
	call CheckIfDefendingPokemonHasAnyAttack
	ldtx hl, NoAttackMayBeChoosenText
	ret

Amnesia_PlayerSelectEffect:
	jp PlayerPickAttackForAmnesia

Amnesia_AISelectEffect:
	call AIPickAttackForAmnesia
	ldh [hTemp_ffa0], a
	ret

Amnesia_DisableEffect:
	jp ApplyAmnesiaToAttack
Meditate_AIEffect:
	call Meditate_DamageBoostEffect
	jp SetDefiniteAIDamage

Meditate_DamageBoostEffect:
; add damage counters of Defending card to damage
	call SwapTurn
	call GetArenaCardDamageAndMaxHP
	call SwapTurn
	jp AddToDamage
StoneBarrage_MultiplierEffect:
	xor a
	ldh [hTemp_ffa0], a
.loop_coin_toss
	ldtx de, FlipUntilFailAppears10DamageForEachHeadsText
	xor a
	call TossCoinATimes_BankB
	jr nc, .tails
	ld hl, hTemp_ffa0
	inc [hl] ; increase heads count
	jr .loop_coin_toss

.tails
; store resulting damage
	ldh a, [hTemp_ffa0]
	ld l, a
	ld h, 10
	call HtimesL
	ld de, wDamage
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	ret

HardenEffect:
	ld a, SUBSTATUS1_HARDEN
	jp ApplySubstatus1ToDefendingCard

FurySwipes20_MultiplierEffect:
	call Text20forXcoinsEffect
	ld a, 3
	call TossCoinATimes_BankB
	add a
	call ATimes10
	jp SetDefiniteDamage

DoubleIronBash_MultiplierEffect:
	call Text20forXcoinsEffect
	ld a, 2
	call TossCoinATimes_BankB
	add a
	call ATimes10
	call SetDefiniteDamage
	call GetOppWeaknessType
	cp WR_FIRE
	ret c
	jp Add30damageEffect

Text20forXcoinsEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ret
SunAbsorbEffect:
	call CheckIfyouhaveanGrassEnergyEffect
	cp 3
	jp nc, FetchEffect	
	;fallthrough
AbsorbEffect:
	ld hl, wDealtDamage
	ld a, [hli]
	ld h, [hl]
	ld l, a
	srl h
	rr l
	bit 0, l
	jr z, .rounded
	; round up to nearest 10
	ld de, 5
	add hl, de
.rounded
	ld e, l
	ld d, h
	jp ApplyAndAnimateHPRecovery
SnivelEffect:
	ld a, SUBSTATUS2_REDUCE_BY_20
	jp ApplySubstatus2ToDefendingCard
SummonDirectiveEffect:
	call SetUsedPokemonPowerThisTurn
	farcall PsychicCallForFamily_PlayerSelectEffect2
	jp PutInPlayAreaEffect
KarateChop_DamageSubtractionEffect:
	call GetArenaCardDamageAndMaxHP
	jp SubstractXfromDamage
Deal10DamageToSelfEffect:
	ld a, 10
	jp DealRecoilDamageToSelf
StretchKick_PlayerSelectEffect:
	ldtx hl, ChoosePkmnInTheBenchToGiveDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	bank1call HasAlivePokemonInBench
.loop_input
	bank1call OpenPlayAreaScreenForSelection
	jr c, .loop_input
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	jp SwapTurn
ArrowEffect:
	call VictreebelLure_AssertPokemonInBench
	ret c
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld b, a
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim 
	jp SwapTurn
MercilessEffect:
	call VictreebelLure_AssertPokemonInBench
	ret c
	;falltrough
StretchKick_BenchDamageEffect:
	call SwapTurn
	ldh a, [hTemp_ffa0]
.20	
	ld b, a
	ld de, 20
	call DealDamageToPlayAreaPokemon_RegularAnim
	jp SwapTurn

EarthquakeEffect:
	ld a, $01
	ld [wIsDamageToSelf], a
	ld a, 10
	jp DealDamageToAllBenchedPokemon
BoneAttackEffect:
	ldtx de, IfHeadsOpponentCannotAttackText
	call TossCoin_BankB
	ret nc
	ld a, SUBSTATUS2_CANNOT_ATTACK
	jp ApplySubstatus2ToDefendingCard

; return carry if neither Play Area
; has room for more Bench Pokemon.
Wail_BenchCheck:
	call Max_BenchCheck
	jr c, .no_carry
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	cp MAX_PLAY_AREA_POKEMON
	jr c, .no_carry
	ldtx hl, NoSpaceOnTheBenchText
	retscf
.no_carry
	or a
	ret

Wail_FillBenchEffect:
	call SwapTurn
	call .FillBench
	call SwapTurn
	call .FillBench

; display both Play Areas
	ldtx hl, BasicPokemonWasPlacedOnEachBenchText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	call SwapTurn
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	jp SwapTurn

.FillBench
	call CreateDeckCardList
	ret c
	ld hl, wDuelTempList
	call ShuffleCards

; if no more space in the Bench, then return.
.check_bench
	push hl
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	pop hl
	cp MAX_PLAY_AREA_POKEMON
	jp nc, Func_2c0bd

; there's still space, so look for the next
; Basic Pokemon card to put in the Bench.
.loop
	ld a, [hli]
	ldh [hTempCardIndex_ff98], a
	cp $ff
	jp z, Func_2c0bd
	call CheckIfCardIsNotPkmn
	jr nc, .loop ; is Pokemon card?
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .loop ; is Basic?
; place card in Bench
	push hl
	ldh a, [hTempCardIndex_ff98]
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	pop hl
	jr .check_bench
Thunderpunch_RecoilEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; return if got heads
	jp Deal10DamageToSelfEffect

CrystalStreamEffect:
	call CountOppPrizes
	cp 4
	ret nc
	ld a, ATK_ANIM_BARRIER
	call Func_2fea9
	;fallthrough
LightScreenEffect:
	ld a, SUBSTATUS1_HALVE_DAMAGE
	jp ApplySubstatus1ToDefendingCard

Thunder_Recoil50PercentEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, IfTailsDamageToYourselfTooText
	call TossCoin_BankB
	ldh [hTemp_ffa0], a
	ret

Thunder_RecoilEffect:
	ld hl, 30
	call LoadTxRam3
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; return if got heads
	jp TakeDownEffect
MetallicStrikesEffect:
	call CompareRetreatCostBetweenActives
	cp b
	jp c, FurySwipes20_MultiplierEffect
	;falltrough	
PinMissile_MultiplierEffect:
	call Text20forXcoinsEffect
	ld a, 4
	call TossCoinATimes_BankB
	add a ; a = 2 * heads
	call ATimes10
	jp SetDefiniteDamage
IronTail_MultiplierEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 5
	call TossCoinATimes_BankB
	ld e, a
	add a
	add e
	call ATimes10
	jp SetDefiniteDamage	

ThunderJolt_Recoil50PercentEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, IfTailsDamageToYourselfTooText
	call TossCoin_BankB
	ldh [hTemp_ffa0], a
	ret

ThunderJolt_RecoilEffect:
	ld hl, 10
	call LoadTxRam3
	ldh a, [hTemp_ffa0]
	or a
	ret nz ; return if was heads
	ld a, 10
	jp DealRecoilDamageToSelf

Haunt_PlayerSelectEffect:
	ldtx hl, ChoosePkmnInTheBenchToGiveDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call choose_a_Pokemon_in_Play_Area
	jp SwapTurn

Spark_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call Opp_CheckBench
	ret c ; has no Bench Pokemon

	ldtx hl, ChoosePkmnInTheBenchToGiveDamageText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	bank1call HasAlivePokemonInBench

.loop_input
	bank1call OpenPlayAreaScreenForSelection
	jr c, .loop_input
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	jp SwapTurn

Spark_AISelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call Opp_CheckBench
	ret c ; has no Bench Pokemon
; AI always picks Pokemon with lowest HP remaining
	call GetBenchPokemonWithLowestHP
	ldh [hTemp_ffa0], a
	ret
Spark_BenchDamageEffect:
	call NoTarget
	ret z
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld b, a
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim
	jp SwapTurn

PutDamageCounter_BenchDamageEffect:
	ldh a, [hTempPlayAreaLocation_ffa1]
	cp $ff
	ret z
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	sub 10
	ld [hl], a
	ldtx hl, ADamageCounterWasSetText
	call DrawWideTextBox_WaitForInput
	bank1call OpenTurnHolderPlayAreaScreen
	jp SwapTurn

PhantomPain_BenchDamageEffect:
	farcall PhantomPain_BenchDamageEffect2
	ret

GrowlEffect:
	ld a, SUBSTATUS2_REDUCE_BY_10
	jp ApplySubstatus2ToDefendingCard

Gigashock_PlayerSelectEffect:
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	cp 2
	jr nc, .has_bench
	call SwapTurn
	ld a, $ff
	ldh [hTempList], a
	ret

.has_bench
	ldtx hl, ChooseUpTo3PkmnOnBenchToGiveDamageText
	call DrawWideTextBox_WaitForInput

; init number of items in list and cursor position
	xor a
	ldh [hCurSelectionItem], a
	ld [wCurGigashockItem], a
	bank1call Func_61a1
.start
	bank1call PrintPlayAreaCardList_EnableLCD
	push af
	ld a, [wCurGigashockItem]
	ld hl, BenchSelectionMenuParameters
	call InitializeMenuParameters
	pop af

; exclude Arena Pokemon from number of items
	dec a
	ld [wNumMenuItems], a

.loop_input
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input
	cp -1
	jr z, .try_cancel

	ld [wCurGigashockItem], a
	call .CheckIfChosenAlready
	jr nc, .not_chosen
	; play SFX
	call Func_3794
	jr .loop_input

.not_chosen
; mark this Play Area location
	ldh a, [hCurMenuItem]
	inc a
	ld b, SYM_ATK_DESCR
	call DrawSymbolOnPlayAreaCursor
; store it in the list of chosen Bench Pokemon
	call GetNextPositionInTempList
	ldh a, [hCurMenuItem]
	inc a
	ld [hl], a

; check if 3 were chosen already
	ldh a, [hCurSelectionItem]
	ld c, a
	cp 3
	jr nc, .chosen ; check if already chose 3

	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	dec a
	cp c
	jr nz, .start ; if sill more options available, loop back
	; fallthrough if no other options available to choose

.chosen
	ldh a, [hCurMenuItem]
	inc a
	call Func_2c10b
	ldh a, [hKeysPressed]
	and B_BUTTON
	jr nz, .try_cancel
	call SwapTurn
	call GetNextPositionInTempList
	ld [hl], $ff ; terminating byte
	ret

.try_cancel
	ldh a, [hCurSelectionItem]
	or a
	jr z, .start ; none selected, can safely loop back to start

; undo last selection made
	dec a
	ldh [hCurSelectionItem], a
	ld e, a
	ld d, $00
	ld hl, hTempList
	add hl, de
	ld a, [hl]

	push af
	ld b, SYM_SPACE
	call DrawSymbolOnPlayAreaCursor
	call EraseCursor
	pop af

	dec a
	ld [wCurGigashockItem], a
	jr .start

; returns carry if Bench Pokemon
; in register a was already chosen.
.CheckIfChosenAlready:
	inc a
	ld c, a
	ldh a, [hCurSelectionItem]
	ld b, a
	ld hl, hTempList
	inc b
	jr .next_check
.check_chosen
	ld a, [hli]
	cp c
	scf ; return if chosen already
	ret z
.next_check
	dec b
	jr nz, .check_chosen
	or a
	ret

Gigashock_AISelectEffect:
	farcall Gigashock_AISelectEffect_1
	ret
Sonicboom_UnaffectedByColorEffect:
	ld hl, wDamage + 1
	set UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, [hl]
	;falltrough
Sonicboom_NullEffect:
	ret
IcicleCrashEffect:	
	call Sonicboom_UnaffectedByColorEffect
	farcall TotalRetreatCost_10xDamageEffect2
	cp 10
	ret c
	call ConfusionEffect
	jp Add20damageEffect	
PealOfThunder_InitialEffect:
	retscf
PealOfThunder_RandomlyDamageEffect:
	ld de, 30 ; damage to inflict
	call RandomlyDamagePlayAreaPokemon
	bank1call Func_6e49
	ret
; randomly damages a Pokemon in play, except
; card that is in [hTempPlayAreaLocation_ff9d].
; plays thunder animation when Play Area is shown.
; input:
;	de = amount of damage to deal

RandomlyDamagePlayAreaPokemon:
	xor a
	ld [wNoDamageOrEffect], a

; choose randomly which Play Area to attack
	call UpdateRNGSources
	and 1
	jr nz, .opp_play_area

; own Play Area
	ld a, $01
	ld [wIsDamageToSelf], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	call Random
	ld b, a
	; can't select Raikou
	ldh a, [hTempPlayAreaLocation_ff9d]
	cp b
	jr z, RandomlyDamagePlayAreaPokemon ; re-roll Pokemon to attack

.damage
	ld a, ATK_ANIM_THUNDER_PLAY_AREA
	ld [wLoadedAttackAnimation], a
	jp DealDamageToPlayAreaPokemon

.opp_play_area
	xor a
	ld [wIsDamageToSelf], a
	call SwapTurn
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	call Random
	ld b, a
	call .damage
	jp SwapTurn
EnergyBoost_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a

; search cards in Deck
	call CreateDeckCardList
	ldtx hl, Choose1BasicEnergyCardFromDeckText
	ldtx bc, BasicEnergyText
	ld d, SEARCHEFFECT_BASIC_ENERGY
	farcall LookForCardsInDeck
	ret c

	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseBasicEnergyCardText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
.select_card
	bank1call DisplayCardList
	jr c, .try_cancel
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr nc, .select_card ; not a Basic Energy card
	and TYPE_ENERGY
	jr z, .select_card ; not a Basic Energy card
	; Energy card selected
	jp SelectAPKMNinyourfield

.play_sfx
	call Func_3794
	jr .select_card

.try_cancel
; Player tried exiting screen, if there are
; any Basic Energy cards, Player is forced to select them.
; otherwise, they can safely exit.
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_deck
	ld a, [hl]
	cp CARD_LOCATION_DECK
	jr nz, .next_card
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	and TYPE_ENERGY
	jr z, .next_card
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr c, .play_sfx
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_deck
	; can exit

	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

EnergyBoost_AISelectEffect:
	ld a, CARD_LOCATION_DECK
	call FindBasicEnergyCardsInLocation
	jr c, .no_carry
	retscf
.no_carry
	or a
	ret

EnergyBoost_AttachEnergyEffect:
	call NoTarget
	jp z, Func_2c0bd
; add card to hand and attach it to the selected Pokemon
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call Func_2c0bd
	;fallthrough
AttachEnergyEffect:
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	ldh a, [hTemp_ffa0]
	call PutHandCardInPlayArea
	call IsPlayerTurn
	ret c

; not Player, so show detail screen
; and which Pokemon was chosen to attach Energy.
.showenergyattachedtopkmn
	ldh a, [hTempPlayAreaLocation_ffa1]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	ld hl, wLoadedCard1Name
	ld de, wTxRam2_b
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ldh a, [hTemp_ffa0]
	ldtx hl, AttachedEnergyToPokemonText
	bank1call DisplayCardDetailScreen
	ret
; return carry if cannot use Step In
StepIn_BenchCheck:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ldtx hl, CanOnlyBeUsedOnTheBenchText
	or a
	jr z, .set_carry

	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	ldtx hl, OnlyOncePerTurnText
	and USED_PKMN_POWER_THIS_TURN
	jr nz, .set_carry

	ldh a, [hTempPlayAreaLocation_ff9d]
	jp CheckCannotUseDueToStatus_OnlyToxicGasIfANon0

.set_carry
	retscf

StepIn_SwitchEffect:
	call SwapArenaWithBenchPokemon2
	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	jp FerroCheck

; return carry if already used attack in this duel
HandDeckOnceperDuelCheck:
	call HandDeckCheck
	;fallthrough
OncePerDuelCheck:
; can only use attack if it was never used before this duel
	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and USED_LEEK_SLAP_THIS_DUEL
	ret z
	ldtx hl, ThisAttackCannotBeUsedTwiceText
	retscf

LeekSlap_SetUsedThisDuelFlag:
	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set USED_LEEK_SLAP_THIS_DUEL_F, [hl]
	ret
HypnoticFragranceEffect:
	call CountHealedPKMN
	cp 1
	ret c
	;falltrough
FetchEffect: ; Draw a card and show it.
	ldtx hl, Draw1CardFromTheDeckText
	call DrawWideTextBox_WaitForInput
	bank1call DisplayDrawOneCardScreen
	call DrawCardFromDeck
	ret c ; return if deck is empty
	call AddCardToHand
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wDuelistType]
	cp DUELIST_TYPE_PLAYER
	ret nz
	; show card on screen if it was Player
	bank1call OpenCardPage_FromHand
	ret

Rampage_AIEffect:
	call GetArenaCardDamageAndMaxHP
	call AddToDamage
	jp SetDefiniteAIDamage
FuryAttack_MultiplierEffect:
	ld hl, 10
	call LoadTxRam3
	ld a, 2
	ldtx de, DamageCheckIfHeadsXDamageText
	call TossCoinATimes_BankB
	call ATimes10
	jp SetDefiniteDamage
PayDayEffect:
	ldtx de, IfHeadsDraw1CardFromDeckText
	call TossCoin_BankB
	ret nc ; tails
	jp FetchEffect
DisruptiveSignalEffect:
	call IsConfused
	ret c ; return if asleep
	call HandleEnergyDiscardEffectSelection
	jp HyperBeam_DiscardEffect
StaticKickCheckEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
	jr HyperBeam_PlayerSelectEffect
CrunchEffectCheck:
	call OPcontrolsEvolvedpkmnCheck
	ret z
	jr HyperBeam_PlayerSelectEffect
DestructiveFlameCheck:
	call IsBurned
	ret c
	;fallthrough
HyperBeam_PlayerSelectEffect:
	jp HandleEnergyDiscardEffectSelection
HyperBeam_AISelectEffect:
	call AIPickEnergyCardToDiscardFromDefendingPokemon
	ldh [hTemp_ffa0], a
	ret
HyperBeam50Effect:
	ldtx de, SuccessCheckIfHeadsEffectIsSuccessfulText
	call TossCoin_BankB
	ret nc
	jr HyperBeam_DiscardEffect
StaticKickEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
	jr HyperBeam_DiscardEffect
DestructiveFlameEffect:
	call IsBurned
	jp c, KindlingPanicEffect
	jr HyperBeam_DiscardEffect
CrunchEffect:
	call OPcontrolsEvolvedpkmnCheck
	ret z
	;fallthrough
HyperBeam_DiscardEffect:
	call HandleNoDamageOrEffect
	ret c ; is unaffected
	call NoTarget
	ret z ; no energy card chosen
	call SwapTurn
	call DiscardCard
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	get_turn_duelist_var
	ld [hl], LAST_TURN_EFFECT_DISCARD_ENERGY
	jp SwapTurn

; handles screen for selecting an Energy card to discard
; that is attached to Defending Pokemon,
; and store the Player selection in [hTemp_ffa0].
HandleEnergyDiscardEffectSelection:
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	jr c, .no_energy
	ldtx hl, ChooseDiscardEnergyCardFromOpponentText
	call DrawWideTextBox_WaitForInput
	xor a ; PLAY_AREA_ARENA
	bank1call DisplayEnergyDiscardScreen

.loop_input
	bank1call HandleEnergyDiscardMenuInput
	jr c, .loop_input

	call SwapTurn
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a ; store selected card to discard
	ret

.no_energy
	call SwapTurn
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret
KnockOffEffect:
	call SwapTurn
	xor a
	call CreateArenaOrBenchEnergyCardList
	call SwapTurn
	ret c
	jp Add20damageEffect
; return carry if Defending Pokemon has no attacks
Metronome_CheckAttacks:
	call CheckIfDefendingPokemonHasAnyAttack
	ldtx hl, NoAttackMayBeChoosenText
	ret
Metronome_AISelectEffect:
	jp HandleAIMetronomeEffect
ClefableMetronome_UseAttackEffect:
	ld a, 1 ; energy cost of this attack
	jp HandlePlayerMetronomeEffect
CountHowManyEvolvedPkmnOnBench:
	ld a, DUELVARS_BENCH
	get_turn_duelist_var
	ld d, h
	ld e, DUELVARS_BENCH1_CARD_STAGE
	ld c, 0
.loop
	ld a, [hli]
	cp $ff
	jr z, .done
	ld a, [de]
	inc de
	or a
	jr z, .loop ; is Basic Stage
	inc c
	jr .loop
.done	
	ld a, c
	ret
WickedGustEffect:
	call EnergyRemoval_EnergyCheck
	ret nc
	jr HurricaneEffect
BlessedWindsEffect:
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld d, h
	ld e, DUELVARS_ARENA_CARD_STAGE
	ld c, 0
	call CountHowManyEvolvedPkmnOnBench.loop
	cp 3
	ret c
	;fallthrough
HurricaneEffect:
	call HandleNoDamageOrEffect
	ret c ; is unaffected

	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret z ; return if Pokemon was KO'd

; look at all the card locations and put all cards
; that are in the Arena in the hand.
	call SwapTurn
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_locations
	ld a, [hl]
	cp CARD_LOCATION_ARENA
	jr nz, .next_card
	; card in Arena found, put in hand
	ld a, l
	call AddCardToHand
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_locations

; empty the Arena card slot
	ld l, DUELVARS_ARENA_CARD
	ld a, [hl]
	ld [hl], $ff
	ld l, DUELVARS_ARENA_CARD_HP
	ld [hl], 0
	call LoadCardDataToBuffer1_FromDeckIndex
	ld hl, wLoadedCard1Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2
	ldtx hl, PokemonAndAllAttachedCardsReturnedToHandText
	jp SwapTurn

ClefairyMetronome_UseAttackEffect:
	ld a, 3 ; energy cost of this attack
;	fallthrough

; handles Metronome selection, and validates
; whether it can use the selected attack.
; if unsuccessful, returns carry.
; input:
;	a = amount of colorless energy needed for Metronome
HandlePlayerMetronomeEffect:
	ld [wMetronomeEnergyCost], a
	ldtx hl, ChooseOppAttackToBeUsedWithMetronomeText
	call DrawWideTextBox_WaitForInput

	farcall HandleDefendingPokemonAttackSelection
	ret c ; return if operation cancelled

; store this attack as selected attack to use
	ld hl, wMetronomeSelectedAttack
	ld [hl], d
	inc hl
	ld [hl], e

; compare selected attack's name with
; the attack that is loaded, which is Metronome.
; if equal, then cannot select it.
; (i.e. cannot use Metronome with Metronome.)
	ld hl, wLoadedAttackName
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push hl
	call SwapTurn
	call CopyAttackDataAndDamage_FromDeckIndex
	call SwapTurn
	pop de
	ld hl, wLoadedAttackName
	ld a, e
	cp [hl]
	jr nz, .try_use
	inc hl
	ld a, d
	cp [hl]
	jr nz, .try_use
	; cannot select Metronome
	ldtx hl, UnableToSelectText
.failed
	call DrawWideTextBox_WaitForInput
.set_carry
	retscf

.try_use
; run the attack checks to determine
; whether it can be used.
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_1
	call TryExecuteEffectCommandFunction
	jr c, .failed
	ld a, EFFECTCMDTYPE_INITIAL_EFFECT_2
	call TryExecuteEffectCommandFunction
	jr c, .set_carry
	; successful

	ld a, OPPACTION_USE_METRONOME_ATTACK
	ldh [hOppActionTableIndex], a

	ldh a, [hTempCardIndex_ff9f]
	ld [wPlayerAttackingCardIndex], a
	ld a, [wSelectedAttack]
	ld [wPlayerAttackingAttackIndex], a
	ld a, [wTempCardID_ccc2 + 0]
	ld [wPlayerAttackingCardID + 0], a
	ld a, [wTempCardID_ccc2 + 1]
	ld [wPlayerAttackingCardID + 1], a
	or a
	ret

; does nothing for AI.
HandleAIMetronomeEffect:
	ret

DoTheWaveEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	dec a ; don't count arena card
	jp Atimes10AndAddtoDamage
CheckIfyouhave3orMoreLightningPKMNinBench:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a
	ld e, PLAY_AREA_BENCH_1
	ld c, 0

; go through every Pokemon in the Play Area, add 10 per injured mon.
.loop_play_area
; check its damage
	ld a, e
	ldh [hTempPlayAreaLocation_ff9d], a
	ldh a, [hTempPlayAreaLocation_ff9d]
	call GetPlayAreaCardColor
	cp TYPE_PKMN_LIGHTNING
	jr nz, .next_pkmn

; add to damage
	inc c
.next_pkmn
	inc e
	dec d
	jr nz, .loop_play_area
	ld a, c
	ret
VoltTackleCheck:
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	ret z
	; falltrough
Deal20DamageToSelfEffect:
	ld a, 20
	jp DealRecoilDamageToSelf
PounceEffect:
	ld a, SUBSTATUS2_REDUCE_BY_10
	jp ApplySubstatus2ToDefendingCard
SuperFang_AIEffect:
	call SuperFang_HalfHPEffect
	jp SetDefiniteAIDamage

SuperFang_HalfHPEffect:
	ld a, DUELVARS_ARENA_CARD_HP
	set UNAFFECTED_BY_WEAKNESS_RESISTANCE_F, [hl]
	call GetNonTurnDuelistVariable
	srl a
	bit 0, a
	jr z, .rounded
	; round up
	add 5
.rounded
	jp SetDefiniteDamage
DastardlyJabEffect:
	call IsPoisoned
	ret c ; return if asleep
	jr LifeDrain50PerentEffect.next
LifeDrain_AIEffect:
	call LifeDrain50PerentEffect
	jp SetDefiniteAIDamage	
LifeDrain50PerentEffect:
	call LoadTxRam3
	ldtx de, LifeDrainCoinText
	call TossCoin_BankB
	ret nc 
.next	
	ld a, ATK_ANIM_DARK_MIND_GLOW
	call Func_2fea9 ;Falltrough	
LifeDrainEffect:	
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	ret z
	ld [hl], 10
	ld l, DUELVARS_ARENA_CARD
	ld a, [hl]
	ret
; return carry if no Pokemon in Bench
TrainerCardAsPokemon_BenchCheck:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ldtx hl, EffectNoPokemonOnTheBenchText
	cp 2
	ret

TrainerCardAsPokemon_PlayerSelectSwitch:
	ldh a, [hTemp_ffa0]
	or a
	ret nz ;no need to Switch IF its not Arena card

	ldtx hl, SelectPokemonToPlaceInTheArenaText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

TrainerCardAsPokemon_DiscardEffect:
	ldh a, [hTemp_ffa0]
	ld e, a
	call MovePlayAreaCardToDiscardPile
	ldh a, [hTemp_ffa0]
	or a
	jr nz, .shift_cards
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	call SwapArenaWithBenchPokemon
	call FerroCheck
.shift_cards
	jp ShiftAllPokemonToFirstPlayAreaSlots

HealingWind_InitialEffect:
	retscf

FloralBreeze_PlayAreaHealEffect:
; play initial animation
	call GlowAnimationsEffect
	call PlayHealingWindAnimation
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a
	ld e, PLAY_AREA_ARENA
.loop_play_area
	push de
	ld a, e
	ldh [hTempPlayAreaLocation_ff9d], a
	call GetCardDamageAndMaxHP
	or a
	jr z, .next_pkmn ; skip if no damage
	ld b, a
	call SetHealedThisTurn
	ld a, b
; if less than 20 damage, cap recovery at 10 damage
.nobeauti
	ld de, 10
	cp e
	jr nc, .heal
	ld e, a

.heal
; add HP to this card
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	add e
	ld [hl], a

; play heal animation
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld c, $01
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call WaitAttackAnimation
.next_pkmn
	pop de
	inc e
	dec d
	jr nz, .loop_play_area
	ret
HealingWind_PlayAreaHealEffect:
; play initial animation
	call PlayHealingWindAnimation
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a
	ld e, PLAY_AREA_ARENA
.loop_play_area
	push de
	ld a, e
	ldh [hTempPlayAreaLocation_ff9d], a
	call GetCardDamageAndMaxHP
	or a
	jr z, .next_pkmn ; skip if no damage
	ld b, a
	call SetHealedThisTurn
	ld a, b
; if less than 20 damage, cap recovery at 10 damage
.nobeauti
	ld de, 20
	cp e
	jr nc, .heal
	ld e, a

.heal
; add HP to this card
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	add e
	ld [hl], a

; play heal animation
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld c, $01
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call WaitAttackAnimation
.next_pkmn
	pop de
	inc e
	dec d
	jr nz, .loop_play_area
	ret

PlayHealingWindAnimation:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld c, $00
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call WaitAttackAnimation
	ld a, ATK_ANIM_HEALING_WIND_PLAY_AREA
	ld [wLoadedAttackAnimation], a
	ret

CatPunchEffect:
	call SwapTurn
	call PickRandomPlayAreaCard
	ld b, a
	ld de, 20
	call DealDamageToPlayAreaPokemon_RegularAnim
	bank1call HandleBetweenTurnKnockOuts
	jp SwapTurn

MorphEffect:
	call .PickRandomBasicPokemonFromDeck
	jr nc, .successful
	ldtx hl, AttackUnsuccessfulText
	jp DrawWideTextBox_WaitForInput

.successful
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	jr z, .skip_discard_stage_below

; if this is a stage 1 Pokemon (in case it's used
; by Clefable's Metronome attack) then first discard
; the lower stage card.
	push hl
	xor a
	ldh [hTempPlayAreaLocation_ff9d], a
	bank1call GetCardOneStageBelow
	ld a, d
	call PutCardInDiscardPile
	pop hl
	ld [hl], BASIC

.skip_discard_stage_below
; overwrite card ID
	ldh a, [hTempCardIndex_ff98]
	call GetCardIDFromDeckIndex
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ldh [hTempCardIndex_ff98], a
	push de
	call _GetCardIDFromDeckIndex
	pop de
	ld [hl], d
	dec hl
	ld [hl], e

; overwrite HP to new cards maximum HP
	call GetArenaCardDamageAndMaxHP
	ld a, DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	ld [hl], c

; clear changed color and status
	ld l, DUELVARS_ARENA_CARD_CHANGED_TYPE
	ld [hl], $00
	call ClearAllStatusConditions

; load both card's names for printing text
	ld a, [wTempTurnDuelistCardID + 0]
	ld e, a
	ld a, [wTempTurnDuelistCardID + 1]
	ld d, a
	call LoadCardDataToBuffer2_FromCardID
	ld hl, wLoadedCard2Name
	ld de, wTxRam2
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	inc de
	ldh a, [hTempCardIndex_ff98]
	call LoadCardDataToBuffer2_FromDeckIndex
	ld hl, wLoadedCard2Name
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ldtx hl, MetamorphsToText
	call DrawWideTextBox_WaitForInput

	xor a
	ld [wDuelDisplayedScreen], a
	ret

; picks a random Pokemon in the Deck to morph
; needs to be a Basic Pokemon that isn't Ditto
; returns carry if no Pokemon were found.
.PickRandomBasicPokemonFromDeck
	call CreateDeckCardList
	ret c ; empty deck
	ld hl, wDuelTempList
	push hl
	call ShuffleCards
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call GetCardIDFromDeckIndex
	pop hl
.loop_deck
	ld a, [hli]
	ldh [hTempCardIndex_ff98], a
	cp $ff
	jr z, .set_carry
	call CheckIfCardIsNotPkmn
	jr nc, .loop_deck ; skip non-Pokemon cards
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .loop_deck ; skip non-Basic cards
	ld a, [wLoadedCard2ID]
	cp e
	jr z, .loop_deck ; skip cards with same ID as Arena card
	ldh a, [hTempCardIndex_ff98]
	or a
	ret
.set_carry
	retscf

; returns in a and [hTempCardIndex_ff98] the deck index
; of random Basic Pokemon card in deck.
; if none are found, return carry.
PickRandomBasicCardFromDeck:
	call CreateDeckCardList
	ret c ; return if empty deck
	ld hl, wDuelTempList
	call ShuffleCards
.loop_deck
	ld a, [hli]
	ldh [hTempCardIndex_ff98], a
	cp $ff
	jr z, .set_carry
	call CheckIfCardIsNotPkmn
	jr nc, .loop_deck ; skip if not Pokemon card
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .loop_deck ; skip if not Basic stage
	ldh a, [hTempCardIndex_ff98]
	or a
	ret
.set_carry
	retscf
Gale_SwitchEffect:
	ld a, ATK_ANIM_GALE
	ld [wLoadedAttackAnimation], a
; if Defending card is unaffected by attack
; jump directly to switching this card only.
	bank1call HandleBetweenTurnKnockOuts
	call HandleNoDamageOrEffect
	jr c, .SwitchWithRandomBenchPokemon
	
; handle switching Defending card
	ld a, DUELVARS_ARENA_CARD_HP
	call GetNonTurnDuelistVariable
	or a
	jr nz, .skip_destiny_bond
	bank1call HandleDestinyBondSubstatus
.skip_destiny_bond
	call SwapTurn
	call .SwitchWithRandomBenchPokemon
	jr c, .skip_clear_damage
; clear dealt damage because Pokemon was switched
	xor a
	ld hl, wDealtDamage
	ld [hli], a
	ld [hl], a
	inc a
	ld [wDefendingWasForcedToSwitch], a
	call FerroCheck
.skip_clear_damage
	call SwapTurn
	call .SwitchWithRandomBenchPokemon
	jp FerroCheck
;	fallthrough for attacking card switch

.SwitchWithRandomBenchPokemon
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	cp 2
	ret c ; return if no Bench Pokemon

; get random Bench location and swap
	dec a
	call Random
	inc a
	ld e, a
	call SwapArenaWithBenchPokemon
	xor a
	ld [wDuelDisplayedScreen], a
	ret

FerroCheck: ; needs to return with same turn player as entered it
	bank1call HandleBetweenTurnKnockOuts
	call CountOppPrizes
	or a
	ret z
	call CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
	ret c
	ld de, FERROTHORN
	call CountPokemonIDInBothPlayAreas
	jp z,.next
	
	ld e, PLAY_AREA_ARENA
	call Put1DamageCounterOnTarget
.next
	ld a, [wDefendingWasForcedToSwitch]
	or a
	ret z
	xor a
	ld [wDefendingWasForcedToSwitch], a
	ld de, SANDACONDA	
	call CountPokemonIDInPlayArea
	or a
	ret z
; discards cards from the turn holder's deck
; input: a = number of cards to discard
.discard_a 
	ld [hTemp_ffa0], a
	call GlowAnimationsEffect
	jp Wildfire_DiscardDeckEffect

FriendshipSong_AddToBench50PercentEffect:
.successful
	call PickRandomBasicCardFromDeck
	jr nc, .put_in_bench
	ld a, ATK_ANIM_FRIENDSHIP_SONG
	call Func_2c12e
	call .none_came_text
	jp Func_2c0bd

.put_in_bench
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	ld a, ATK_ANIM_FRIENDSHIP_SONG
	call Func_2c12e
	ldh a, [hTempCardIndex_ff98]
	ldtx hl, CameToTheBenchText
	bank1call DisplayCardDetailScreen
	jp Func_2c0bd

.none_came_text
	ldtx hl, NoneCameText
	jp DrawWideTextBox_WaitForInput

ClangingScalesEffect:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + LIGHTNING]
	cp 1
	ret nc ; no T attached
	;fallthrough
ClangingEffect:
	ld a, SUBSTATUS1_INCREASE_BY_30
	jp ApplySubstatus1ToDefendingCard	
PillarEffect:
	ld a, SUBSTATUS1_NO_DAMAGE_BENCH
	jp ApplySubstatus1ToDefendingCard	
; returns carry if either there are no damage counters
; or no Energy cards attached in the Play Area.
SuperPotion_DamageEnergyCheck:
	call PlayArea_DamageCheck
	ret c ; no damage counters
	call CheckIfThereAreAnyEnergyCardsAttached
	ldtx hl, ThereIsNoEnergyCardAttachedText
	ret


SuperPotion_PlayerSelectEffect:
	ldtx hl, ChoosePokemonToRemoveDamageCounterFromText
	call DrawWideTextBox_WaitForInput
.start
	bank1call HasAlivePokemonInPlayArea
.read_input
	bank1call OpenPlayAreaScreenForSelection
	ret c ; exit if B is pressed
	ld e, a
	call GetCardDamageAndMaxHP
	or a
	jr z, .read_input ; Pokemon has no damage?
	ldh a, [hCurMenuItem]
	ld e, a
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	or a
	jr nz, .got_pkmn
	; no energy cards attached
	ldtx hl, NoEnergyCardsText
	call DrawWideTextBox_WaitForInput
	jr .start

.got_pkmn
; Pokemon has damage and Energy cards attached,
; prompt the Player for Energy selection to discard.
	ldh a, [hCurMenuItem]
	bank1call CreateArenaOrBenchEnergyCardList
	ldh a, [hCurMenuItem]
	bank1call DisplayEnergyDiscardScreen
	bank1call HandleEnergyDiscardMenuInput
	ret c ; exit if B was pressed

	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ld e, a

; cap the healing damage if
; it would make it exceed max HP.
	call GetCardDamageAndMaxHP
	ld c, 60
	cp 60
	jr nc, .heal
	ld c, a
.heal
	ld a, c
	ldh [hPlayAreaEffectTarget], a
	or a
	ret

SuperPotion_HealEffect:
	ldh a, [hTemp_ffa0]
	call DiscardCard
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTempPlayAreaLocation_ff9d], a
	ldh a, [hPlayAreaEffectTarget]
	jp HealPlayAreaCardHP

; checks if there is at least one Energy card
; attached to some card in the Turn Duelist's Play Area.
; return no carry if one is found,
; and returns carry set if none is found.
CheckIfThereAreAnyEnergyCardsAttached:
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_deck
	ld a, [hl]
	bit CARD_LOCATION_PLAY_AREA_F, a
	jr z, .next_card ; skip if not in Play Area
	ld a, l
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_TRAINER
	jr z, .next_card ; skip if its a Trainer card
	cp TYPE_TOOL
	jr z, .next_card
	cp TYPE_SUPPORTER
	jr z, .next_card ; skip if its a Trainer card
	cp TYPE_ENERGY
	jr nc, .found
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_deck
	retscf
.found
	or a
	ret

; handles Player selection for Pokemon in Play Area,
; then opens screen to choose one of the energy cards
; attached to that selected Pokemon.
; outputs the selection in:
;	[hTemp_ffa0] = play area location
;	[hTempPlayAreaLocation_ffa1] = index of energy card
HandlePokemonAndEnergySelectionScreen:
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	ret c ; exit if B is pressed
	ld e, a
	call GetPlayAreaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
	or a
	jr nz, .has_energy
	ldtx hl, NoEnergyCardsText
	call DrawWideTextBox_WaitForInput
	jr HandlePokemonAndEnergySelectionScreen ; loop back to start

.has_energy
	ldh a, [hCurMenuItem]
	bank1call CreateArenaOrBenchEnergyCardList
	ldh a, [hCurMenuItem]
	bank1call DisplayEnergyDiscardScreen
	bank1call HandleEnergyDiscardMenuInput
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

ImakuniEffectCheck:
	call CheckCannotUseDueToStatus
	ldtx hl, ThereWasNoEffectText
	ret

ImakuniEffect:
; play confusion animation and confuse card
	ld a, ATK_ANIM_OWN_CONFUSION
	call Func_2fea9
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and PSN_DBLPSN
	or CONFUSED
	ld [hl], a
	bank1call DrawDuelHUDs
	ret

Rocket_EnergyCheck:
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	call SwapTurn
	cp 3
	ret c
	;falltrough
; returns carry if opponent has no energy cards attached
EnergyRemoval_EnergyCheck:
	call SwapTurn
	call CheckIfThereAreAnyEnergyCardsAttached
	ldtx hl, NoEnergyAttachedToOpponentsActiveText
	jp SwapTurn

EnergyRemoval_PlayerSelection:
	ldtx hl, ChoosePokemonToRemoveEnergyFromText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	call HandlePokemonAndEnergySelectionScreen
	jp SwapTurn

EnergyRemoval_AISelection:
	jp AIPickEnergyCardToDiscardFromDefendingPokemon

EnergyRemoval_DiscardEffect:
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	call DiscardCard
	call SwapTurn
	call IsPlayerTurn
	ret c

; show Player which Pokemon was affected
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call Func_2c10b
	jp SwapTurn

; return carry if no other card in hand to discard
; or if there are no Basic Energy cards in Discard Pile.
EnergyRetrieval_HandEnergyCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	cp 2
	ldtx hl, NotEnoughCardsInHandText
	ret c ; return if doesn't have another card to discard
	call CreateEnergyCardListFromDiscardPile_OnlyBasic
	ldtx hl, ThereAreNoBasicEnergyCardsInDiscardPileText
	ret

EnergyRetrieval_PlayerHandSelection:
	ldtx hl, ChooseCardToDiscardFromHandText
	call DrawWideTextBox_WaitForInput
	call CreateHandCardList
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromDuelTempList
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	bank1call DisplayCardList
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempList], a
	ret	
EnergyDraw_PlayerHandSelection:
	call SetUsedPokemonPowerThisTurn
	farcall EnergyDraw_PlayerHandSelection2
	ret
EnergyDrawAnyEnergy_PlayerHandSelection:
	farcall EnergyDrawAnyEnergy_PlayerHandSelection2
	ret	
EnergyRetrieval_PlayerDiscardPileSelection:
	farcall	EnergyRetrieval_PlayerDiscardPileSelection2
	ret
EnergyRetrieval_DiscardAndAddToHandEffect:
	call PutSelectedCardInDiscardPile
	ld de, wDuelTempList
.loop
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .done
	call MoveDiscardPileCardToHand
	call AddCardToHand
	jr .loop
.done
	call IsPlayerTurn
	ret c
	bank1call Func_4b38
	ret
EnergySearch_PlayerSelection:
	farcall EnergySearch_PlayerSelection2
	ret
; check if card index in a is a Basic Energy card.
; returns carry in case it's not.
CheckIfCardIsBasicEnergy:
	call CheckIfCardIsNotPkmn
	jr c, .not_basic_energy
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr nc, .not_basic_energy
; is basic energy
	or a
	ret
.not_basic_energy
	retscf	
Find0RetreatCost_PlayerSelection:
	call PutSelectedCardInDiscardPile
	farcall Find0RetreatCost
	ret
Find3orMoreRetreatCost_PlayerSelection:
	call PutSelectedCardInDiscardPile
	farcall Find3orMoreRetreatCost
	ret
ProfessorOakCheck:
	call CountOppPrizes
	cp 4
	jr c, ProfessorOakEffect
	;fallthrough
ProfessorOakEffect2:
; discard hand
	call CreateHandCardList
	call SortCardsInDuelTempListByID
	ld hl, wDuelTempList
.discard_loop
	ld a, [hli]
	cp $ff
	jr z, Draw_5_Cards
	call RemoveCardFromHand
	call PutCardInDiscardPile
	jr .discard_loop
Draw_5_Cards:
	ld a, 5
	bank1call DisplayDrawNCardsScreen
	ld c, 5
	jr Draw_Loop	
ProfessorOakEffect:
; discard hand
	call CreateHandCardList
	call SortCardsInDuelTempListByID
	ld hl, wDuelTempList
.discard_loop
	ld a, [hli]
	cp $ff
	jr z, .draw_cards
	call RemoveCardFromHand
	call PutCardInDiscardPile
	jr .discard_loop

.draw_cards
	ld a, 7
	bank1call DisplayDrawNCardsScreen
	ld c, 7
	;falltrough
Draw_Loop:
	call DrawCardFromDeck
	jr c, .done
	call AddCardToHand
	dec c
	jr nz, Draw_Loop
.done
	ret
SweetSpike_PlayerSelection:
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	jr nz, Potion_PlayerSelection
	retscf
Potion_PlayerSelection:
	bank1call HasAlivePokemonInPlayArea
.read_input
	bank1call OpenPlayAreaScreenForSelection
	ret c ; exit is B was pressed
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ld e, a
	call GetCardDamageAndMaxHP
	or a
	jr z, .read_input ; no damage, loop back to start
; cap damage
	ld c, 30
	cp 30
	jr nc, .skip_cap
	ld c, a
.skip_cap
	ld a, c
	ldh [hTempPlayAreaLocation_ffa1], a
	or a
	ret
SweetSpike_HealEffect:
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	jr nz, Potion_HealEffect
	jp Heal10Effect	
Potion_HealEffect:
	ldh a, [hTemp_ffa0]
	ldh [hTempPlayAreaLocation_ff9d], a
	ldh a, [hTempPlayAreaLocation_ffa1]
	jp HealPlayAreaCardHP
MirrorDrawEffect:
	ldtx de, AttackSuccessCheckText
	call TossCoin_BankB
	ret nc ; tails
	call Shuffle_Hand_Into_Deck
	call Func_2c0bd
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	or a
	ret z
	add 1
	ld c, a	
	jr GamblerEffect.draw_cards

GamblerEffect:
; discard Gambler card from hand
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromHand
	call PutCardInDiscardPile

.shuffle_cards_into_deck
	call Shuffle_Hand_Into_Deck

.check_coin_toss
	call Func_2c0bd
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	or a
	ret z
	ld c, a

; correct number of cards to draw is in c
.draw_cards
	ld a, c
	bank1call DisplayDrawNCardsScreen
	jp Draw_Loop
Shuffle_Hand_Into_Deck:
	call CreateHandCardList
	call SortCardsInDuelTempListByID
	ld hl, wDuelTempList
.loop_return_deck
	ld a, [hli]
	cp $ff
	ret z
	call RemoveCardFromHand
	call ReturnCardToDeck
	jr .loop_return_deck
; return carry if not enough cards in hand to discard
; or if there are no cards in the Discard Pile
ItemFinder_HandDiscardPileCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ldtx hl, NotEnoughCardsInHandText
	cp 3
	ret c
	jp CreateTrainerCardListFromDiscardPile

ItemFinder_PlayerSelection:
	call HandlePlayerSelection2HandCardsToDiscard
	ret c ; was operation cancelled?

; cards were selected to discard from hand.
; now to choose a Trainer card from Discard Pile.
	call CreateTrainerCardListFromDiscardPile
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseCardToPlaceInHandText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
	bank1call DisplayCardList
	ldh [hTempList + 2], a ; placed after the 2 cards selected to discard
	ret

TelepassEffect:
	call ShuffleDeck
	call CreateSupporterCardListFromDiscardPile
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, PleaseSelectCardText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
.loop_input
	bank1call DisplayCardList
	jr c, .loop_input
	ldh a, [hTemp_ffa0]
	call PlayTrainerCardb
	jp SetUsedPokemonPowerThisTurn

ItemFinder_DiscardAddToHandEffect:
; discard cards from hand
	call PutSelectedCardInDiscardPile
	ld a, [hli]
	call RemoveCardFromHand
	call PutCardInDiscardPile

; place card from Discard Pile to hand
	ld a, [hl]
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call IsPlayerTurn
	ret c
; display card in screen
	ldh a, [hTempList + 2]
	ldtx hl, WasPlacedInTheHandText
	bank1call DisplayCardDetailScreen
	ret

Defender_PlayerSelection:
	call LoadCard1NameToRamText
	ldtx hl, ChoosePokemonToAttachToolToText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInPlayArea
.loop
	bank1call OpenPlayAreaScreenForSelection
	ret c ; exit if B was pressed
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call CheckPokemonHasNoToolsAttached
	ret nc
	call DrawWideTextBox_WaitForInput
	jr .loop

Defender_AttachDefenderEffect:
; attach Trainer card to Play Area Pokemon
	ldh a, [hTemp_ffa0]
	ld e, a
	ldh a, [hTempCardIndex_ff9f]
	call PutHandCardInPlayArea

; increase number of Defender cards of this location by 1
	ldh a, [hTemp_ffa0]
	farcall PrintAttachedEnergyToPokemon
	add DUELVARS_ARENA_CARD_ATTACHED_TOOL
	get_turn_duelist_var
	inc [hl]
	call IsPlayerTurn
	ret c

	ldh a, [hTemp_ffa0]
	jp Func_2c10b

; returns carry if the given Pokémon has a Tool attached to it
; input:
;   a: PLAY_AREA_* of the card to check
CheckPokemonHasNoToolsAttached:
	add DUELVARS_ARENA_CARD_ATTACHED_TOOL
	get_turn_duelist_var
	or a
	ret z
; there is an attached tool
	ldtx hl, AlreadyHasAToolAttachedText
	scf
	ret

; return carry if Bench is full.
Max_BenchCheck:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	cp MAX_PLAY_AREA_POKEMON
	ccf
	ldtx hl, NoSpaceOnTheBenchText
	ret

MysteriousFossil_PlaceInPlayAreaEffect:
	ldh a, [hTempCardIndex_ff9f]
	jp PutHandPokemonCardInPlayArea

; return carry if Arena card has no status to heal.
FullHeal_StatusCheck:
	call CheckIfArenaPKMNhasAStatus
	ret nz
	ldtx hl, NotAffectedByPoisonSleepParalysisOrConfusionText
	retscf

FullHeal_ClearStatusEffect:
	ld a, ATK_ANIM_FULL_HEAL
	call Func_2fea9
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	ld [hl], NO_STATUS
	bank1call DrawDuelHUDs
	jp FetchEffect
ImposterProfessorOakEffect2:
	call PutSelectedCardInDiscardPile
	;fallthrough
ImposterProfessorOakEffect:
	call SwapTurn
	call CreateHandCardList
	call SortCardsInDuelTempListByID

; first return all cards in hand to the deck.
	ld hl, wDuelTempList
.loop_return_deck
	ld a, [hli]
	cp $ff
	jr z, .done_return
	call RemoveCardFromHand
	call ReturnCardToDeck
	jr .loop_return_deck

; then draw 7 cards from the deck.
.done_return
	call Func_2c0bd
	ld a, 4
	bank1call DisplayDrawNCardsScreen
	ld c, 4
.loop_draw
	call DrawCardFromDeck
	jr c, .done
	call AddCardToHand
	dec c
	jr nz, .loop_draw
.done
	jp SwapTurn

SwirlEffect:
	call AskThePlayerYesorNo
	ret nz
	call SwapTurn
	call ImposterProfessorOakEffect
	call SwapTurn
	jp ImposterProfessorOakEffect

; return carry if not enough cards in hand to discard
; or if there are no cards left in the deck.
HandDeckCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ldtx hl, NotEnoughCardsInHandText
	cp 3
	ret c
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ldtx hl, NoCardsLeftInTheDeckText
	cp DECK_SIZE
	ccf
	ret

HandDeckCheckfor2:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ldtx hl, ThereAreNoCardsInHandThatYouCanChangeText
	cp 2
	ret c ; return if no other cards in hand
	call CreatePokemonCardListFromHand
	ldtx hl, ThereAreNoCardsInHandThatYouCanChangeText
	ret

Red_PlayerDiscardHandSelection:
	jp HandlePlayerSelection2HandCardsToDiscard

Red_PlayerDeckSelection:
	call CreateDeckCardList
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseCardToPlaceInHandText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
.loop_input
	bank1call DisplayCardList
	jr c, .loop_input ; can't exit with B button
	ldh [hTempList + 2], a
	ret

Red_DiscardAddToHandEffect:
; discard cards from hand
	call PutSelectedCardInDiscardPile
	ld a, [hli]
	call RemoveCardFromHand
	call PutCardInDiscardPile

; add card from deck to hand
	ld a, [hl]
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	jp Func_2c0bd

ClefairyDoll_PlaceInPlayAreaEffect:
	ldh a, [hTempCardIndex_ff9f]
	jp PutHandPokemonCardInPlayArea

HorrorChantCheckandSelection:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ld d, a
	ld e, PLAY_AREA_BENCH_3
	ret z
	call SwapTurn
	call MrFuji_PlayerSelection
	call MrFuji_ReturnToDeckEffect
	jp SwapTurn	
MrFuji_PlayerSelection:
	ldtx hl, ChoosePokemonToReturnToTheDeckText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInBench	
	bank1call OpenPlayAreaScreenForSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ret

MrFuji_ReturnToDeckEffect:
; get Play Area locations card index
	ldh a, [hTemp_ffa0]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ldh [hTempCardIndex_ff98], a

; find all cards that are in the same location
; (previous evolutions and energy cards attached)
; and return them all to the deck.
	ldh a, [hTemp_ffa0]
	or CARD_LOCATION_PLAY_AREA
	ld e, a
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop_cards
	push de
	push hl
	ld a, [hl]
	cp e
	jr nz, .next_card
	ld a, l
	call ReturnCardToDeck
.next_card
	pop hl
	pop de
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_cards

; clear Play Area location of card
	ldh a, [hTemp_ffa0]
	ld e, a
	call EmptyPlayAreaSlot
	ld l, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	dec [hl]
	call ShiftAllPokemonToFirstPlayAreaSlots

; if Trainer card wasn't played by the Player,
; print the selected Pokemon's name and show card on screen.
	call IsPlayerTurn
	jr c, .done
	ldh a, [hTempCardIndex_ff98]
	call LoadCardDataToBuffer1_FromDeckIndex
	ld hl, wLoadedCard1Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2
	bank1call DrawLargePictureOfCard
	ldtx hl, PokemonAndAllAttachedCardsWereReturnedToDeckText
	call DrawWideTextBox_WaitForInput
.done
	jp Func_2c0bd

PlusPowerEffect:
; attach Trainer card to Arena Pokemon
	ld e, PLAY_AREA_ARENA
	ldh a, [hTempCardIndex_ff9f]
	call PutHandCardInPlayArea

; increase number of Defender cards of this location by 1
	ld a, DUELVARS_ARENA_CARD_ATTACHED_PLUSPOWER
	get_turn_duelist_var
	inc [hl]
	ret

; return carry if no Pokemon in the Bench.
Your_BenchCheck:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ldtx hl, EffectNoPokemonOnTheBenchText
	cp 2
	ret

Switch_PlayerSelection:
	ldtx hl, SelectPkmnOnBenchToSwitchWithActiveText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ret

Switch_SwitchEffect:
	call SwapArenaWithBenchPokemon2
	jp FerroCheck

PlayArea_DamageCheck:
	call CheckIfPlayAreaHasAnyDamage
	ldtx hl, NoPokemonWithDamageCountersText
	ret
PokemonCenter_HealDiscardEnergyEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a
	ld e, PLAY_AREA_ARENA

; go through every Pokemon in the Play Area
; and heal all damage & discard their Energy cards.
.loop_play_area
; check its damage
	ld a, e
	ldh [hTempPlayAreaLocation_ff9d], a
	call GetCardDamageAndMaxHP
	or a
	jr z, .next_pkmn ; if no damage, skip Pokemon

; heal all its damage
	push de
	ld e, a
	ld d, $00
	call HealPlayAreaCardHP

; loop all cards in deck and for all the Energy cards
; that are attached to this Play Area location Pokemon,
; place them in the Discard Pile.
	ldh a, [hTempPlayAreaLocation_ff9d]
	or CARD_LOCATION_PLAY_AREA
	ld e, a
	ld a, $00
	get_turn_duelist_var
.loop_deck
	ld a, [hl]
	cp e
	jr nz, .next_card_deck ; not attached to card, skip
	ld a, l
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	and TYPE_ENERGY
	jr z, .next_card_deck ; not Energy, skip
	ld a, l
	call DiscardCard
.next_card_deck
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop_deck

	pop de
.next_pkmn
	inc e
	dec d
	jr nz, .loop_play_area
	ret

; return carry if non-Turn Duelist has full Bench
; or if they have no Basic Pokemon cards in Discard Pile.
PokemonFlute_BenchCheck:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	ldtx hl, NoSpaceOnTheBenchText
	cp MAX_PLAY_AREA_POKEMON
	ccf
	ret c ; not enough space in Bench
	; check Discard Pile
	call SwapTurn
	call CreateBasicPokemonCardListFromDiscardPile
	ldtx hl, ThereAreNoPokemonInDiscardPileText
	jp SwapTurn

PokemonFlute_PlayerSelection:
; create Discard Pile list
	call SwapTurn
	call CreateBasicPokemonCardListFromDiscardPile

; display selection screen and store Player's selection
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChoosePokemonToPlaceInPlayText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
	bank1call DisplayCardList
	call SwapTurn
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	ret

PokemonFlute_PlaceInPlayAreaText:
; place selected card in non-Turn Duelists Bench
	call SwapTurn
	ldh a, [hTemp_ffa0]
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea
	call SwapTurn

; unless it was the Player who played the card,
; display the Pokemon card on screen.
	call IsPlayerTurn
	ret c
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ldtx hl, CardWasChosenText
	bank1call DisplayCardDetailScreen
	jp SwapTurn

Wally_HandPlayAreaCheck:
	call CreatePlayableStage2PokemonCardListFromHand
	jr c, .cannot_evolve
	bank1call IsPrehistoricPowerActive
	ret
.cannot_evolve
	ldtx hl, ConditionsForEvolvingToStage2NotFulfilledText
	retscf

Wally_PlayerSelection:
; create hand list of playable Stage2 cards
	call CreatePlayableStage2PokemonCardListFromHand
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu

; handle Player selection of Stage2 card
	ldtx hl, PleaseSelectCardText
	ldtx de, DuelistHandText
	bank1call SetCardListHeaderText
	bank1call DisplayCardList
	ret c ; exit if B was pressed

	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	ldtx hl, ChooseBasicPokemonToEvolveText
	call DrawWideTextBox_WaitForInput

; handle Player selection of Basic card to evolve
	bank1call HasAlivePokemonInPlayArea
.read_input
	bank1call OpenPlayAreaScreenForSelection
	ret c ; exit if B was pressed
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ld e, a
	ldh a, [hTemp_ffa0]
	ld d, a
	call CheckIfCanEvolveInto_BasicToStage2
	jr c, .read_input ; loop back if cannot evolve this card
	or a
	ret

Wally_EvolveEffect:
	ldh a, [hTempCardIndex_ff9f]
	push af
	ld hl, hTemp_ffa0
	ld a, [hli]
	ldh [hTempCardIndex_ff98], a
	ld a, [hl] ; hTempPlayAreaLocation_ffa1
	ldh [hTempPlayAreaLocation_ff9d], a

; load the Basic Pokemon card name to RAM
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	ld hl, wLoadedCard1Name
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call LoadTxRam2

; evolve card and overwrite its stage as STAGE2_WITHOUT_STAGE1
	ldh a, [hTempCardIndex_ff98]
	call EvolvePokemonCard
	ld [hl], STAGE2_WITHOUT_STAGE1

; load Stage2 Pokemon card name to RAM
	ldh a, [hTempCardIndex_ff98]
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, 18
	call CopyCardNameAndLevel
	xor a
	ld [hl], a ; $0 character
	ld hl, wTxRam2_b
	ld [hli], a
	ld [hl], a

; display Pokemon picture and play sfx,
; print the corresponding card names.
	bank1call DrawLargePictureOfCard
	ld a, SFX_POKEMON_EVOLUTION
	call PlaySFX
	ldtx hl, PokemonEvolvedIntoPokemonText
	call DrawWideTextBox_WaitForInput
	bank1call ProcessPlayedPokemonCard
	pop af
	ldh [hTempCardIndex_ff9f], a
	ret
SelfSleepEffect:
	call SwapTurn
	call SleepEffect
	jp SwapTurn
; creates list in wDuelTempList of all Stage2 Pokemon cards
; in the hand that can evolve a Basic Pokemon card in Play Area
; through use of Pokemon Breeder.
; returns carry if that list is empty.
CreatePlayableStage2PokemonCardListFromHand:
	call CreateHandCardList
	ret c ; return if no hand cards

; check if hand Stage2 Pokemon cards can be made
; to evolve a Basic Pokemon in the Play Area and, if so,
; add it to the wDuelTempList.
	ld hl, wDuelTempList
	ld e, l
	ld d, h
.loop_hand
	ld a, [hl]
	cp $ff
	jr z, .done
	call .CheckIfCanEvolveAnyPlayAreaBasicCard
	jr c, .next_hand_card
	ld a, [hl]
	ld [de], a
	inc de
.next_hand_card
	inc hl
	jr .loop_hand

.done
	ld a, $ff ; terminating byte
	ld [de], a
	ld a, [wDuelTempList]
	cp $ff
	scf ; return carry if empty
	ret z
	; not empty
	or a
	ret

; return carry if Stage2 card in a cannot evolve any
; of the Basic Pokemon in Play Area through Pokemon Breeder.
.CheckIfCanEvolveAnyPlayAreaBasicCard
	push de
	ld d, a
	call CheckIfCardIsNotPkmn
	jr nc, .set_carry ; skip if not Pokemon card
	ld a, [wLoadedCard2Stage]
	cp STAGE2
	jr nz, .set_carry ; skip if not Stage2

; check if can evolve any Play Area cards
	push hl
	push bc
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld c, a
	ld e, PLAY_AREA_ARENA
.loop_play_area
	push bc
	push de
	call CheckIfCanEvolveInto_BasicToStage2
	pop de
	pop bc
	jr nc, .done_play_area
	inc e
	dec c
	jr nz, .loop_play_area
; set carry
	scf
.done_play_area
	pop bc
	pop hl
	pop de
	ret
.set_carry
	pop de
	retscf

ScoopUp_PlayerSelection:
; print text box
	ldtx hl, ChoosePokemonToScoopUpText
	call DrawWideTextBox_WaitForInput

; handle Player selection
	bank1call HasAlivePokemonInPlayArea
	bank1call OpenPlayAreaScreenForSelection
	ret c ; exit if B was pressed

	ldh [hTemp_ffa0], a
	or a
	ret nz ; if it wasn't the Active Pokemon, we are done

; handle switching to a Pokemon in Bench and store location selected.
	call EmptyScreen
	ldtx hl, SelectPokemonToPlaceInTheArenaText
	call DrawWideTextBox_WaitForInput
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

ScoopUp_ReturnToHandEffect:
; store chosen card location to Scoop Up
	ldh a, [hTemp_ffa0]
	or CARD_LOCATION_PLAY_AREA
	ld e, a

; find Basic Pokemon card that is in the selected Play Area location
; and add it to the hand, discarding all cards attached.
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop
	ld a, [hl]
	cp e
	jr nz, .next_card ; skip if not in selected location
	ld a, l
	call CheckIfCardIsNotPkmn
	jr nc, .next_card ; skip if not Pokemon card
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .next_card  ; skip if not Basic stage
; found
	ld a, l
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	; optimization: break loop here, since
	; no two Basic Pokemon cards may occupy
	; the same Play Area location.
.next_card
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop

; since the card has been moved to hand,
; MovePlayAreaCardToDiscardPile will take care
; of discarding every higher stage cards and other cards attached.
	ldh a, [hTemp_ffa0]
	ld e, a
	call MovePlayAreaCardToDiscardPile

; if the Pokemon was in the Arena, clear status
	ldh a, [hTemp_ffa0]
	or a
	call z, ClearAllStatusConditions
.skip_clear_status

; if card was not played by Player, show detail screen
; and print corresponding text.
	call IsPlayerTurn
	jr c, .shift_or_switch
	ldtx hl, PokemonWasReturnedFromArenaToHandText
	ldh a, [hTemp_ffa0]
	or a
	jr z, .display_detail_screen
	ldtx hl, PokemonWasReturnedFromBenchToHandText
.display_detail_screen
	ldh a, [hTempCardIndex_ff98]
	bank1call DisplayCardDetailScreen

.shift_or_switch
; if card was in Bench, simply shift Pokemon slots...
	ldh a, [hTemp_ffa0]
	or a
	jr z, .switch
	jp ShiftAllPokemonToFirstPlayAreaSlots

.switch
; ...if Pokemon was in Arena, then switch it with the selected Bench card.
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld d, a
	ld e, PLAY_AREA_ARENA
	call SwapPlayAreaPokemon
	jp ShiftAllPokemonToFirstPlayAreaSlots
GenericReturnCardtoDeck_PlayerHandSelection:
	ldtx hl, ChooseCardFromYourHandToSwitchText
	call DrawWideTextBox_WaitForInput
	call CreateHandCardList
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	jr PokemonTrader_PlayerHandSelection.handle_Player_selection
PokemonTrader_PlayerHandSelection:
; print text box
	ldtx hl, ChooseCardFromYourHandToSwitchText
	call DrawWideTextBox_WaitForInput

; create list with all Pokemon cards in hand
	call CreatePokemonCardListFromHand
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu

.handle_Player_selection
	ldtx hl, ChooseCardToSwitchText
	ldtx de, DuelistHandText
	bank1call SetCardListHeaderText
	bank1call DisplayCardList
	ldh [hTemp_ffa0], a
	ret

PokemonTrader_PlayerDeckSelection:
; temporarily place chosen hand card in deck
; so it can be potentially chosen to be traded.
	call ReturnSelectedCardFromHandtoDeckEffect

; display deck card list screen
	ldtx hl, ChooseBasicOrEvolutionPokemonCardFromDeckText
	call DrawWideTextBox_WaitForInput
	call CreateDeckCardList
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChoosePokemonCardText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText

; handle Player selection
.read_input
	bank1call DisplayCardList
	jr c, .read_input ; pressing B loops back to selection
	call CheckIfCardIsNotPkmn
	jr nc, .read_input ; cant select non-Pokemon cards

; a valid card was selected, store its card index and
; place the selected hand card back to the hand.
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempPlayAreaLocation_ffa1], a
	ldh a, [hTemp_ffa0]
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	or a
	ret
PokemonTrader_TradeCardsEffect:
; place hand card in deck
	call ReturnSelectedCardFromHandtoDeckEffect
; place deck card in hand
	ldh a, [hTempPlayAreaLocation_ffa1]
	call SearchCardInDeckAndAddToHand
	call AddCardToHand

; display cards if the Pokemon Trader wasnt played by Player
	call IsPlayerTurn
	jr c, .done
	ldh a, [hTemp_ffa0]
	ldtx hl, PokemonWasReturnedToDeckText
	bank1call DisplayCardDetailScreen
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldtx hl, WasPlacedInTheHandText
	bank1call DisplayCardDetailScreen
.done
	jp Func_2c0bd
ReturnSelectedCardFromHandtoDeckEffect:
	ldh a, [hTemp_ffa0]
	call RemoveCardFromHand
	jp ReturnCardToDeck
; makes list in wDuelTempList with all Pokemon cards
; that are in Turn Duelist's hand.
; if list turns out empty, return carry.
CreatePokemonCardListFromHand:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ld c, a
	ld l, DUELVARS_HAND
	ld de, wDuelTempList
.loop
	ld a, [hl]
	call CheckIfCardIsNotPkmn
	jr nc, .next_hand_card
	ld a, [hl]
	ld [de], a
	inc de
.next_hand_card
	inc l
	dec c
	jr nz, .loop
	ld a, $ff ; terminating byte
	ld [de], a
	ld a, [wDuelTempList]
	cp $ff
	jr z, .set_carry
	or a
	ret
.set_carry
	retscf
Pokedex_PlayerSelection:
; print text box
	ldtx hl, RearrangeThe5CardsAtTopOfDeckText
	call DrawWideTextBox_WaitForInput

; cap the number of cards to reorder up to
; number of cards left in the deck (maximum of 5)
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ld b, a
	ld a, DECK_SIZE
	sub [hl]
	ld c, 5
	cp c
	jr nc, .no_cap
	ld c, a
.no_cap

; fill wDuelTempList with cards that are going to be sorted
	ld a, c
	inc a
	ld [wNumberOfCardsToOrder], a
	ld a, b
	add DUELVARS_DECK_CARDS
	ld l, a
	ld de, wDuelTempList
.loop_cards_to_order
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop_cards_to_order
	ld a, $ff ; terminating byte
	ld [de], a

.clear_list
; wDuelTempList + 10 will be filled with numbers from 1
; to 5 (or whatever the maximum order card is).
; so that the first item in that list corresponds to the first card
; the second item corresponds to the second card, etc.
; and the number in the list corresponds to the ordering number.
	call CountCardsInDuelTempList
	ld b, a
	ld a, 1
; fill order list with zeroes
	ldh [hCurSelectionItem], a
	ld hl, wDuelTempList + 10
	xor a
.loop_init
	ld [hli], a
	dec b
	jr nz, .loop_init
	ld [hl], $ff ; terminating byte

; display card list to order
	bank1call InitAndDrawCardListScreenLayout
	ldtx hl, ChooseTheOrderOfTheCardsText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
	bank1call Func_5735

.read_input
	bank1call DisplayCardList
	jr c, .undo ; if B is pressed, undo last order selection

; a card was selected, check if it's already been selected
	ldh a, [hCurMenuItem]
	ld e, a
	ld d, $00
	ld hl, wDuelTempList + 10
	add hl, de
	ld a, [hl]
	or a
	jr nz, .read_input ; already has an ordering number

; hasn't been ordered yet, apply to it current ordering number
; and increase it by 1.
	ldh a, [hCurSelectionItem]
	ld [hl], a
	inc a
	ldh [hCurSelectionItem], a

; refresh screen
	push af
	bank1call Func_5744
	pop af

; check if we're done ordering
	ldh a, [hCurSelectionItem]
	ld hl, wNumberOfCardsToOrder
	cp [hl]
	jr c, .read_input ; if still more cards to select, loop back up

; we're done selecting cards
	call EraseCursor
	ldtx hl, IsThisOKText
	call YesOrNoMenuWithText_LeftAligned
	jr c, .clear_list ; "No" was selected, start over
	; selection was confirmed

; now wDuelTempList + 10 will be overwritten with the
; card indices in order of selection.
	ld hl, wDuelTempList + 10
	ld de, wDuelTempList
	ld c, 0
.loop_write_indices
	ld a, [hli]
	cp $ff
	jr z, .done_write_indices
	push hl
	push bc
	ld c, a
	ld b, $00
	ld hl, hTempCardIndex_ff9f
	add hl, bc
	ld a, [de]
	ld [hl], a
	pop bc
	pop hl
	inc de
	inc c
	jr .loop_write_indices

.done_write_indices
	ld b, $00
	ld hl, hTempList
	add hl, bc
	ld [hl], $ff ; terminating byte
	or a
	ret

.undo
; undo last selection and get previous order number
	ld hl, hCurSelectionItem
	ld a, [hl]
	cp 1
	jr z, .read_input ; already at first input, nothing to undo
	dec a
	ld [hl], a
	ld c, a
	ld hl, wDuelTempList + 10
.asm_2f99e
	ld a, [hli]
	cp c
	jr nz, .asm_2f99e
	dec hl
	ld [hl], $00 ; overwrite order number with 0
	bank1call Func_5744
	jr .read_input

Pokedex_OrderDeckCardsEffect:
; place cards in order to the hand.
	ld hl, hTempList
	ld c, 0
.loop_place_hand
	ld a, [hli]
	cp $ff
	jr z, .place_top_deck
	call SearchCardInDeckAndAddToHand
	inc c
	jr .loop_place_hand

.place_top_deck
; go to last card in list and iterate in decreasing order
; placing each card in top of deck.
	dec hl
	dec hl
.loop_place_deck
	ld a, [hld]
	call ReturnCardToDeck
	dec c
	jr nz, .loop_place_deck
	ret
CountHealedPKMN:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld b, a
	ld c, 0
	ld a, DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	; hl = pointer to flags, starting from Arena

	; go through every Pokemon in the Play Area.
.loop_play_area
	ld a, [hli]
	and HEALED_THIS_TURN
	jr z, .next_pkmn
	inc c
.next_pkmn
	dec b
	jr nz, .loop_play_area
	ld a, c
	ret
PumpkinEffect:
	call CheckIfyouhaveanGrassEnergyEffect
	cp 1
	call nc, SleepEffect
	call CheckIfyouhaveanPsychicEnergyEffect
	cp 1
	call nc, BurnEffect
	call CheckIfyouhaveanGrassEnergyEffect
	cp 1
	ret c
	call CheckIfyouhaveanPsychicEnergyEffect
	cp 1
	ret c
	jr BillEffect
SweetImpactEffect:
	call CheckIfyouhaveanFireEnergyEffect
	cp 1
	ret c ; no T attached
	jr BillEffect	
NitroDrawEffect:
	call SetUsedPokemonPowerThisTurn
	call PlayerPickFireEnergyCardToDiscard
	call DiscardSelectedEnergyEffect
	ret c
	call GlowAnimationsEffect
	;falltrough
Draw4Effect:
	ld c, 4
	jr BillEffect.loop_draw	
SuperSpeedEffect:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	cp SUBSTATUS1_SWITCHED_IN
	ret nz
	jr Draw3Effect		
AquaWindEffect:
	call CountHealedPKMN
	cp 1
	ret c
	;fallthrough
Draw3Effect:
	ld c, 3
	jr BillEffect.loop_draw	
AxeKickDrawEffect:
	call CheckIfOpPKMNhasaStatus
	ret z
	jr BillEffect
TradeEffect:
	call PutSelectedCardInDiscardPile
	;fallthrough
BillEffect:
	ld a, 2
	bank1call DisplayDrawNCardsScreen
	ld c, 2
.loop_draw
	call DrawCardFromDeck
	jr c, .done
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call IsPlayerTurn
	jr nc, .skip_display_screen
	push bc
	bank1call DisplayPlayerDrawCardScreen
	pop bc
.skip_display_screen
	dec c
	jr nz, .loop_draw
.done
	ret

Lass2Effect:
; discard cards from hand
	call PutSelectedCardInDiscardPile
	ld a, [hli]
	call RemoveCardFromHand
	call PutCardInDiscardPile
	;fallthrough
LassEffect:
; first discard Lass card that was used
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromHand
	call PutCardInDiscardPile

	ldtx hl, PleaseCheckTheOpponentsHandText
	call DrawWideTextBox_WaitForInput

	call .DisplayCPUHand
	; do for non-Turn Duelist
	call SwapTurn
	call .ShuffleDuelistHandTrainerCardsInDeck
	call SwapTurn
	; do for Turn Duelist
;	fallthrough

.ShuffleDuelistHandTrainerCardsInDeck
	call CreateHandCardList
	call SortCardsInDuelTempListByID
	xor a
	ldh [hCurSelectionItem], a
	ld hl, wDuelTempList

; go through all cards in hand
; and any Trainer card is returned to deck.
.loop_hand
	ld a, [hli]
	ldh [hTempCardIndex_ff98], a
	cp $ff
	jr z, .done
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_TRAINER
	jr nz, .loop_hand
	ldh a, [hTempCardIndex_ff98]
	call RemoveCardFromHand
	call ReturnCardToDeck
	push hl
	ld hl, hCurSelectionItem
	inc [hl]
	pop hl
	jr .loop_hand
.done
; show card list
	ldh a, [hCurSelectionItem]
	or a
	call nz, Func_2c0bd ; only show list if there were any Trainer cards
	ret

.DisplayCPUHand
	call SwapTurn
	call .DisplayOppHand
	jp SwapTurn

.DisplayOppHand
	call CreateHandCardList
	jr c, .no_cards
	bank1call InitAndDrawCardListScreenLayout
	ldtx hl, ChooseTheCardYouWishToExamineText
	ldtx de, DuelistHandText
	bank1call SetCardListHeaderText
	ld a, A_BUTTON | START
	ld [wNoItemSelectionMenuKeys], a
	bank1call DisplayCardList
	ret
.no_cards
	ldtx hl, DuelistHasNoCardsInHandText
	jp DrawWideTextBox_WaitForInput

; return carry if not enough cards in hand for effect
OneCardHandDeckCheck:
	call DeckCheck
	ret c
	;falltrough
OneCardHandCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ldtx hl, NotEnoughCardsInHandText
	cp 1
	ret

TwoCardHandCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ldtx hl, NotEnoughCardsInHandText
	cp 2
	ret

ThreeCardHandCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ldtx hl, NotEnoughCardsInHandText
	cp 3
	ret	
; return carry if no cards in deck
DeckCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ldtx hl, NoCardsLeftInTheDeckText
	cp DECK_SIZE
	ccf
	ret

; return carry if no cards in deck
Opp_DeckCheck:
	call SwapTurn
	call DeckCheck
	jp SwapTurn

PokeBall_PlayerSelection:
	ldtx de, TrainerCardSuccessCheckText
	call Func_2c08a
	ldh [hTempList], a ; store coin result
	ret nc

; create list of all Pokemon cards in deck to search for
	call CreateDeckCardList
	ldtx hl, ChooseBasicOrEvolutionPokemonCardFromDeckText
	ldtx bc, EvolutionCardText
	ld d, SEARCHEFFECT_POKEMON
	farcall LookForCardsInDeck
	jr c, .no_pkmn ; return if Player chose not to check deck

; handle input
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChoosePokemonCardText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
.read_input
	bank1call DisplayCardList
	jr c, .try_exit ; B was pressed, check if Player can cancel operation
	ldh a, [hTempCardIndex_ff98]
	call CheckIfCardIsNotPkmn
	jr nc, .play_sfx ; cant select non-Pokemon card
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempList + 1], a
	or a
	ret

.no_pkmn
	ld a, $ff
	ldh [hTempList + 1], a
	or a
	ret

.play_sfx
	call Func_3794
	jr .read_input

.try_exit
; Player can only exit screen if there are no cards to choose
	ld hl, wDuelTempList
.loop
	ld a, [hli]
	cp $ff
	jr z, .no_pkmn
	call CheckIfCardIsNotPkmn
	jr nc, .loop
	jr .read_input

PokeBall_AddToHandEffect:
	ldh a, [hTempList]
	or a
	ret z ; return if coin toss was tails

	ldh a, [hTempList + 1]
	cp $ff
	jr z, .done ; skip if no Pokemon was chosen

; add Pokemon card to hand and show in screen if
; it wasn't the Player who played the Trainer card.
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call IsPlayerTurn
	jr c, .done
	ldh a, [hTempList + 1]
	ldtx hl, WasPlacedInTheHandText
	bank1call DisplayCardDetailScreen
.done
	jp Func_2c0bd

MindReportEffect:
	call Recycle_DiscardPileCheck
	ret c
	ld de, MEW
	call CountPokemonIDInBothPlayAreas
	jp c, .heads
	ldtx de, SuccessCheckIfHeadsPowerIsSuccessfulText
	call Func_2c08a
	ret nc
	ldh a, [hTempList]
	cp $ff
	ret z ; return if no card was selected
.heads	
	call Scavenge_PlayerSelectTrainerEffect
	call MoveDiscardPileCardToHand	
	call ReturnCardToDeck
	ldtx hl, CardWasChosenText
	bank1call DisplayCardDetailScreen
	ldh a, [hTempList]
	ret

; return carry if no cards in the Discard Pile
Recycle_DiscardPileCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	get_turn_duelist_var
	ldtx hl, ThereAreNoCardsInTheDiscardPileText
	cp 1
	ret

Recycle_PlayerSelection:
	call CreateDiscardPileCardList
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, PleaseSelectCardText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
.read_input
	bank1call DisplayCardList
	jr c, .read_input ; can't cancel with B button

; Discard Pile card was chosen
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempList], a
	ret

Recycle_AddToHandEffect:
	ldtx de, TrainerCardSuccessCheckText
	call Func_2c08a
	jr nc, Recycle_AddToHandEffect.tails
.heads	
	ldh a, [hTempList]
	cp $ff
	ret z ; return if no card was selected
	call MoveDiscardPileCardToHand
	call AddCardToHand
	ldh a, [hTempList]
	ldtx hl, CardWasChosenText
	bank1call DisplayCardDetailScreen
	ret

.tails
	ldh a, [hTempList]
	cp $ff
	ret z ; return if no card was selected
	call MoveDiscardPileCardToHand
	call ReturnCardToDeck
	ldh a, [hTempList]
	ldtx hl, CardWasChosenText
	bank1call DisplayCardDetailScreen
	ret

; return carry if Bench is full or
; if no Basic Pokemon cards in Discard Pile.
Revive_BenchCheck:
	call CheckPlayArea
	ret c
	call CreateBasicPokemonCardListFromDiscardPile
	ldtx hl, ThereAreNoPokemonInDiscardPileText
	ret

Revive_PlayerSelection:
; create Basic Pokemon card list from Discard Pile
	ldtx hl, ChooseBasicPokemonToPlaceOnBenchText
	call DrawWideTextBox_WaitForInput
	call CreateBasicPokemonCardListFromDiscardPile
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu

; display screen to select Pokemon
	call SelectcardfromDiscard

; store selection
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	ret
Revive_PlaceInPlayAreaEffect:
; place selected Pokemon in the Bench
	ldh a, [hTemp_ffa0]
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call PutHandPokemonCardInPlayArea

; set HP to half, rounded up
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	srl a
	bit 0, a
	jr z, .rounded
	add 5 ; round up HP to nearest 10
.rounded
	ld [hl], a
; display card
	ldh a, [hTemp_ffa0]
	ldtx hl, PlacedOnTheBenchText
	bank1call DisplayCardDetailScreen
	ret

; makes list in wDuelTempList with all Basic Pokemon cards
; that are in Turn Duelist's Discard Pile.
; if list turns out empty, return carry.
CreateBasicPokemonCardListFromDiscardPile:
; gets hl to point at end of Discard Pile cards
; and iterates the cards in reverse order.
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	get_turn_duelist_var
	ld b, a
	add DUELVARS_DECK_CARDS
	ld l, a
	ld de, wDuelTempList
	inc b
	jr .next_discard_pile_card

.check_card
	ld a, [hl]
	call CheckIfCardIsNotPkmn
	jr nc, .next_discard_pile_card ; if not Pokemon card, skip
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .next_discard_pile_card ; if not Basic stage, skip

; write this card's index to wDuelTempList
	ld a, [hl]
	ld [de], a
	inc de
.next_discard_pile_card
	dec l
	dec b
	jr nz, .check_card

; done with the loop.
	ld a, $ff ; terminating byte
	ld [de], a
	ld a, [wDuelTempList]
	cp $ff
	jr z, .set_carry
	or a
	ret
.set_carry
	retscf

; return carry if Turn Duelist has no Evolution cards in Play Area
DevolutionSpray_PlayAreaEvolutionCheck:
	call CheckIfTurnDuelistHasEvolvedCards
	ret nc
	ldtx hl, ThereAreNoStage1PokemonText
	retscf
DevolutionSpray_PlayerSelection:
; display textbox
	ldtx hl, ChooseEvolutionCardAndPressAButtonToDevolveText
	call DrawWideTextBox_WaitForInput

; have Player select an Evolution card in Play Area
	ld a, 1
	ldh [hCurSelectionItem], a
	bank1call HasAlivePokemonInPlayArea
.read_input
	bank1call OpenPlayAreaScreenForSelection
	ret c ; exit if B was pressed
	bank1call GetCardOneStageBelow
	jr c, .read_input ; can't select Basic cards

; get pre-evolution card data
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	push hl
	push af
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_STAGE
	ld l, a
	ld a, [hl]
	push hl
	push af
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	ld l, a
	ld a, [hl]
	push hl
	push af
	jr .update_data

.repeat_devolution
; show Play Area screen with static cursor
; so that the Player either presses A to do one more devolution
; or presses B to finish selection.
	bank1call Func_6194
	jr c, .done_selection ; if B pressed, end selection instead
	; do one more devolution
	bank1call GetCardOneStageBelow

.update_data
; overwrite the card data to new devolved stats
	ld a, d
	call UpdateDevolvedCardHPAndStage
	call GetNextPositionInTempList_TrainerEffects
	ld [hl], e
	ld a, d
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Stage]
	or a
	jr nz, .repeat_devolution ; can do one more devolution

.done_selection
	call GetNextPositionInTempList_TrainerEffects
	ld [hl], $ff ; terminating byte

; store this Play Area location in first item of temp list
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempList], a

; update Play Area location display of this Pokemon
	call EmptyScreen
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld hl, wHUDEnergyAndHPBarsX
	ld [hli], a
	ld [hl], $00
	bank1call PrintPlayAreaCardInformationAndLocation
	call EnableLCD
	pop bc
	pop hl

; rewrite all duelvars from before the selection was done
; this is so that if "No" is selected in confirmation menu,
; then the Pokemon isn't devolved and remains unchanged.
	ld [hl], b
	ldtx hl, IsThisOKText
	call YesOrNoMenuWithText
	pop bc
	pop hl

	ld [hl], b
	pop bc
	pop hl

	ld [hl], b
	ret

DevolutionSpray_DevolutionEffect:
; first byte in list is Play Area location chosen
	ld hl, hTempList
	ld a, [hli]
	ldh [hTempPlayAreaLocation_ff9d], a
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	push hl
	push af

; loop through devolutions selected
	ld hl, hTempList + 1
.loop_devolutions
	ld a, [hl]
	cp $ff
	jr z, .check_ko ; list is over
	; devolve card to its stage below
	push hl
	bank1call GetCardOneStageBelow
	ld a, d
	call UpdateDevolvedCardHPAndStage
	call ResetDevolvedCardStatus
	pop hl
	ld a, [hli]
	call PutCardInDiscardPile
	call MoveDiscardPileCardToHand
	call AddCardToHand
	jr .loop_devolutions

.check_ko
	pop af
	ld e, a
	pop hl
	ld d, [hl]
	call PrintDevolvedCardNameAndLevelText
	ldh a, [hTempList]
	call PrintPlayAreaCardKnockedOutIfNoHP
	bank1call Func_6e49
	ret

; return carry if not enough cards in hand to
; discard for Super Energy Retrieval effect
; or if the Discard Pile has no basic Energy cards
SuperEnergyRetrieval_HandEnergyCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ldtx hl, NotEnoughCardsInHandText
	cp 3
	ret c
	call CreateEnergyCardListFromDiscardPile_OnlyBasic
	ldtx hl, ThereAreNoBasicEnergyCardsInDiscardPileText
	ret

SuperEnergyRetrieval_PlayerHandSelection:
	jp HandlePlayerSelection2HandCardsToDiscard

SuperEnergyRetrieval_PlayerDiscardPileSelection:
	ldtx hl, ChooseUpTo4FromDiscardPileText
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromDiscardPile_OnlyBasic

.loop_discard_pile_selection
	bank1call InitAndDrawCardListScreenLayout
	call SelectcardfromDiscard
	jr nc, .store_selected_card
	; B pressed
	ld a, 6
	call AskWhetherToQuitSelectingCards
	jr c, .loop_discard_pile_selection ; player selected to continue
	jr .done

.store_selected_card
	ldh a, [hTempCardIndex_ff98]
	get_turn_duelist_var
	call GetNextPositionInTempList_TrainerEffects
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a ; store selected energy card
	call RemoveCardFromDuelTempList
	jr c, .done
	; this shouldn't happen
	ldh a, [hCurSelectionItem]
	cp 6
	jr c, .loop_discard_pile_selection

.done
; insert terminating byte
	call GetNextPositionInTempList_TrainerEffects
	ld [hl], $ff
	or a
	ret

SuperEnergyRetrieval_DiscardAndAddToHandEffect:
; discard 2 cards selected from the hand
	ld hl, hTemp_ffa0
	ld a, [hli]
	call RemoveCardFromHand
	call PutCardInDiscardPile
	ld a, [hli]
	call RemoveCardFromHand
	call PutCardInDiscardPile

; put selected cards in hand
	ld de, wDuelTempList
.loop
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .done
	call MoveDiscardPileCardToHand
	call AddCardToHand
	jr .loop

.done
; if Player played the card, exit
	call IsPlayerTurn
	ret c
; if not, show card list selected by Opponent
	bank1call Func_4b38
	ret

; outputs in hl the next position
; in hTempList to place a new card,
; and increments hCurSelectionItem.
; identical to GetNextPositionInTempList.
GetNextPositionInTempList_TrainerEffects:
	push de
	ld hl, hCurSelectionItem
	ld a, [hl]
	inc [hl]
	ld e, a
	ld d, $00
	ld hl, hTempList
	add hl, de
	pop de
	ret

; handles screen for Player to select 2 cards from the hand to discard.
; first prints text informing Player to choose cards to discard
; then runs HandlePlayerSelection2HandCards routine.
HandlePlayerSelection2HandCardsToDiscard:
	ldtx hl, Choose2CardsFromHandToDiscardText
	ldtx de, ChooseTheCardToDiscardText
;	fallthrough

; handles screen for Player to select 2 cards from the hand
; to activate some Trainer card effect.
; assumes Trainer card index being used is in [hTempCardIndex_ff9f].
; stores selection of cards in hTempList.
; returns carry if Player cancels operation.
; input:
;	hl = text to print in text box;
;	de = text to print in screen header.
HandlePlayerSelection2HandCards:
	push de
	call DrawWideTextBox_WaitForInput

; remove the Trainer card being used from list
; of cards to select from hand.
	call CreateHandCardList
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromDuelTempList

	xor a
	ldh [hCurSelectionItem], a
	pop hl
.loop
	push hl
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	pop hl
	bank1call SetCardListInfoBoxText
	push hl
	bank1call DisplayCardList
	pop hl
	jr c, .set_carry ; was B pressed?
	push hl
	call GetNextPositionInTempList_TrainerEffects
	ldh a, [hTempCardIndex_ff98]
	ld [hl], a
	call RemoveCardFromDuelTempList
	pop hl
	ldh a, [hCurSelectionItem]
	cp 2
	jr c, .loop ; is selection over?
	or a
	ret
.set_carry
	retscf

BossOrders_PlayerSelection:
	ldtx hl, ChooseAPokemonToSwitchWithActivePokemonText
	call DrawWideTextBox_WaitForInput
	call SwapTurn
	bank1call HasAlivePokemonInBench
	bank1call OpenPlayAreaScreenForSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	jp SwapTurn

DarkerRingEffect:
	call Opp_CheckBench
	ret c
	call BossOrders_PlayerSelection
	jp BossOrders_SwitchEffect

BossOrders_Switch50PercentEffect:
	call CountOppPrizes
	cp 4
	jp c, BossOrders_SwitchEffect
	ldtx de, TrainerCardSuccessCheckText
	call TossCoin_BankB
	ret nc
	;fallthrough

BossOrders_SwitchEffect:
; play whirlwind animation
	ld a, ATK_ANIM_GUST_OF_WIND
	call Func_2fea9

; switch Arena card
	call ClearDamageReductionSubstatus2
	call SwapTurn
	call SwapArenaWithBenchPokemon2
	call FerroCheck	
	xor a
	ld [wDuelDisplayedScreen], a
	jp SwapTurn

SwapArenaWithBenchPokemon2:
	ldh a, [hTemp_ffa0]
	ld e, a
	jp SwapArenaWithBenchPokemon

; input:
;	a = attack animation to play
Func_2fea9:
	ld [wLoadedAttackAnimation], a
	bank1call Func_7415
	lb bc, PLAY_AREA_ARENA, $0
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call WaitAttackAnimation
	ret

; heals amount of damage in register e for card in
; Play Area location in [hTempPlayAreaLocation_ff9d].
; plays healing animation and prints text with card's name.
; input:
;	e = amount of HP to heal
;	[hTempPlayAreaLocation_ff9d] = Play Area location of card to heal
HealPlayAreaCardHP:
	ld b, a
	ld de, BEAUTIFLY
	call CountPokemonIDInPlayArea
	jp z, .nobeauti
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	call GetCardDamageAndMaxHP
	ld e, a
	ld a,b
	cp e
	jp c, .nocap
	ld a, e
	jp .nobeauti
.nocap
	ld a, b
	add 10
.nobeauti	
	ld a, b
	ld e, a
	ld d, $00

; play heal animation
	push de
	bank1call Func_7415
	ld a, ATK_ANIM_HEALING_WIND_PLAY_AREA
	ld [wLoadedAttackAnimation], a
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld b, a
	ld c, $01
	ldh a, [hWhoseTurn]
	ld h, a
	bank1call PlayAttackAnimation
	bank1call WaitAttackAnimation
	pop hl

; print Pokemon card name and damage healed
	push hl
	call LoadTxRam3
	ld hl, $0000
	call LoadTxRam2
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, 18
	call CopyCardNameAndLevel
	ld [hl], $00 ; terminating character on end of the name
	ldtx hl, PokemonHealedDamageText
	call DrawWideTextBox_WaitForInput
	pop de

; heal the target Pokemon
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_HP
	get_turn_duelist_var
	add e
	ld [hl], a
	jp SetHealedThisTurn

; +20 damage per retreat cost of opponent
GrassKnot_DamageBoostEffect:
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	ldh [hTempPlayAreaLocation_ff9d], a
	call GetPlayAreaCardRetreatCost  ; retreat cost in a
	call SwapTurn
	add a  ; x20 per retreat cost
	jp Atimes10AndAddtoDamage

GrassKnot_AIEffect:
	call GrassKnot_DamageBoostEffect
	jp SetDefiniteAIDamage

SkyDropAIEffect:
	call SkyDrop_DamageSubtractionEffect
	jp SetDefiniteAIDamage
SkyDrop_DamageSubtractionEffect:
	call _DamagePerOpponentRetreatCost
	;falltrough
SubstractXfromDamage:
	ld e, a ; Load A before everything
	ld hl, wDamage
	ld a, [hl]
	sub e
	ld [hli], a
	ld a, [hl]
	sbc 0
	ld [hl], a
	rla
	ret nc
	xor a ; cap it to 0 damage
	jp SetDefiniteDamage
Low_AIEffect:
	call Low_DamageBoostEffect
	jp SetDefiniteAIDamage
HeavySlamAIEffect:
	call HeavySlamEffect
	jp SetDefiniteAIDamage
HeavySlamEffect:
	call CompareRetreatCostBetweenActives
	dec a
	sub b
	add a
	call ATimes10
	jp AddToDamage
JawLockEffect:
	call GetOppRetreatCost
	cp 2
	ret c
	call HyperBeam_PlayerSelectEffect
	jp HyperBeam_DiscardEffect

GetOppRetreatCost:
	call SwapTurn
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardRetreatCost
	jp SwapTurn

; +10 damage per retreat cost of opponent
Low_DamageBoostEffect:
	call _DamagePerOpponentRetreatCost
	jp AddToDamage
; return in a 10x damage per Energy in the Opponent's Retreat Cost.
_DamagePerOpponentRetreatCost:
	call GetOppRetreatCost
	jp ATimes10 ; multiplies result by 10
SleepingPoisonEffect:
	call IsAsleep
	jp z, .heads
	ldtx de, SleepPoisonCheckText
	call TossCoin_BankB
	ret nc ; return if tails
.heads
	call PoisonEffect
	call SleepEffect
	ret c
	ld a, ASLEEP | POISONED
	ld [wNoEffectFromWhichStatus], a
	ret
ChatterEffect:
	ldtx de, ConfusedIfHeadscantretreatIfTailsText
	call TossCoin_BankB
	jp c, ConfusionEffect
	jp UnableRetreatEffect
AquaStream_DamageBoostEffect:
	ld c, 0
	ld hl, hTempList
.loop_cards
	ld a, [hli]
	cp $ff
	jr z, .done
	ld a, 20
	add c
	ld c, a
	jr .loop_cards
.done
	ld a, c
	or a
	ret z
	jp AddToDamage

AquaStream_AIEffect:
	call CreateEnergyCardListFromDiscardPile_OnlyBasic
	call CountCardsInDuelTempList
	cp 2
	jr c, .cap
	ld a, 2
.cap
	call Atimes10AndAddtoDamage
	jp SetDefiniteAIDamage	

CreatePokemonCardListFromDiscardPile:
; gets hl to point at end of Discard Pile cards
; and iterates the cards in reverse order.
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	get_turn_duelist_var
	ld b, a
	add DUELVARS_DECK_CARDS
	ld l, a
	ld de, wDuelTempList
	inc b
	ld c, 0
	jr .next_discard_pile_card

.check_card
	ld a, [hl]
	call CheckIfCardIsNotPkmn
	jr nc, .next_discard_pile_card ; if not Pokémon card, skip
; write this card's index to wDuelTempList
	inc c
	ld a, [hl]
	ld [de], a
	inc de
.next_discard_pile_card
	dec l
	dec b
	jr nz, .check_card

; done with the loop.
	ld a, $ff ; terminating byte
	ld [de], a
	ld a, [wDuelTempList]
	cp $ff
	jr z, .set_carry
	or a
	ret
.set_carry
	retscf

; +10 damage per Pokémon in discard pile (up to 5)
LastRespects_DamageBoostEffect:
	call CreatePokemonCardListFromDiscardPile
	ret c  ; return if there are no Pokémon in discard pile
	ld a, c
	cp 5
	jr c, .cap
	ld a, 5
.cap
	jp Atimes10AndAddtoDamage
LastRespects_AIEffect:
	call LastRespects_DamageBoostEffect
	jp SetDefiniteAIDamage
ZCommand_DamageBoostEffect:
	call CreateTrainerCardListFromDiscardPile
	ret c  ; return if there are no Pokémon in discard pile
	ld a, c
  	cp 12
  	jp c, CapDamageEffect 
	jp Atimes10AndAddtoDamage
SatelliteBeam_DamageBoostEffect:
	call SwapTurn
  	call CreateEnergyCardListFromDiscardPile_OnlyBasic
	call SwapTurn
	ret c
	call CountCardsInDuelTempList
	cp 12
  	jp c, CapDamageEffect 
	jp Atimes10AndAddtoDamage
; +10 damage per Pokémon in discard pile (up to 5)
SoulBurner_DamageBoostEffect:
	call SwapTurn
  	call CreatePokemonCardListFromDiscardPile
	call SwapTurn
  	ret c  ; return if there are no Pokémon in discard pile
  	ld a, c
  	cp 10
	jp c, CapDamageEffect 
	call ATimes10
	call SetDefiniteAIDamage
	jp AddToDamage	
CheckIfArenaPKMNhasAStatus:
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	or a
	ret	
CheckIfOpPKMNhasaStatus:
	call SwapTurn
	call CheckIfArenaPKMNhasAStatus
	jp SwapTurn
PunishingEmbersEffect:
	call IsBurned
	ret c ; return if asleep
	ld a, 3
	jp DiscardtopCardsffect
MuddyHammerEffect:
	call Heal10Effect
	call IsPoisoned
	ret c ; falltrough
Discard2Effect:	
	ld a, 2
	jp DiscardtopCardsffect
Discard6Effect:	
	ld a, 6
	jp DiscardtopCardsffect			
DragonPulseEffect:
	call OPcontrolsEvolvedpkmnCheck
	jr z, Discard3cardsfromyourDeck
	ld a, 5
	jp DiscardtopCardsffect
Discard3cardsfromyourDeck:
	call SwapTurn
	ld a, 3
	call DiscardtopCardsffect
	jp SwapTurn
Discard2cardsfromyourDeck:
	call SwapTurn
	ld a, 2
	call DiscardtopCardsffect
	jp SwapTurn	
LightningHaste_OncePerTurnCheck:
  call CheckPokemonPowerCanBeUsed
  ret c  ; cannot be used
  call CreateEnergyCardListFromDiscardPile_OnlyDarkness
  ret c  ; no energy
  ldh a, [hTempPlayAreaLocation_ff9d]
  ldh [hTemp_ffa0], a
  ret
 HeatingUp_OncePerTurnCheck:
  call CheckPokemonPowerCanBeUsed
  ret c  ; cannot be used
  call CreateEnergyCardListFromDiscardPile_OnlyFire
  ret c  ; no energy
  ldh a, [hTempPlayAreaLocation_ff9d]
  ldh [hTemp_ffa0], a
  ret

 ; makes a list in wDuelTempList with the deck indices
; of all Lightning energy cards found in Turn Duelist's Discard Pile.
CreateEnergyCardListFromDiscardPile_OnlyLightning:
  ld c, TYPE_ENERGY_LIGHTNING
  jp CreateEnergyCardListFromDiscardPile_OnlyDarkness.Stuff

CreateEnergyCardListFromDiscardPile_OnlyFire:
  ld c, TYPE_ENERGY_FIRE
  jp CreateEnergyCardListFromDiscardPile_OnlyDarkness.Stuff

CreateEnergyCardListFromDiscardPile_OnlyGrass:
  	ld c, TYPE_ENERGY_GRASS
	jp CreateEnergyCardListFromDiscardPile_OnlyDarkness.Stuff

CreateEnergyCardListFromDiscardPile_OnlyFighting:
  	ld c, TYPE_ENERGY_FIGHTING
	jp CreateEnergyCardListFromDiscardPile_OnlyDarkness.Stuff

CreateEnergyCardListFromDiscardPile_OnlyPsychic:
  	ld c, TYPE_ENERGY_PSYCHIC
	jp CreateEnergyCardListFromDiscardPile_OnlyDarkness.Stuff
CreateEnergyCardListFromDiscardPile_OnlyMetal:
	ld c, TYPE_ENERGY_METAL
	jp CreateEnergyCardListFromDiscardPile_OnlyDarkness.Stuff
CreateEnergyCardListFromDiscardPile_OnlyDarkness:
  ld c, TYPE_ENERGY_DARKNESS
.Stuff  
  ld de, wDuelTempList
  ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
  get_turn_duelist_var
  ld b, a
  add DUELVARS_DECK_CARDS
  ld l, a
  inc b
  jr .next_card

.check_energy
  ld a, [hl]
  call LoadCardDataToBuffer2_FromDeckIndex
  ld a, [wLoadedCard2Type]
  and TYPE_ENERGY
  jr z, .next_card

; if (c == $ff), then we include all energy cards.
; if (c == $00), then we dismiss Double Colorless energy cards found.
  ld a, c
  cp ALL_ENERGY_ALLOWED
  jr z, .copy
  or a
  ld a, [wLoadedCard2Type]
  jr z, .only_basic_allowed
  cp c  ; only type c allowed
  jr z, .copy
  jr .next_card

.only_basic_allowed
  cp TYPE_ENERGY_DOUBLE_COLORLESS
  jr nc, .next_card

.copy
  ld a, [hl]
  ld [de], a
  inc de

.next_card
  dec l
  dec b
  jr nz, .check_energy

; terminating byte on wDuelTempList
  ld a, $ff
  ld [de], a

; check if any energy card was found
; by checking whether the first byte
; in wDuelTempList is $ff.
; if none were found, return carry and set error message.
  ld a, [wDuelTempList]
  cp $ff
  jr z, .set_carry
  or a
  ret

.set_carry
  ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	retscf

LightningHaste_AttachEnergyEffect:
; attach an energy to the Active Pokémon
	farcall use_pokemon_powerEffect
	call GlowAnimationsEffect
  xor a  ; PLAY_AREA_ARENA
  ldh [hTempPlayAreaLocation_ffa1], a
  ; restore [hTempPlayAreaLocation_ff9d] from [hTemp_ffa0]
  ldh a, [hTemp_ffa0]
  ldh [hTempPlayAreaLocation_ff9d], a
; flag Power as being used (requires [hTempPlayAreaLocation_ff9d])
  call SetUsedPokemonPowerThisTurn
; pick Energy from card list
  call CreateEnergyCardListFromDiscardPile_OnlyDarkness.Stuff
; input e: CARD_LOCATION_* constant
  ldh a, [hTempPlayAreaLocation_ffa1]
  or CARD_LOCATION_PLAY_AREA
  ld e, a
; input a: deck index of discarded card to attach
  ld a, [wDuelTempList]
  call Helper_AttachCardFromDiscardPile
  call IsPlayerTurn
  call nc, Helper_GenericShowAttachedEnergyToPokemon
  call Func_2c10b
  ret

.attach
; restore [hTempPlayAreaLocation_ff9d] from [hTemp_ffa0]
  ldh a, [hTemp_ffa0]
  ldh [hTempPlayAreaLocation_ff9d], a
; flag Power as being used (requires [hTempPlayAreaLocation_ff9d])
  call SetUsedPokemonPowerThisTurn
DEF ALL_ENERGY_ALLOWED EQU $ff 

; pick Energy from card list
  call CreateEnergyCardListFromDiscardPile_OnlyDarkness
; input e: CARD_LOCATION_* constant
  ldh a, [hTempPlayAreaLocation_ffa1]
  or CARD_LOCATION_PLAY_AREA
  ld e, a
; input a: deck index of discarded card to attach
  ld a, [wDuelTempList]
  call Helper_AttachCardFromDiscardPile

  call IsPlayerTurn
  jr c, .done
  call Helper_GenericShowAttachedEnergyToPokemon

.done
  bank1call Func_2c10b
; input:
;   a: deck index of discarded card to attach
;   e: CARD_LOCATION_* constant
Helper_AttachCardFromDiscardPile:
  push hl
  call MoveDiscardPileCardToHand
  get_turn_duelist_var
  ld a, e
  ld [hl], a
  pop hl
  ret
  Helper_GenericShowAttachedEnergyToPokemon:
; show detail screen and which Pokemon was chosen to attach Energy
  ldh a, [hTempPlayAreaLocation_ff9d]
  add DUELVARS_ARENA_CARD
.got_play_area_location
  get_turn_duelist_var
  ld c, a  ; deck index of Pokémon card
  call LoadCardDataToBuffer1_FromDeckIndex
  ld hl, wLoadedCard1Name
  ld de, wTxRam2
  ld a, [hli]
  ld [de], a
  inc de
  ld a, [hli]
  ld [de], a
  ld a, c
  ldtx hl, GenericAttachedEnergyToPokemonText
  bank1call DisplayCardDetailScreen
  ret
Put2DamageCounterOnActivePKMN:
 	ld e, PLAY_AREA_ARENA
 	ld d, 20
 	jr Put1DamageCounterOnTarget.hit
; puts 1 damage counter on the target at location in e,
; without counting as attack damage (does not trigger damage reduction, etc.)
; assumes: call to SwapTurn if needed
; inputs:
;   e: PLAY_AREA_* of the target
Put1DamageCounterOnActivePKMN:
	ld e, PLAY_AREA_ARENA
	;falltrough
Put1DamageCounterOnTarget:
  ld d, 10
.hit
  ld a, ATK_ANIM_BENCH_HIT
  ld [wLoadedAttackAnimation], a
  push hl
  push de
  push bc
  ld a, e
  ld [wTempPlayAreaLocation_cceb], a
  or a  ; cp PLAY_AREA_ARENA
  jr nz, .skip_no_damage_or_effect_check
; arena
  ld a, [wNoDamageOrEffect]
  or a
  jr z, .skip_no_damage_or_effect_check
  ld d, 0
.skip_no_damage_or_effect_check
  xor a
  ld [wNoDamageOrEffect], a
  ld e, d
  ld d, 0
  push de
  ld a, [wTempPlayAreaLocation_cceb]
  add DUELVARS_ARENA_CARD
  get_turn_duelist_var
  call GetCardIDFromDeckIndex
  ld a, e
  ld [wTempNonTurnDuelistCardID], a
  pop de
  ld a, [wTempPlayAreaLocation_cceb]
  ld b, a
  ld c, 0
  add DUELVARS_ARENA_CARD_HP
  get_turn_duelist_var
 bank1call Func_7415
  bank1call PlayAttackAnimation_DealAttackDamageSimple
  push af
  bank1call HandleBetweenTurnKnockOuts
  pop af
  or a
  jr z, .skip_knocked_out
  call PrintKnockedOutIfHLZero
  call WaitForWideTextBoxInput
.skip_knocked_out
  pop bc
  pop de
  pop hl
  ret
  
ShinyFeatherEffect:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_DISCARD_PILE
	get_turn_duelist_var
	cp 1
	jr c, .no_cards

	call CreateDiscardPileCardList
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, PleaseSelectCardText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
.read_input
	bank1call DisplayCardList

; Discard Pile card was chosen
	ldh a, [hTempCardIndex_ff98]
	ldh [hTempList], a

; add card to hand and show in screen if
; it wasn't the Player who played the Trainer card.
	call MoveDiscardPileCardToHand
	call AddCardToHand
	ldtx hl, CardWasChosenText
	bank1call DisplayCardDetailScreen
	call IsPlayerTurn
	ret c
	ldh a, [hTempList]
	ldtx hl, CardWasChosenText
	bank1call DisplayCardDetailScreen
	ret

.no_cards
	ldtx hl, ThereAreNoCardsInTheDiscardPileText
	ret
GetNumAttachedFIGHTINGEnergy:
	; ldh a, [hTempPlayAreaLocation_ff9d]
	; ld e, a
	call GetArenaPkmnAttachedEnergiesColor
	ld a, [wAttachedEnergies + FIGHTING]
	ret

BattleblastEffect:
  	call GetNumAttachedFIGHTINGEnergy
  	call Atimes10AndAddtoDamage ; add 10 * a to damage
; set attack damage
	jp SetDefiniteAIDamage	
	
FirstImpresionEffect2:
	call CountKnockedOutPokemon
	ret nc ; return if arena card has non-0 HP
	jp BillEffect
DragonbladeEffect:
	call CountKnockedOutPokemon
	ret nc ; return if arena card has non-0 HP
	jp StiffenEffect

Ultravision_PlayerSelectEffect:
    ld b, 3
    call CreateDeckCardListTopNCards
    call HandlePlayerSelectionAnyCardFromDeckListToHand
    ldh [hTemp_ffa0], a
    ret
AcroBike_PlayerSelectEffect:
    ld b, 2
    call CreateDeckCardListTopNCards
    call HandlePlayerSelectionAnyCardFromDeckListToHand
    ldh [hTemp_ffa0], a
    ret	
CreateDeckCardListTopNCards:
    ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
    get_turn_duelist_var
    cp DECK_SIZE
    jr nc, CreateDeckCardList_EF.no_cards_left_in_deck
    ld a, DECK_SIZE
    sub [hl] ; a = number of cards in deck
    ld c, a  ; c = DECK_SIZE - [DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK]
    cp b
    push bc
    jr nc, .got_number_cards
    ld b, a ; b = DECK_SIZE - [DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK]
.got_number_cards
    call CreateDeckCardList_EF.got_number_cards
    pop bc
    ld a, b
    ret

CreateDeckCardList_EF:
    ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
    get_turn_duelist_var
    cp DECK_SIZE
    jr nc, .no_cards_left_in_deck
    ld a, DECK_SIZE
    sub [hl]
    ld c, a
    ld b, a ; c = b = DECK_SIZE - [DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK]
.got_number_cards
    ld a, [hl]
    add DUELVARS_DECK_CARDS
    ld l, a ; l = DUELVARS_DECK_CARDS + [DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK]
    inc b
    ld de, wDuelTempList
    jr .begin_loop
.next_card
    ld a, [hli]
    ld [de], a
    inc de
.begin_loop
    dec b
    jr nz, .next_card
    ld a, $ff ; $ff-terminated
    ld [de], a
    ld a, c
    or a
    ret
.no_cards_left_in_deck
    ld a, $ff
    ld [wDuelTempList], a
    scf
	jp ShuffleDeck  

HandlePlayerSelectionAnyCardFromDeckListToHand:
    ldtx hl, ChooseCardToPlaceInHandText
    ldtx de, DuelistDeckText
    bank1call DisplayCardList_PrintText
    jr c, .no_cards
    ldh a, [hTempCardIndex_ff98]
    or a
    ret
.no_cards
    ld a, $ff
    ldh [hTempCardIndex_ff98], a
    or a
    ret	

Ultravision_AISelectEffect:
    ld b, 3
    call CreateDeckCardListTopNCards
    ld hl, wDuelTempList
.loop_deck
    ld a, [hli]
    ldh [hTemp_ffa0], a
    cp $ff
    jr z, .anything ; none found
    call LoadCardDataToBuffer2_FromDeckIndex
    ld a, [wLoadedCard2Type]
    cp TYPE_ENERGY
    ret nc
    jr .loop_deck
.anything
    ld a, [wDuelTempList]
    ldh [hTemp_ffa0], a
    ret
AcroBike_AddToHandFromDeckEffect:
	ldh a, [hTemp_ffa0]
    cp $ff
    jp z, Func_2c0bd ;skip if no card was chosen
    call AddDeckCardToHandEffect
	call SwapTurn
	ld a, 1
	call DiscardtopCardsffect
	call SwapTurn
    jp Func_2c0bd
SelectedCard_AddToHandFromDeckEffect:
    ldh a, [hTemp_ffa0]
    cp $ff
    jp z, Func_2c0bd ;skip if no card was chosen
    call AddDeckCardToHandEffect
    jp Func_2c0bd

AddDeckCardToHandEffect:
    call SearchCardInDeckAndAddToHand  ; preserves af, hl, bc, de
    call AddCardToHand  ; preserves af, hl bc, de
    push de
    ld d, a
    call IsPlayerTurn  ; preserves bc, de
    ld a, d
    pop de
    ret c
    ldtx hl, WasPlacedInTheHandText
    bank1call DisplayCardDetailScreen
    ret	       

GetNumAttachedGrassEnergy:
	call GetArenaPkmnAttachedEnergiesColor
	ld a, [wAttachedEnergies + GRASS]
	ret

GetArenaPkmnAttachedEnergiesColor:
	call GetArenaCardAttachedEnergies
	jp HandleEnergyBurn

BugbuzzEffect:
  	call GetNumAttachedGrassEnergy
	call Atimes10AndAddtoDamage ; add 10 * a to damage
; set attack damage
	jp SetDefiniteAIDamage	

Burstinginferno_PlayerSelectEffect:
	ldtx hl, ChooseAndDiscardanyFireEnergyCardsText
	call DrawWideTextBox_WaitForInput

	xor a
	ldh [hCurSelectionItem], a
	call CreateListOfFireEnergyAttachedToArena
	xor a
	bank1call DisplayEnergyDiscardScreen

; show list to Player and for each card selected to discard,
; just increase a counter and store it.
; this will be the output used by Burstinginferno_DiscardEnergyEffect.
	xor a
	ld [wEnergyDiscardMenuDenominator], a
.loop
	ldh a, [hCurSelectionItem]
	ld [wEnergyDiscardMenuNumerator], a
	bank1call HandleEnergyDiscardMenuInput
	jr c, .done
	ld hl, hCurSelectionItem
	inc [hl]
	call RemoveCardFromDuelTempList
	jr c, .done
	bank1call DisplayEnergyDiscardMenu
	jr .loop

.done
; return carry if no cards were discarded
; output the result in hTemp_ffa0
	ldh a, [hCurSelectionItem]
	ldh [hTemp_ffa0], a
	or a
	ret nz
	retscf
Burstinginferno_AISelectEffect:
; AI always chooses 2 cards to discard
	ld a, 2
	ldh [hTempList], a
	ret

Burstinginferno_DiscardEnergyEffect:
	call CreateListOfFireEnergyAttachedToArena
	ldh a, [hTemp_ffa0]
	or a
	ret z ; no cards to discard

	ld c, a
	ld hl, wDuelTempList
.loop_discard
	ld a, [hli]
	call PutCardInDiscardPile
	dec c
	jr nz, .loop_discard
	ret

Burstinginferno_DiscardDeckEffect:
	ldh a, [hTemp_ffa0]
	ld c, a
	ld b, $00
	sub [hl]
	cp c
	jr nc, .start_discard
	; only discard number of cards that are left in deck
	ld c, a

.start_discard
	push bc
	inc c
	jr .check_remaining

.loop
	ld a, 20
	call AddToDamage
.check_remaining
	dec c
	jr nz, .loop
	ret
SprintEffect:
	call SetUsedPokemonPowerThisTurn
	farcall SprintEffect2
	ret
;Does +10 per injured pokemon on your side of the field.
adsEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a
	ld e, PLAY_AREA_ARENA

; go through every Pokemon in the Play Area, add 10 per injured mon.
.loop_play_area
; check its damage
	ld a, e
	ldh [hTempPlayAreaLocation_ff9d], a
	call GetCardDamageAndMaxHP
	or a
	jr z, .next_pkmn ; if no damage, skip Pokemon

; add to damage
	call Add10damageEffect

.next_pkmn
	inc e
	dec d
	jr nz, .loop_play_area
	ret 

asd_AIEffect:
	call adsEffect
	jp SetDefiniteAIDamage

StaticOverloadEffect:
	call SwapTurn
	call adsEffect
	jp SwapTurn	

StaticOverload_AIEffect:
	call StaticOverloadEffect
	jp SetDefiniteAIDamage
DrumBeatingEffect:
	ldtx de, DrumBeatingCheckText
	call TossCoin_BankB
	ret nc
	call IncreaseAttackCostEffect
	jr IncreaseRetreatCostEffect	
EntrapEffect:
	call Opp_CheckBench
	ret c ; has no Bench Pokemon
	call CompareBenchPKMNEffect
	cp b
	call nc, BillEffect
	;fallthrough
IncreaseRetreatCostEffect:
    ld a, SUBSTATUS2_RETREAT_PLUS_1
    jp ApplySubstatus2ToDefendingCard
SteamRollerEffect:
	ldtx de, SteamRollerCheckText
	call TossCoin_BankB
	ret nc ;fallthrough
IncreaseAttackCostEffect:
	ld a, SUBSTATUS2_ATTACK_COST_PLUS_1
	jp ApplySubstatus2ToDefendingCard
UnableRetreatEffect:
    ld a, SUBSTATUS2_UNABLE_RETREAT
    jp ApplySubstatus2ToDefendingCard

DamageincreseretreatcostEffect:
	call IncreaseRetreatCostEffect
	jp Low_DamageBoostEffect
TeraSpark_BenchDamageEffect:
	call NoTarget
	ret z
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld b, a
	ld de, 40
	call DealDamageToPlayAreaPokemon_RegularAnim
	jp SwapTurn

; +10 damage for each card in turn holders hand
TreasureRushName_DamageBoostEffect:
  ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	cp 10
	jp c, CapDamageEffect 
	jp Atimes10AndAddtoDamage
TreasureRushName_AIEffect:
  call TreasureRushName_DamageBoostEffect
  jp SetDefiniteAIDamage
RandomSnipeEffect:
	call SwapTurn
	call PickRandomPlayAreaCard
	ld b, a
	ld de, 10
	call DealDamageToPlayAreaPokemon_RegularAnim
	bank1call HandleBetweenTurnKnockOuts
	jp SwapTurn

DataRetrievalEffect:
	call Shuffle_Hand_Into_Deck
	call Func_2c0bd
	jp Draw_5_Cards
DragonRage_DamageBoostEffect:
    xor a  ; PLAY_AREA_ARENA
    ld e, a
    call GetPlayAreaCardAttachedEnergies
 
; count how many types of Energy there are (colorless does not count)
    ld b, 0
    ld c, NUM_TYPES - 1
    ld hl, wAttachedEnergies
.loop
    ld a, [hli]
    or a
    jr z, .next
    inc b
.next
    dec c
    jr nz, .loop
    ld a, b
    call ATimes10
    jp AddToDamage
 
DragonRage_AIEffect:
    call DragonRage_DamageBoostEffect
    jp SetDefiniteAIDamage
ExtraDamageIfTEnergiesAIEffect:
	call ExtraDamageIfTEnergiesEffect
	jp SetDefiniteAIDamage	
ExtraDamageIfFEnergiesAIEffect:
	call ExtraDamageIfFEnergiesEffect
	jp SetDefiniteAIDamage	

ViseBiteEffect:
	call GetOppRetreatCost
	cp 2
	ret c
	jp BillEffect	

DustyEffect:
	call CheckIfyouhaveanGrassEnergyEffect
	cp 1
	ret c ; no T attached
	ld a, 3
	jp DiscardtopCardsffect
ExtraDamageIfLEnergiesAIEffect:
	call ExtraDamageIfLEnergiesEffect
	jp SetDefiniteAIDamage		
RiotEffect:
	call CheckIfOpPKMNhasaStatus
	ret z
	jp HeadacheEffect
ExtraDamageIfGEnergiesAIEffect:
	call ExtraDamageIfGEnergiesEffect
	jp SetDefiniteAIDamage		

ExtraEffectIfTEnergieesEffect:
	call CheckIfyouhaveanFightingEnergyEffect
	cp 1
	ret c ; no T attached
	ld a, 3
	jp DiscardtopCardsffect

PlayerYesOrNoSelection1:
    farcall PlayerYesOrNoSelection
    ret	

FlareUp_DamageBoostEffect:
  	call CreateEnergyCardListFromDiscardPile
  	ret c  ; return if there are no Pokémon in discard pile
  	ld a, c
  	cp 5
  	jr c, .cap
  	ld a, 5
.cap
	jp Atimes10AndAddtoDamage

FlareUp_AIEffect:
	call FlareUp_DamageBoostEffect
	jp SetDefiniteAIDamage	
LessDamageifDFPDamagedAIEffect:
	call LessDamageifDFPDamagedEffect
	jp SetDefiniteAIDamage	

OpportunistDamagedEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
	jp HeadacheEffect

ResentFulWingsEffect:
	call IsActiveDamaged
	ret z
	jp HeadacheEffect

DredgeUpEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
.discard3
	ld a, 3
	jp DiscardtopCardsffect
RelicSearchEffect:
	call GetOpponentAttachedEnergies
	jp DiscardtopCardsffect
Counterpunch_AIEffect:
	call Counterpunch_DamageBoostEffect
	jp SetDefiniteAIDamage
EntrapDamagedEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
	jp IncreaseRetreatCostEffect
StickandAbsorbEffect:
	call CheckIfyouhaveanGrassEnergyEffect
	cp 4
	ret c ; no T attached
	jp ChikoritaLeechSeedEffect	
PsychicFangsEffect:
	call GetOppWeaknessType
	cp WR_PSYCHIC
	call z, Add30damageEffect		
	jp Sonicboom_UnaffectedByColorEffect
GetOppWeaknessType:
	call SwapTurn
	call GetArenaCardWeakness
	jp SwapTurn
ExtraDamageIfFTEnergiesAIEffect:
	call ExtraDamageIfFTEnergiesEffect
	jp SetDefiniteAIDamage	
LashesEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a
	ld e, PLAY_AREA_BENCH_1

; go through every Pokemon in the Play Area, add 10 per injured mon.
.loop_play_area
; check its damage
	ld a, e
	ldh [hTempPlayAreaLocation_ff9d - 1], a
	call GetPlayAreaCardAttachedEnergies
	or a
	jr z, .next_pkmn ; if no damage, skip Pokemon

; add to damage
	call Add10damageEffect

.next_pkmn
	inc e
	dec d
	jr nz, .loop_play_area
	ret 

PsyShadow_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call CreateDeckCardList
	ld c, TYPE_ENERGY_PSYCHIC
	jr SearchXEnergyCardFromDeckOnlyAndAttachEffect
PoisonReef_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call CreateDeckCardList
	ld c, TYPE_ENERGY_DARKNESS
SearchXEnergyCardFromDeckOnlyAndAttachEffect:
	call KeepOnlyCardTypeInCardList
	call CountCardsInDuelTempList
	cp 1
	jr c, .try_cancel
	call SelectAnEnergyFromListText
	bank1call DisplayCardList
	jr c, .try_cancel
	; Energy card selected
	call SetUsedPokemonPowerThisTurn	
	jp SelectAPKMNinyourfield
.try_cancel
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

; removes cards from wDuelTempList with types other than the type given in c
; input:
;   wDuelTempList: must be built
;   c: TYPE_* constant
KeepOnlyCardTypeInCardList:
  ld hl, wDuelTempList
  ld de, wDuelTempList
.loop
  ld a, [hli]
  ld [de], a
  cp $ff  ; terminating byte
  ret z
  push de
	call GetCardIDFromDeckIndex
	call GetCardType
	pop de
; only advance de if the current card is of the given type
  cp c
  jr nz, .loop
  inc de
  jr .loop

SelectAnEnergyFromListText:
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, Choose1BasicEnergyCardFromDeckText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
	ret

GigaMagnet_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a

; search cards in Deck
	ld b, 4
    call CreateDeckCardListTopNCards
	ldtx hl, Choose1BasicEnergyCardFromDeckText
	ldtx bc, BasicEnergyText
	ld d, SEARCHEFFECT_BASIC_ENERGY
	call SetUsedPokemonPowerThisTurn
	ret c

	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChooseBasicEnergyCardText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
.select_card
	bank1call DisplayCardList
	jr c, .try_cancel
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_ENERGY_DOUBLE_COLORLESS
	jr nc, .select_card ; not a Basic Energy card
	and TYPE_ENERGY
	jr z, .select_card ; not a Basic Energy card
	; Energy card selected
	jp SelectAPKMNinyourfield

.try_cancel
	call Func_2c0bd
	ld a, $ff
	ldh [hTemp_ffa0], a
	ret

PsyShadow_AttachEnergyEffect:
	call NoTarget
	jp z, Func_2c0bd

; add card to hand and attach it to the selected Pokemon
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call AttachEnergyEffect
	ldh a, [hTemp_ffa0]
	ld a, a
	ld de, 20
	call DealDamageToPlayAreaPokemon
	bank1call HandleBetweenTurnKnockOuts
	jp Func_2c0bd	

PowerLariatEffect:
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	ld d, h
	ld e, DUELVARS_ARENA_CARD_STAGE
	ld c, 0
	call CountHowManyEvolvedPkmnOnBench.loop
	jp Atimes10AndAddtoDamage 

PowerLariat_AIEffect:
	call PowerLariatEffect
	jp SetDefiniteAIDamage
EnergyBurst_MultiplierEffect:
	farcall GetEnergyAttachedMultiplierDamage2
	ld hl, wDamage
	ld [hl], e
	inc hl
	ld [hl], d
	call SwapTurn
	farcall GetEnergyAttachedMultiplierDamage2
	ld hl, wDamage
	ld a, e
	add [hl]
	ld [hli], a
	ld a, d
	adc [hl]
	ld [hl], a
	jp SwapTurn

ujkeEffect:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	dec a ; don't count arena card
	jp Atimes10AndAddtoDamage

DrawACard_DamagedEffect:
	call IsActiveDamaged
	ret z
	jp FetchEffect
ExplosiveEvolutionEffect2:
	call Blizzard_BenchDamageEffect.opp_bench
	farcall Pupitar_EvolveEffect
	ret
CurrentActiveCanEvolveThisTurn:
	ld e, PLAY_AREA_ARENA
	ld a, e
	ldh [hTempPlayAreaLocation_ff9d], a
	; falltrough
ItCanEvolveThisTurn:
	ldh a, [hTempPlayAreaLocation_ff9d]
  	add DUELVARS_ARENA_CARD_FLAGS
  	get_turn_duelist_var
	set CAN_EVOLVE_THIS_TURN_F, [hl]
  	ret
KindlingPanicEffect:
	ld a, 1
	jr DiscardtopCardsffect
VolcanicClawEffect:
	call CountOppPrizes
	cp 4
	ret nc
	ld a, 5
	;fallthrough
DiscardtopCardsffect:
	call DiscardtopCardsEffect_NoAnimation
	jp GlowAnimationsEffect
DiscardtopCardsEffect_NoAnimation:
	ld [hTemp_ffa0], a
	ldtx hl, ForWHATText
	call DrawWideTextBox_WaitForInput
	jp Wildfire_DiscardDeckEffect
EruptionEffect2: ; Dicards the top card of each deck and checks for an Energy, for each one that you find adds +30 damage.
	call EruptionEffect
	call SwapTurn
	call EruptionEffect
	jp SwapTurn
FlameBazookaEffect:
	farcall FindMagby
	call c, FlameBazookaEffect2
	call FlameBazookaEffect2
	call FlameBazookaEffect2
	;falltrough
FlameBazookaEffect2: ; Dicards 3 card of your deck and checks for an Energy, for each one that you find adds +30 damage.
	ld a, 1
	call DiscardAndCheckCardOnTop
	cp TYPE_ENERGY
	jr nz, ShowDiscardCardText
	call Add40damageEffect
	jp ShowDiscardCardText
FutureFortuneEffect:
	call Discard1AndCheckCardOnOpponentTopEffect
	cp TYPE_ENERGY
	ret nz
	jp Draw3Effect
FutureDangerEffect:
	call Discard1AndCheckCardOnOpponentTopEffect
	cp TYPE_PKMN
	ret nc
	call CatPunchEffect
	jp ConfusionEffect
FutureAwareEffect:
	call Discard1AndCheckCardOnOpponentTopEffect
	cp TYPE_TRAINER
	jr z, .trainer
	cp TYPE_TOOL
	jr z, .trainer
	cp TYPE_SUPPORTER
	ret nz
.trainer
	jp HardenEffect
GuardClawEffect:
	ld a, 1
	call DiscardAndCheckCardOnTop
	call ShowDiscardCardText
	ld a, [wLoadedCard1Type]
	cp TYPE_PKMN
	ret nc
	jp MinimizeEffect
Discard1AndCheckCardOnOpponentTopEffect:
	call SwapTurn
	ld a, 1
	call DiscardAndCheckCardOnTop
	call ShowDiscardCardText
	call SwapTurn
	ld a, [wLoadedCard1Type]
	ret
EruptionEffect:
	ld a, 1
	call DiscardAndCheckCardOnTop
	cp TYPE_ENERGY
	jr nz, ShowDiscardCardText
	call Add30damageEffect
	jp ShowDiscardCardText
DiscardAndCheckCardOnTop: ; needs ld a
	ldh [hCurSelectionItem], a
	call DrawCardFromDeck
	ret c
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	call RemoveCardFromHand
	call PutCardInDiscardPile
	call LoadCardDataToBuffer1_FromDeckIndex
	ld a, [wLoadedCard1Type]
	ret
ShowDiscardCardText:
	ldtx hl, DiscardedCardText
	ldh a, [hTempCardIndex_ff98]
	bank1call DisplayCardDetailScreen
	ret	
SetDefiniteDamageTo0:	
	ld a, 0
	jp SetDefiniteDamage	
DiscardEachtop2ffect:
	ld a, 2
	call EachTop
	jp Deal10DamageToSelfEffect
EachTop:
	push af
	call DiscardtopCardsffect
	pop af
	call SwapTurn
	call DiscardtopCardsffect
	jp SwapTurn
MountainEaterEffect:
	ld a, 1
	call FerroCheck.discard_a
	jp Heal10Effect
GlowAnimationsEffect:
	ld a, ATK_ANIM_GLOW_EFFECT
	jp Func_2fea9

DarkDestructionEffect:
	call CheckIfyouhaveanDarknessEnergyEffect
	cp 4
	ret c ; no T attached
	;fallthrough
DiscardEachtop3ffect:
	ld a, 3
	ld [hTemp_ffa0], a
	call GlowAnimationsEffect
	call Wildfire_DiscardDeckEffect
	call WaitForWideTextBoxInput
	call SwapTurn
	call Wildfire_DiscardDeckEffect
	jp SwapTurn

GnawOffEffect:
	call ThunderJolt_RecoilEffect
	call IsActiveDamaged
	ret z
	jp FetchEffect

Riptide_PlayerSelectEffect:
	farcall Riptide_PlayerSelectEffect2
	ret
FistOfAntiquitySelectEffect:
	call SwapTurn
	farcall FistOfAntiquity_PlayerSelectEffect2
	jp SwapTurn
SoulDrainSelectEffect:
	call SwapTurn
	farcall SoulDrain_PlayerSelectEffect2
	jp SwapTurn	
SelectedDiscardPileCards_ShuffleIntoDeckEffect:
	farcall SelectedDiscardPileCards_ShuffleIntoDeckEffect2
	ret
SelectedDiscardPileCards_ShuffleIntoOPPDeckEffect:
	call SwapTurn
	farcall SelectedDiscardPileCards_ShuffleIntoDeckEffect2
	jp SwapTurn
CountEachCardReturnedEffect:
	ld c, 0
	ld hl, hTempList
.loop_cards
	ld a, [hli]
	cp $ff
	jr z, .done
	ld a, 1
	add c
	ld c, a
	jr .loop_cards
.done
	ld a, c
	or a
	ret
DragonVortex_DamageBoostEffect:
	call CountEachCardReturnedEffect
	ret z
	jp Atimes10AndAddtoDamage
MetalSoundEffect:
	call OPcontrolsEvolvedpkmnCheck
	ret z
	jp FetchEffect
OPcontrolsEvolvedpkmnCheck:
	ld a, DUELVARS_ARENA_CARD_STAGE
	call GetNonTurnDuelistVariable
	or a
	ret
ScoutEffect:
	call IsPlayerTurn
	jp c, LassEffect.DisplayCPUHand
	ret
CapDamageEffect:
	ld a, 120
	jp SetDefiniteDamage
	
BothPlayersDraw1cardEffect:
	call GlowAnimationsEffect
	ldtx hl, EachPlayerDraw1CardsText
	call DrawWideTextBox_WaitForInput
	call FetchEffect
	jp OppDraws1cardEffect

BothPlayersDraw2cardsEffect:
	call GlowAnimationsEffect
	ldtx hl, EachPlayerDraw2CardsText
	call DrawWideTextBox_WaitForInput
	call BillEffect
	jp OppDraws2cardsEffect

OppDraws1cardEffect:
	call SwapTurn
	ldtx hl, OpDraw1CardFromTheDeckText
	call DrawWideTextBox_WaitForInput
	bank1call DisplayDrawOneCardScreen
	call DrawCardFromDeck
	ret c ; return if deck is empty
	call AddCardToHand
	jp SwapTurn

OppDraws2cardsEffect:
	call SwapTurn
	ldtx hl, OpDraw2CardsFromTheDeckText
	call DrawWideTextBox_WaitForInput
	ld a, 2
	bank1call DisplayDrawNCardsScreen
	ld c, 2
.loop_draw
	call DrawCardFromDeck
	jr c, .done
	ldh [hTempCardIndex_ff98], a
	call AddCardToHand
	dec c
	jr nz, .loop_draw
.done
	jp SwapTurn

CheckIfOpPKMNisFIGHTING:
	call SwapTurn
	call GetArenaCardColor
	call SwapTurn
	cp FIGHTING
	ret

CheckIfActivePKMNisLightning:
	call SwapTurn
	call GetArenaCardColor
	call SwapTurn
	cp LIGHTNING
	ret
CheckIfActivePKMNisMetal:
	call SwapTurn
	call GetArenaCardColor
	call SwapTurn
	cp METAL
	ret
CheckIfActivePKMNisWater:
	call SwapTurn
	call GetArenaCardColor
	call SwapTurn
	cp WATER
	ret	
CheckIfActivePKMNisFire:
	call GetArenaCardColor
	cp FIRE
	ret			
EmberEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz
	call PlayerPickFireEnergyCardToDiscard	
	call DiscardSelectedEnergyEffect
	ret c ; exit if B was pressed
	jr Add10damageEffect
MachPunch_DamageBoostEffect:
	ld hl, 10
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsPlusDamageText
	call TossCoin_BankB
	ret nc ; return if tails
	jr Add10damageEffect
Add10moreIfyourActiveisAnEvolvedPKMNEffect:
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	ret z
	jr Add10damageEffect
Deal10moreifEvolvedEffect:
	call OPcontrolsEvolvedpkmnCheck
	ret z
	jr Add10damageEffect		
HighJumpKickEffect:
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	call nz, Add20damageEffect
	;fallthrough
Thunderpunch_ModifierEffect:
	ldtx de, IfHeadPlus10IfTails10ToYourselfText
	call TossCoin_BankB
	ldh [hTemp_ffa0], a
	ret nc ; return if got tails, falltrough	
Add10damageEffect:
	ld a, 10
	jp AddToDamage
FlamethrowerEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz
	call IsPlayerTurn
	jr nc, .noPlayer
	call PlayerPickFireEnergyCardToDiscard	
.noPlayer	
	call DiscardSelectedEnergyEffect
	ret c ; exit if B was pressed
	jp Add20damageEffect
QuickAttack_DamageBoostEffect:
	ld hl, 20
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsPlusDamageText
	call TossCoin_BankB
	ret nc ; return if tails
	jp Add20damageEffect	
ExtraDamageIfFEnergiesEffect:
	call CheckIfyouhaveanFireEnergyEffect
	cp 1
	ret c ; no T attached
	jp Add20damageEffect
ExtraDamageIfLEnergiesEffect:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + LIGHTNING]
	cp 1
	ret c ; no T attached
	jp Add20damageEffect
AxeKickEffect:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	cp SUBSTATUS1_SWITCHED_IN
	ret nz
	jp Add20damageEffect		
WaterSplashEffect:
	call AskThePlayerYesorNo
	ret nz
	call StarmieRecover_PlayerSelectEffect
	ret c
	call BounceEnergy_BounceEffect
	jr Add20damageEffect			
DamagedOp_DamageBoostEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
	jr Add20damageEffect
LessDamageifDFPDamagedEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
	jr Add20damageEffect	
CycloneEffect:
	call CountHealedPKMN
	cp 1
	jr c, Add20damageEffect
	ret
ExtraDamageIfTEnergiesEffect:
	call CheckIfyouhaveanPsychicEnergyEffect
	cp 1
	ret c ; no T attached
	jr Add20damageEffect	
EnergyRaidEffect:
    call GetOpponentAttachedEnergies
	cp 3
    ret c ; return if both Pokémon have the same amount of attached Energy
    jr Add20damageEffect
ExtraDamageIfGEnergiesEffect:
	call CheckIfyouhaveanGrassEnergyEffect
	cp 1
	ret c ; no T attached
	jr Add20damageEffect	
ExtraDamageIfFTEnergiesEffect:
	call CheckIfyouhaveanFightingEnergyEffect
	cp 1
	ret c ; no T attached
	jr Add20damageEffect		
ExtraDamageIfDEnergiesEffect:
	call CheckIfyouhaveanDarknessEnergyEffect
	cp 1
	ret c ; no T attached
	jr Add20damageEffect	
NinjaTornadoCheck:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	cp SUBSTATUS1_SWITCHED_IN
	ret nz
	call HyperBeam_PlayerSelectEffect
	jp HyperBeam_DiscardEffect	
GutBlowEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	jr Add20damageEffect
IfAsleepPlus20Damage:
	call IsAsleep
	ret c
	jr Add20damageEffect	
HexEffect:
	call CheckIfOpPKMNhasaStatus
	ret z
	jr Add20damageEffect				
SuckerPunchEffect:
	call TheOPPhas5ormoreCardsinhandCheck
	jr nc, Add20damageEffect
	ret	
IceShardEffect:
	call CheckIfitisCOLORLESSEffect
	ret z
	call CheckIfOpPKMNisFIGHTING
	ret c ;falltrough
Add20damageEffect:
	ld a, 20
	jp AddToDamage
MeteorMash_DamageBoostEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsPlusDamageText
	call TossCoin_BankB
	ret nc ; return if tails
	jr Add30damageEffect
VoltTackleEffect1:
	ld de, PIKACHU
	call CountPokemonIDInPlayArea
	ld b, a
	ld de, RAICHU
	call CountPokemonIDInPlayArea
	add b
	cp 3
	jr nc, Add30damageEffect
	ret		
FireBlastEffect:
	ldh a, [hTemp_ffa0] ; = whichever option the AI selected (0 = "Yes", 1 = "No")
	or a
	ret nz
	call PlayerPickFireEnergyCardToDiscard	
	call DiscardSelectedEnergyEffect
	ret c ; exit if B was pressed
	jr Add30damageEffect
TDCommandEffect:
	call CreateTrainerCardListFromDiscardPile
	ret c  ; return if there are no Pokémon in discard pile
	ld a, c
	cp 3
	ret c
	jr Add30damageEffect
AssassinsRoseEffect:
	farcall FindBudew
	ret nc
	jp Heal20Effect
FirstImpresionEffect:
	ld a, DUELVARS_ARENA_CARD_SUBSTATUS1
	get_turn_duelist_var
	cp SUBSTATUS1_SWITCHED_IN
	ret nz
	jr Add30damageEffect		
Counterpunch_DamageBoostEffect:
	call IsActiveDamaged
	ret z
	jr Add30damageEffect		
SharpSickleEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	jr Add30damageEffect
CriticalStrikeEffect:
	call CheckIfOpPKMNhasaStatus
	ret z
	jr Add30damageEffect
PoisonBoostEffect:
	call IsPoisoned
	ret c ; return if asleep
	jr Add30damageEffect
BurnBoostEffect:
	call IsBurned 
	ret c
	jr Add30damageEffect		
SonicBoomEffect:
	call Sonicboom_UnaffectedByColorEffect
	call EqualHandsCheck
	ret nz ; Falltrough
Add30damageEffect:
	ld a, 30
	jp AddToDamage
GreenForceEffect:
	call CheckIfyouhaveanGrassEnergyEffect
	cp 4
	jp nc, FetchEffect	
	call SwapTurn
	call GetArenaCardResistance
	call SwapTurn
	cp WR_GRASS
	ret c
	jr Add40damageEffect
SaltCureEffect:
	call CheckIfitisCOLORLESSEffect
	ret z
	call CheckIfActivePKMNisWater
	jr nc, .MoreDamage
	call CheckIfActivePKMNisMetal
	ret c
.MoreDamage
	jr Add40damageEffect	
SmackDownEffect:
	call GetOppWeaknessType
	cp WR_FIGHTING
	ret c
	jr Add40damageEffect	
XScissorEffect:	
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz  ; Falltrough
Add40damageEffect:
	ld a, 40
	jp AddToDamage
RageFistEffect:	
	call SwapTurn
	call IsConfused
	call SwapTurn
	ret c ;falltrough	
Add50damageEffect:
	ld a, 50
	jp AddToDamage	
CheckIfitisCOLORLESSEffect:
	call SwapTurn
	call GetArenaCardColor
	call SwapTurn
	ldh [hCurSelectionItem], a
	cp COLORLESS
	ret	
TheOPPhas5ormoreCardsinhandCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	cp 5
	ret
EwoEffect:
	farcall	ewo
	ret

CheckIfyouhaveanFightingEnergyEffect:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + FIGHTING]
	ret		

CheckIfyouhaveanGrassEnergyEffect:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + GRASS]
	ret
CheckIfyouhaveanFireEnergyEffect:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + FIRE]
	ret
CheckIfyouhaveanPsychicEnergyEffect:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + PSYCHIC]
	ret
; chooses a card at random from the opponents hand and moves it to the discard pile
; return carry if there are no cards to discard, returns deck index of discarded card in a
Discard1RandomCardFromOpponentsHand:
  call Get1RandomCardFromOpponentsHand
  ret c
  call SwapTurn
  call RemoveCardFromHand
  call PutCardInDiscardPile
  call ReturnCardToDeck
  or a
  jp SwapTurn	

Return1RandomCardFromOpponentsHand:
  call Get1RandomCardFromOpponentsHand
  ret c
  call SwapTurn
  call RemoveCardFromHand
  call ReturnCardToDeck
  or a
  jp SwapTurn	

; chooses a card at random from the opponents hand return carry if there are no cards returns deck index of selected card or $ff in a
Get1RandomCardFromOpponentsHand:
  call UpdateRNGSources
  call SwapTurn
  call CreateHandCardList
  jr c, .get_deck_index  ; no cards in hand
 
; got number of cards in a
  ld hl, wDuelTempList
  cp 1
  jr z, .get_deck_index  ; there is only one card
 
; get random number between 0 and a (exclusive)
  call Random
; get a-th card from hand list
  ld c, a
  ld b, 0
  add hl, bc
.get_deck_index
  ld a, [hl]
  jp SwapTurn  

Discard1RandomCardFromOpponentsHandEffect:
  call Discard1RandomCardFromOpponentsHand
  ret c  ; unable to discard
  ; fallthrough
ShowOpponentDiscardedCardDetails:
; deck index is already in a
; show respective card from the opposing player's deck
  call SwapTurn
  ldtx hl, DiscardedFromHandText
  bank1call DisplayCardDetailScreen
  call SwapTurn
  or a
  ret
ChipOffAfterDamageEffect:
	call CheckIfOpPKMNhasaStatus
	ret z
	jr Return1RandomCardFromOpponentsHandEffect
ChipOffBeforeDamageEffect:
	call SwapTurn
	call IsActiveDamaged
	call SwapTurn
	ret z
	; falltrough
Return1RandomCardFromOpponentsHandEffect:
  call Return1RandomCardFromOpponentsHand
  ret c  ; unable to discard
  ; fallthrough
ShowOpponentReturnedCardDetails:  
  call SwapTurn
  ldtx hl, ReturnedFromHandText
  bank1call DisplayCardDetailScreen
  call Func_2c0bd
  call SwapTurn
  or a
  ret  

DiscardPileGrass_CheckEnergy:
	call CreateEnergyCardListFromDiscardPile_OnlyGrass
	ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	ret  

DiscardPilePsychic_CheckEnergy:
	call CreateEnergyCardListFromDiscardPile_OnlyPsychic
	ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	ret  

DiscardPileDarkness_CheckEnergy:
	call CreateEnergyCardListFromDiscardPile_OnlyDarkness
	ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	ret  

DarknessEnergyDiscardPileSelection2:
	ldtx hl, Choose1DarknessEnergyCardsFromDiscardPileText
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromDiscardPile_OnlyDarkness
	jp PlayerDiscardPileSelection2.SelectCard

FireEnergyDiscardPileSelection2:
	ldtx hl, Choose1FireEnergyCardsFromDiscardPileText
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromDiscardPile_OnlyFire
	jp PlayerDiscardPileSelection2.SelectCard
MetalEnergyDiscardPileSelection2:
	ldtx hl, Choose1FireEnergyCardsFromDiscardPileText
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromDiscardPile_OnlyMetal
	jp PlayerDiscardPileSelection2.SelectCard
EnergizeEffect1:
	farcall FindPichu
	jp c, EnergyAbsorption_PlayerSelectEffect
	;fallthrough
LightningEnergyDiscardPileSelection2:
	ldtx hl, Choose1LightningEnergyCardsFromDiscardPileText
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromDiscardPile_OnlyLightning
	jp PlayerDiscardPileSelection2.SelectCard

FightingEnergyDiscardPileSelection2:
	ldtx hl, Choose1FightingEnergyCardsFromDiscardPileText
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromDiscardPile_OnlyFighting
	jp PlayerDiscardPileSelection2.SelectCard

PsychihcEnergyDiscardPileSelection2:
	ldtx hl, Choose1PsychicEnergyCardsFromDiscardPileText
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromDiscardPile_OnlyPsychic
	jp PlayerDiscardPileSelection2.SelectCard

PlayerDiscardPileSelection2:
	ldtx hl, Choose1GrassEnergyCardsFromDiscardPileText
	call DrawWideTextBox_WaitForInput
	call CreateEnergyCardListFromDiscardPile_OnlyGrass
.SelectCard
	bank1call InitAndDrawCardListScreenLayout
	call SelectcardfromDiscard
	ret c
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	ret	
FireStarterCheck:
	call CheckPokemonPowerCanBeUsed
  	ret c  ; cannot be used
	;fallthrough
DiscardPileFire_CheckEnergy:
	call CreateEnergyCardListFromDiscardPile_OnlyFire
	ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	ret 
DiscardPileLightning_CheckEnergy:
	call CreateEnergyCardListFromDiscardPile_OnlyLightning
	ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	ret  

DiscardPilefighting_CheckEnergy:
	call CreateEnergyCardListFromDiscardPile_OnlyFighting
	ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	ret
DiscardPileMetal_CheckEnergy:
	call CreateEnergyCardListFromDiscardPile_OnlyMetal
	ldtx hl, ThereAreNoEnergyCardsInDiscardPileText
	ret
ElectroChargeSet:
	call SetUsedPokemonPowerThisTurn
	;fallthrough
AttachEnergy_FromDiscardandDealDamageEffect:
	call NoTarget
	ret z
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call SelectAPKMNinyourBench
	ld e, a
	call Put1DamageCounterOnTarget
	call AttachEnergyEffect
	ret
AttachAnEnergytoABenchPKMN:
	call NoTarget
	ret z
	call SelectAPKMNinyourBench
	jp AttachEnergyEffect
NoTarget:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret
EnergizeEffect2:
	farcall FindPichu
	jp c, EnergyAbsorption_AddToHandEffect
	;fallthrough
AttachEnergy_FromDiscardEffect:
	call IsPlayerTurn
	ret nc
	ldh a, [hTemp_ffa0]
	call MoveDiscardPileCardToHand
	call AddCardToHand
	call SelectAPKMNinyourfield
	jp AttachEnergyEffect
	
SelectAPKMNinyourfield:
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	call EmptyScreen
	ldtx hl, ChoosePokemonToAttachEnergyCardText
	call DrawWideTextBox_WaitForInput
	;fallthrough
choose_a_Pokemon_in_Play_Area:
	bank1call HasAlivePokemonInPlayArea
.loop_input
	bank1call OpenPlayAreaScreenForSelection
	jr c, .loop_input
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret

SelectAPKMNinyourBench:
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a
	call EmptyScreen
	ldtx hl, ChoosePokemonToAttachEnergyCardText
	call DrawWideTextBox_WaitForInput

; choose a Pokemon in Play Area to attach card
	bank1call HasAlivePokemonInBench
.loop_input
	bank1call OpenPlayAreaScreenForSelection
	jr c, .loop_input
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTempPlayAreaLocation_ffa1], a
	ret


SelectcardfromDiscard:
	ldtx hl, PleaseSelectCardText
	ldtx de, PlayerDiscardPileText
	bank1call SetCardListHeaderText
	bank1call DisplayCardList
	ret	

PlayerYesNoEffect:
	farcall PlayerYesNoEffect2
	ret
DischargeEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret nz
	call PlayerPickLightningEnergyCardToDiscard	
	call DiscardSelectedEnergyEffect
	ret c ; exit if B was pressed
	jp Blizzard_BenchDamageEffect.opp_bench
EmberB_AISelectEffect:
	call GetDefendingPkmnCurrentHp
	cp 31
	jr nc, .more_than_hp ; base damage can already KO
	jp AiChoosesNo

.more_than_hp
	xor a ; "Yes"
	ldh [hTemp_ffa0], a
	ret
Flamethrower_AISelectEffect:
	call GetDefendingPkmnCurrentHp
	cp 51
	jr nc, EmberB_AISelectEffect.more_than_hp ; base damage can already KO
	jp AiChoosesNo

GetDefendingPkmnCurrentHp:
	ld a,  DUELVARS_ARENA_CARD_HP
	jp GetNonTurnDuelistVariable

AiChoosesNo:
	ld a, 1 ; "No"
	ldh [hTemp_ffa0], a
	ret
CallBack_PlaceInPlayAreaEffect:
	call SwapTurn

	call Revive_PlaceInPlayAreaEffect
	jp SwapTurn
JealousEyesEffect:
	ld de, SUBSTITUTE_DOLL
	call CountPokemonIDInBothPlayAreas
	call c, Deal10DamageToSelfEffect
	jp c, TeraSpark_BenchDamageEffect; return if Muk found in any Play Area
	ld de, BLITZLE
	call CountPokemonIDInBothPlayAreas
	call c, Deal10DamageToSelfEffect
	jp c, TeraSpark_BenchDamageEffect ; return if Muk found in any Play Area
	jp StretchKick_BenchDamageEffect
EqualHandsCheck:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	get_turn_duelist_var
	ld b, a
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	sub b
	ret 
LightningSparkEffect:
	ldtx de, SuccessCheckIfHeadsEffectIsSuccessfulText
	call TossCoin_BankB
	ret nc
	call CountOppPrizes
	cp 4
	jp nc, Linear_BenchDamageEffect
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld b, a
	ld de, 60
	call DealDamageToPlayAreaPokemon_RegularAnim
	jp SwapTurn

CountOppPrizes:
	call SwapTurn
	call CountPrizes
	jp SwapTurn
DragonLauncherEffect:
	call MrFuji_ReturnToDeckEffect
	call StretchKick_PlayerSelectEffect
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld b, a
	ld de, 50
	call DealDamageToPlayAreaPokemon_RegularAnim
	jp SwapTurn
Linear_BenchDamageEffect:
	call SwapTurn
	ldh a, [hTemp_ffa0]
	ld b, a
	ld de, 30
	call DealDamageToPlayAreaPokemon_RegularAnim
	jp SwapTurn
MonkeyBeatdownEffect:
	call ScoutEffect
	call SwapTurn
	call CreateHandCardList
	call SortCardsInDuelTempListByID
	xor a
	ldh [hCurSelectionItem], a
	ld hl, wDuelTempList
	ld c, 0
	
.loop_hand
	ld a, [hl]
	cp $ff
	jr z, PoltergeistEffect.done
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_PKMN
	jr nz, .next
	inc c
.next
	inc hl
	jr .loop_hand
PoltergeistEffect:
	call ScoutEffect
	call SwapTurn
	call CreateHandCardList
	call SortCardsInDuelTempListByID
	xor a
	ldh [hCurSelectionItem], a
	ld hl, wDuelTempList
	ld c, 0
	
.loop_hand
	ld a, [hl]
	cp $ff
	jr z, .done
	call GetCardIDFromDeckIndex
	call GetCardType
	cp TYPE_TRAINER
	jr z, .next
	cp TYPE_TOOL
	jr z, .next
	cp TYPE_SUPPORTER
	jr nz, .next
	inc c
.next
	inc hl
	jr .loop_hand
.done
; c holds number of Volbeat found in Play Area
	ld a, c
	call Atimes10AndAddtoDamage ; adds 2 * 10 * c
	jp SwapTurn

SuperRodSelectEffect:
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromHand
	call PutCardInDiscardPile
	;fallthrough
RodEffect:
	farcall RodEffect2
	ret
FirePaybackAIEffect:
	call FirePaybackEffect
	jp SetExpectedAIDamage
FirePaybackEffect:
	call CompareBenchPKMNEffect
	cp b
	ret c
	sub b
	add a
	jp Atimes10AndAddtoDamage
CompareBenchPKMNEffect:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	dec a
	ld b, a
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	call GetNonTurnDuelistVariable
	dec a
	ret
CheckIfyouhaveanDarknessEnergyEffect:
	call GetArenaCardAttachedEnergies
	ld a, [wAttachedEnergies + DARKNESS]
	ret	

PsyReportEffect:
	call TheOPPhas5ormoreCardsinhandCheck
	jp nc, ImposterProfessorOakEffect
	ret
GetOpponentAttachedEnergies:
	call SwapTurn
    call GetArenaCardAttachedEnergies
	ld a, [wTotalAttachedEnergies]
    jp SwapTurn
CheckIfDefendingPKMNhasaPKMNPower:	
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Atk1Category]
	cp POKEMON_POWER
	jp SwapTurn

GatherEnergyEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	call EnergyBoost_PlayerSelectEffect
	jp EnergyBoost_AttachEnergyEffect

VoidTentaclesEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	jp VenomPowder_PoisonConfusion50PercentEffect.heads

ZzzapEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	jp Blizzard_BenchDamageEffect.opp_bench
ItchyPollenEffect:
	call CheckIfDefendingPKMNhasaPKMNPower
	ret nz
	jp HeadacheEffect
SUBSTITUTE_DOLL_PlayerSelection:
	farcall SUBSTITUTE_DOLL_PlayerSelectEffect
	ret
CircleCircuitEffect:
	call CheckIfyouhave3orMoreLightningPKMNinBench
	call SetDamageToATimes20
	jp AddToDamage
TripleKick_MultiplierEffect:
	ld hl, 30
	call LoadTxRam3
	ldtx de, DamageCheckIfHeadsXDamageText
	ld a, 3
	call TossCoinATimes_BankB
	ld e, a
	add a
	add e
	call ATimes10
	jp SetDefiniteDamage	

TrippleKickEffect:
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	jp nz, BillEffect
	ret

SpecialPunchEffect:
	call Sonicboom_UnaffectedByColorEffect
	ld a, DUELVARS_ARENA_CARD_STAGE
	get_turn_duelist_var
	or a
	ld de, 20
	jp nz, ApplyAndAnimateHPRecovery
	ret

ShareLootEffect:
	ld a, 3
	jp DrawChainEffect.draw

DrawChainEffect:
	call CheckIfyouhave3orMoreLightningPKMNinBench
.draw	
	ldtx de, DrawaCardforeachHeadsText
	call TossCoinATimes_BankB
	ret z
	ld c, a
	jp GamblerEffect.draw_cards
TotalRetreatCost_10xDamageEffect:
	farcall TotalRetreatCost_10xDamageEffect2
	call ATimes10
    jp AddToDamage
; sets attack damage to 10x the total amount of Energy attached to all Pokémon in both play areas.
; preserves b
AllEnergyInBothPlayAreas_10xDamageEffect:
	ld c, 0  ; reset the Energy counter
	call SwapTurn
	call CountAllEnergyInTurnHolderPlayArea
	call SwapTurn
	call CountAllEnergyInTurnHolderPlayArea
	call ATimes10	       ; convert the Energy counter into a damage value by multiplying it by 10
   	jp SetDefiniteDamage   ; and then store that damage value in various wram locations
TotalDarkEnergy_10xDamageEffect:
	ld c, 0  ; reset the Energy counter
	call GetAllDarkEnergies
	call ATimes10	       ; convert the Energy counter into a damage value by multiplying it by 10
   	jp AddToDamage  ; and then store that damage value in various wram locations

GetAllDarkEnergies:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a  ; store the number of Pokémon in the turn holder's play area in the d register (this will let us know when we are done counting)
	ld e, PLAY_AREA_ARENA
.loop_play_area
	call GetPlayAreaCardAttachedEnergies
	ld a, [wAttachedEnergies + DARKNESS]
	jp CountAllEnergyInTurnHolderPlayArea.add_c
; assumes the c register was set to 0 prior to this function being called.
; otherwise, it adds the amount of Energy found in the turn holder's play area to the value currently stored in c.
; preserves b
; output:
;	c += total amount of Energy attached to all of the turn holder's Pokémon
;	a = c
CountAllEnergyInTurnHolderPlayArea:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a  ; store the number of Pokémon in the turn holder's play area in the d register (this will let us know when we are done counting)
	ld e, PLAY_AREA_ARENA  ; store the first play area location to check in the e register
.loop_play_area
	call GetPlayAreaCardAttachedEnergies
	; a = [wTotalAttachedEnergies], or the total amount of Energy attached to the Pokémon in the location from e
.add_c
	add c                  ; add the Energy we just found to our counter in the c register
  	ld c, a                ; and then update the counter
	inc e                  ; move on to the next play area location
	dec d                  ; decrease the number of Pokémon that we need to check by 1
	jr nz, .loop_play_area ; only exit the loop if d = 0 (i.e. there are no more Pokémon to check), otherwise start over with the next Pokémon
	ret
DerisiveRoastingEffect:
	call CountNumberOfStatusOnDefendingPKMN
	add a
	jp Atimes10AndAddtoDamage
DerisiveRoasting_AIEffect:
	call DerisiveRoastingEffect
	jp SetDefiniteAIDamage
CountNumberOfStatusOnDefendingPKMN:
	ld a, DUELVARS_ARENA_CARD_STATUS
    call GetNonTurnDuelistVariable
    or a
    ret z ; no status

    and CNF_SLP_PRZ
    ld a, 0
    jr z, .got_starting_damage
    inc a
.got_starting_damage
    bit POISONED_F, [hl]
    jr z, .not_poisoned
    inc a
.not_poisoned
    bit BURNED_F, [hl]
    jr z, .not_burned
    inc a
.not_burned
	ret
SandCrushEffect:
	call SwapTurn
	call CountDamagedPKMN
	call SwapTurn
	ld [hTemp_ffa0], a
	call GlowAnimationsEffect
	jp Wildfire_DiscardDeckEffect
CountDamagedPKMN:
	ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
	get_turn_duelist_var
	ld d, a
	ld e, PLAY_AREA_ARENA
	ld b, 0 ; register each on B

; check every PKMN
.loop_play_area
	ld a, e
	ldh [hTempPlayAreaLocation_ff9d], a
	call GetCardDamageAndMaxHP
	or a
	jr z, .next_pkmn

	inc b
.next_pkmn
	inc e
	dec d
	jr nz, .loop_play_area
	ld a, b ;Load the count on a
	ret
IsActiveOppDamaged:
	call SwapTurn
	call GetArenaCardDamageAndMaxHP
	call SwapTurn
	or a
	ret
IsActiveDamaged:
	call GetArenaCardDamageAndMaxHP
	or a
	ret

MoonBlastEffect:
	call IsActiveDamaged
	ret z
	ld de, 10
	call ApplyAndAnimateHPRecovery
	jp SnivelEffect
FlockPeckEffect:
	ld de, MURKROW
	call CountPokemonIDInPlayArea
	cp 2
	call nc, FetchEffect	
	ld de, HONCHKROW
	call CountPokemonIDInPlayArea
	jp c, FetchEffect	
	ret
BlackwingVengeance_DamageBoostEffect:
	ld de, MURKROW
	call CountPokemonIDInPlayArea
	call ATimes10
	add a
	jp AddToDamage
TailRevenge_DamageBoostEffect:
	farcall CreateMagikarpCardListFromDiscardPile
	ret c  ; return if there are no Pokémon in discard pile
	ret z
	ld a, c
	add a
	jp Atimes10AndAddtoDamage	
SpiritBreakEffect:
	call GetOppRetreatCost
	cp 3
	ret c
	call HyperBeam_PlayerSelectEffect
	jp HyperBeam_DiscardEffect
; // Poke-Power Effects	
jkEffect:
	call SetUsedPokemonPowerThisTurn
	call GlowAnimationsEffect	
	call IncreaseRetreatCostEffect
	call GetOppRetreatCost
	cp 3
	ret c
	jp FetchEffect
DriveOff_BenchEffect:
	ldh a, [hTemp_ffa0]
	or a
	ret z
	;fallthrough
LureAbility_SwitchDefendingPokemon:
    ldh a, [hTempPlayAreaLocation_ffa1]
    ldh [hTempPlayAreaLocation_ff9d], a
    call SetUsedPokemonPowerThisTurn
    jp VictreebelLure_SwitchDefendingPokemon	
Pokepower_AddToHandEffect:
	call NoTarget
	jr z, .done
; add to hand
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	call IsPlayerTurn
	jr c, .done ; done if Player played card
; display card in screen
	ldh a, [hTemp_ffa0]
	ldtx hl, WasPlacedInTheHandText
	bank1call DisplayCardDetailScreen
.done
	call SetUsedPokemonPowerThisTurn
	jp Func_2c0bd
NightSyndicateEffect:
	call SetUsedPokemonPowerThisTurn
	farcall DarknessCallForFamily_PlayerSelectEffect2
	ret
MatterExchange_PlayerSelectEffect:
	call CreateHandCardList
	bank1call InitAndDrawCardListScreenLayout
	bank1call DisplayCardList
	ret c ; operation cancelled
	ldh [hTempPlayAreaLocation_ffa1], a
	ret
MatterExchange_DiscardAndDrawEffect:
	call SetUsedPokemonPowerThisTurn
	; discard chosen card
	ldh a, [hTempPlayAreaLocation_ffa1]
	call RemoveCardFromHand
	call PutCardInDiscardPile
	; draw one card from deck
	jp FetchEffect
FlareCommand_AssertPokemonInBench:
	ldh a, [hTempPlayAreaLocation_ffa1]
    ldh [hTempPlayAreaLocation_ff9d], a
    call SetUsedPokemonPowerThisTurn
	call VictreebelLure_SwitchDefendingPokemon
	jp GlowAnimationsEffect
FlareCommand2:
	call PlayerPickFireEnergyCardToDiscard
	ret z
	call DiscardSelectedEnergyEffect
	;falltrough	
LureAbility_AssertPokemonInBench:
    call VictreebelLure_AssertPokemonInBench
    ret c
    ldh a, [hTempPlayAreaLocation_ff9d]
    ldh [hTempPlayAreaLocation_ffa1], a
	jr CheckPokemonPowerCanBeUsed
PoisonReefCheck:
	call IsPoisoned
	ret c ; return if asleep
	jr Sprint_Check
AbilityPKMNIsYourActivePKMN:
	call CheckTriggeringPokemonIsActive
	ret c
	jr Sprint_Check
SprintHandCheck:
	call OneCardHandCheck
	ret c
	; Falltrough
Sprint_Check:
	call DeckCheck
	ret c
; Falltrough
; returns carry if the Pokémon Power has already been used in this turn.
; inputs:
;   [hTempPlayAreaLocation_ff9d]: PLAY_AREA_* of the Pokémon using the Power
CheckPokemonPowerCanBeUsed:
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and USED_PKMN_POWER_THIS_TURN
	jr nz, .already_used
	ldh a, [hTempPlayAreaLocation_ff9d]
	jp CheckCannotUseDueToStatus
.already_used
	ldtx hl, OnlyOncePerTurnText
	jr SetCarryEF
SolarPower_CheckUse:
	call Peek_OncePerTurnCheck
; return carry if none of the Arena cards have status conditions
	call CheckIfArenaPKMNhasAStatus
	jr nz, .has_status
	ld a, DUELVARS_ARENA_CARD_STATUS
	call GetNonTurnDuelistVariable
	or a
	jr z, .no_status
.has_status
	or a
	ret
.no_status
	ldtx hl, NotAffectedByPoisonSleepParalysisOrConfusionText
	jr SetCarryEF	
; returns carry if Pkmn Power can't be used.
Peek_OncePerTurnCheck:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	and USED_PKMN_POWER_THIS_TURN
	jr nz, .already_used
	ldh a, [hTempPlayAreaLocation_ff9d]
	jp CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
.already_used
	ldtx hl, OnlyOncePerTurnText
	;fallthrough
SetCarryEF:
	retscf
EvolutionSearch_PlayerSelectionPokepower:
	farcall FindEvolution
	jr SetUsedPokemonPowerThisTurn
CheckBasicEnergyInHand:
	call CreateHandCardList 
    ld hl, wDuelTempList    ; Opens hand to check cards in hand
.loop
    ld a, [hli]
   	cp $ff
    jr z, .none_found    ; If no cards in hand, skip and return.
    call GetCardTypeFromDeckIndex_SaveDE    ; Othwerwise, get card type
    bit TYPE_ENERGY_F, a       ; Check if the first card in your hand is an energy
   	jr z, .loop ; skip if not an Energy card      ; skip if not
    cp TYPE_ENERGY + NUM_COLORED_TYPES     ; Check if it's a colored energy
    jr nc, .loop          ; skip if it provides Colorless Energy (i.e. not Basic)
    or a
    ret       ; if successful, return and do the rest of the code. 
.none_found
    ldtx hl, NoHandEnergyText
    scf
    ret	
WaterCallEffect:
	cp TYPE_ENERGY_WATER
	ret z
	jr MagnetPulseEffect.attach
MagnetPulseEffect:
	call SwapTurn
	call CheckIfitisCOLORLESSEffect
	call SwapTurn
	ret z
	call CheckIfActivePKMNisLightning
	ret c
.attach	
	ld hl, hTempList
	ld a, [hli]
	call SelectAPKMNinyourfield
	call AttachEnergyEffect
	; falltrough
SetUsedPokemonPowerThisTurn:
	ldh a, [hTempPlayAreaLocation_ff9d]
	add DUELVARS_ARENA_CARD_FLAGS
	get_turn_duelist_var
	set USED_PKMN_POWER_THIS_TURN_F, [hl]
	ret	
IsActiveOppDamagedAndConversion1_WraknessCheck:
	call IsActiveOppDamaged
	ret c
; return carry if Defending card has no weakness
Conversion1_WeaknessCheck:
	call SwapTurn
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer2_FromDeckIndex
	call SwapTurn
	ld a, [wLoadedCard2Weakness]
	or a
	ret nz
	ldtx hl, NoWeaknessText
	retscf
BubbleDropEffect:
	call AskThePlayerYesorNo
	ret nz
	call StarmieRecover_PlayerSelectEffect
	ret c
	call BounceEnergy_BounceEffect
	call GetOppWeaknessType
	cp WR_WATER
	ret z
	ld a, 3
	ldh [hTemp_ffa0], a
	jr ChangeWeaknessEffect
HadronEngineEffect:
	call SetUsedPokemonPowerThisTurn
	call GetOppWeaknessType
	cp WR_LIGHTNING
	ret z
	ld a, 2
	ldh [hTemp_ffa0], a
	jr ChangeWeaknessEffect
OrichalcumPulseEffect:
	call SetUsedPokemonPowerThisTurn
	call GetOppWeaknessType
	cp WR_FIGHTING
	ret z
	ld a, 4
	ldh [hTemp_ffa0], a
	jr ChangeWeaknessEffect
HalloweenEffect:
	call SetUsedPokemonPowerThisTurn
	call GetOppWeaknessType
	cp WR_PSYCHIC
	ret z
	ld a, 5
	ldh [hTemp_ffa0], a
	;falltrough
ChangeWeaknessEffect:
	call HandleNoDamageOrEffect
	ret c ; is unaffected

; apply changed weakness
	ld a, DUELVARS_ARENA_CARD_CHANGED_WEAKNESS
	call GetNonTurnDuelistVariable
	ldh a, [hTemp_ffa0]
	call TranslateColorToWR
	ld [hl], a
	ld l, DUELVARS_ARENA_CARD_LAST_TURN_CHANGE_WEAK
	ld [hl], a

; print text box
	call SwapTurn
	ldtx hl, ChangedTheWeaknessOfPokemonToColorText
	call PrintArenaCardNameAndColorText
	call SwapTurn

; apply substatus
	ld a, SUBSTATUS2_CONVERSION2
	jp ApplySubstatus2ToDefendingCard	

PrintArenaCardNameAndColorText:
	push hl
	ld a, DUELVARS_ARENA_CARD
	get_turn_duelist_var
	call LoadCardDataToBuffer1_FromDeckIndex
	ldh a, [hTemp_ffa0]
	farcall LoadCardNameAndInputColor
	pop hl
	jp DrawWideTextBox_PrintText
; lists all Fire energies on card in [hTempPlayAreaLocation_ff9d]
; returns list sorted by ID in wDuelTempList,
; and carry set if list is empty
GetListOfFireEnergiesFromPlayAreaCard:
	ldh a, [hTempPlayAreaLocation_ff9d]
	add CARD_LOCATION_ARENA
	ld [wce07], a
	ld a, TYPE_ENERGY_FIRE
	; falltrough
CreateListOfEnergyAttachedToPlayAreaCard:
	ld b, a
	ld c, 0
	ld de, wDuelTempList
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
.loop
	ld a, [hl]
	push hl
	ld hl, wce07
	cp [hl]
	pop hl
	jr nz, .next
	push de
	ld a, l
	call GetCardIDFromDeckIndex
	call GetCardType
	pop de
	cp b
	jr nz, .next ; is same as input type?
; add card
	ld a, l
	ld [de], a
	inc de
	inc c
.next
	inc l
	ld a, l
	cp DECK_SIZE
	jr c, .loop
	ld a, $ff
	ld [de], a
	ld a, c
	push af
	bank1call SortCardsInDuelTempListByID
	pop af
	or a
	ret nz
	; has no cards
	retscf
EnergySwitch_PlayerSelection:
	ldtx hl, ChoosePokemonToRemoveEnergyFromText
	call DrawWideTextBox_WaitForInput
	farcall HandlePokemonAndBasicEnergySelectionScreen
	ret c  ; gave up on using the card
.Selected
; choose a Pokemon in Play Area to attach card
	call EmptyScreen
	ldtx hl, ChoosePokemonToAttachEnergyCardText
	call DrawWideTextBox_WaitForInput
.loop_input
	call HandlePlayerSelectionPokemonInPlayArea
; cannot choose the same Pokémon
	ld e, a
	ldh a, [hTemp_ffa0]
	cp e
	jr nz, .got_pkmn
	call Func_3794
	jr .loop_input
.got_pkmn
; target location is already in [hTempPlayAreaLocation_ff9d]
; move energy to [hTempList]
	ldh a, [hTempPlayAreaLocation_ffa1]
	ldh [hTempList], a
	ld a, $ff
	ldh [hTempList + 1], a
	or a
	ret
ExpShareSelectEffect:
; choose a Pokemon in Play Area to attach card
	call EmptyScreen
	ldtx hl, ChoosePokemonToAttachEnergyCardText
	call DrawWideTextBox_WaitForInput
.loop_input
	bank1call OpenPlayAreaScreenForSelection
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	call CheckPokemonHasNoToolsAttached
	jr nc, .loop_input
; cannot choose the same Pokémon
	ld e, a
	ldh a, [hTemp_ffa0]
	cp e
	jr nz, EnergySwitch_PlayerSelection.got_pkmn
	call Func_3794
	jr .loop_input
MagneticLines_PlayerSelectEffect:
	ld a, $ff
	ldh [hTemp_ffa0], a
	call Opp_CheckBench
	ret c ; no bench
	call SwapTurn
	xor a
	call CreateArenaOrBenchEnergyCardList
	call SwapTurn
	ret c ; no energy cards

	; select an energy card
	call SwapTurn
	xor a ; PLAY_AREA_ARENA
	ldtx de, ChooseAnEnergyCardText
	bank1call DisplayEnergyDiscardMenu
.select_energy
	bank1call HandleEnergyDiscardMenuInput
	jr c, .select_energy
	ldh a, [hTempCardIndex_ff98]
	ldh [hTemp_ffa0], a

	; select a Bench Pokémon to give it to
	bank1call HasAlivePokemonInBench
.select_bench_pkmn
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select_bench_pkmn
	ldh [hTempPlayAreaLocation_ffa1], a
	call SwapTurn
	ret

MagneticLines_TransferEnergyEffect:
	ldh a, [hTemp_ffa0]
	cp $ff
	ret z ; no card to transfer
	call HandleNoDamageOrEffect
	ret c ; no effect
	call SwapTurn
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	bank1call HandleNShieldAndTransparency
	jr c, .done

	; add to hand then attach it to Bench card
	ldh a, [hTemp_ffa0]
	call AddCardToHand
	call PutHandCardInPlayArea
	call IsPlayerTurn
	jr c, .done

	; show it to the player
	ldh a, [hTempPlayAreaLocation_ffa1]
	call Func_2c10b

.done
	call SwapTurn
	; interestingly we consider this as discarding energy
	; for purposes of Mirror Move
	ld a, DUELVARS_ARENA_CARD_LAST_TURN_EFFECT
	call GetNonTurnDuelistVariable
	ld [hl], LAST_TURN_EFFECT_DISCARD_ENERGY
	ret
ShiftGear_CheckPlayArea:
	ldh a, [hTempPlayAreaLocation_ff9d]
	ldh [hTemp_ffa0], a
	ldh a, [hTempPlayAreaLocation_ff9d]
	call CheckCannotUseDueToStatus_OnlyToxicGasIfANon0
	ret c ; cannot use Pkmn Power

; search in Play Area for at least 1 Metal Energy type
	ld a, DUELVARS_CARD_LOCATIONS
	get_turn_duelist_var
	ld b, TYPE_ENERGY_METAL
	call SearchPlayAreaForXEnergy
	ret nc
; none found
	ldtx hl, NoMetalEnergyText
	retscf
ShiftGear_TransferEffect:
	call TransferInitialEffect
	.draw_play_area
	bank1call PrintPlayAreaCardList_EnableLCD
	push af
	ldh a, [hCurSelectionItem]
	ld hl, PlayAreaSelectionMenuParameters
	call InitializeMenuParameters
	pop af
	ld [wNumMenuItems], a
.loop_input_take ; handle the action of taking a Metal Energy card
	call DoFrame
	call HandleMenuInput
	jr nc, .loop_input_take
	cp -1 ; b press?
	ret z

; a press
	ldh [hAIPkmnPowerEffectParam], a
	ldh [hCurSelectionItem], a
	farcall CheckIfCardHasMetalEnergyAttached
	jr c, .play_sfx ; no Metal attached
	call TransferTakeEnergyEffect
	; draw Metal symbol near cursor
	ldh a, [hAIPkmnPowerEffectParam]
	ld b, SYM_METAL
	call DrawSymbolOnPlayAreaCursor

; handle the action of placing the Energy card
	call MovingAnEnergyCardEffect
	jp .draw_play_area

.play_sfx
	call Func_3794
	jr .loop_input_take
KingsBladeEffect:
	call CountPrizesTaken
	jp Atimes10AndAddtoDamage
ShadowSneakEffect:
	call CountPrizesTaken
	cp 1
	ret c
	jp Add20damageEffect
Phantom_Illusion_EvolveEffect2:
	farcall Phantom_Illusion_EvolveEffect
	ret
GreatBall_PlayerSelectEffect:
	ld c, 7
	ld a, DUELVARS_NUMBER_OF_CARDS_NOT_IN_DECK
	get_turn_duelist_var
	ld a, DECK_SIZE
	sub [hl]
	; a = number of cards in deck
	cp c
	jr nc, .got_num_cards
	; less than 7 cards, load c with num of card in deck
	ld c, a

.got_num_cards
	; create list at wDuelTempList
	; with top c cards
	ld de, wDuelTempList
	ld a, [hl]
	add DUELVARS_DECK_CARDS
	ld l, a
.loop_create_list
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop_create_list
	ld a, $ff ; terminating byte
	ld [de], a

	; show selection screen
	bank1call InitAndDrawCardListScreenLayout_WithSelectCheckMenu
	ldtx hl, ChoosePokemonCardText
	ldtx de, DuelistDeckText
	bank1call SetCardListHeaderText
.loop_selection
	bank1call DisplayCardList
	jr c, .try_exit
	ldh [hTemp_ffa0], a
	call CheckIfCardIsNotPkmn
	jr nc, .loop_selection ; not a Pkmn
.done
	or a
	ret

.try_exit
	; only exit if player cannot choose a Pokémon card
	; will exit with $ff in hTemp_ffa0, in case there are no valid targets
	ld hl, wDuelTempList
.loop_check
	ld a, [hli]
	ldh [hTemp_ffa0], a
	cp $ff
	jr z, .done
	call CheckIfCardIsNotPkmn
	jr c, .loop_selection
	jr .loop_check
; returns carry if card index given in a
; is not a Pokémon card
CheckIfCardIsNotPkmn:
	call LoadCardDataToBuffer2_FromDeckIndex
	ld a, [wLoadedCard2Type]
	cp TYPE_ENERGY
	; carry set if is not Pkmn
	ret
PremierBall_PlayerSelectEffect:
	call FinishQueuedAnimations
	ld a, 5
	call Random 
	farcall GetFirstSetPrizeCard
	ldh [hTempPlayAreaLocation_ffa1], a
.switch_cards
	ldh a, [hTempPlayAreaLocation_ffa1]
	and $0f
	add DUELVARS_PRIZE_CARDS
	get_turn_duelist_var
	ldh [hTempCardIndex_ff98], a
	ldh a, [hTempCardIndex_ff9f]
	call RemoveCardFromHand
	ld [hl], a
	ld l, a
	ld [hl], CARD_LOCATION_PRIZE
	ldh a, [hTempCardIndex_ff98]
	call AddCardToHand
	ldtx hl, WasPlacedInTheHandText
	bank1call DisplayCardDetailScreen
	ldh a, [hTempCardIndex_ff9f]
	ldtx hl, WasPlacedInThePrizesText
	bank1call DisplayCardDetailScreen
	ret 
BlockinEffect:
	ld a, DUELVARS_ARENA_CARD_STATUS
	get_turn_duelist_var
	and CNF_SLP_PRZ
	cp ASLEEP
	call nc, Heal20Effect
	ret
EnergyBomb_PlayerSelectEffect:
	call Teleport_CheckBench
	ret c
.player_selection	
	call CreateEnergyCardListFromActive
.select_energy
	bank1call DisplayCardList
	jr c, .no_energies
	ldh [hTemp_ffa0], a
	bank1call HasAlivePokemonInBench
.select_bench_pkmn
	bank1call OpenPlayAreaScreenForSelection
	jr c, .select_bench_pkmn
	ldh [hTempPlayAreaLocation_ffa1], a
	ld e, a
	ldh a, [hTemp_ffa0]
	ld d, a
	call AddCardToHand
	call PutHandCardInPlayArea
	jr .player_selection

.no_energies
	; finish selection
	ld b, 1
	ret
CreateEnergyCardListFromActive:
	xor a ; PLAY_AREA_ARENA
	call CreateArenaOrBenchEnergyCardList
	jr c, EnergyBomb_PlayerSelectEffect.no_energies
	bank1call InitAndDrawCardListScreenLayout
	ldtx hl, PleaseSelectCardText
	ldtx de, EnergyCardText
	bank1call SetCardListHeaderText
	ret
TransferEnergyEnergyBombEffectCheck:	
	call Teleport_CheckBench
	ret c
	ld a, b
	or a
	ret z
	; falltrough
TransferEnergyToPlayAreaPkmn:
	ldh a, [hTempPlayAreaLocation_ffa1]
	ld e, a
	ldh a, [hTemp_ffa0]
	call AddCardToHand
	call PutHandCardInPlayArea
	bank1call PrintPlayAreaCardList_EnableLCD
	ret
StrangePollenEffect:
	ld e, PLAY_AREA_ARENA
	call GetCardDamageAndMaxHP
	or a
	ret nz ; found damage
	call BurnEffect
	jp SleepEffect

AddCardsToHandEffect2:
	ld hl, hTempList
	ld de, wDuelTempList
.loop_cards
	ld a, [hli]
	ld [de], a
	inc de
	cp $ff
	jr z, .done
	call SearchCardInDeckAndAddToHand
	call AddCardToHand
	jr .loop_cards
.done
	call ShuffleDeck
	bank1call Func_4b38
	ret
EvolutionaryLighEffect2:
	farcall EvolutionaryLighEffect
	ret
PainAmplifier_DamageEffect:
  call SwapTurn
  ld a, DUELVARS_NUMBER_OF_POKEMON_IN_PLAY_AREA
  call GetTurnDuelistVariable
  ld c, a
  xor a  ; PLAY_AREA_ARENA
  ld b, a

.loop
  push bc
  ld e, a
  call GetCardDamageAndMaxHP
  or a
  jr z, .next  ; no damage
  ld a, e  ; PLAY_AREA_*
  ld b, a  ; input location
  ld de, 10  ; input damage
  call DealDamageToPlayAreaPokemon_RegularAnim

.next
  pop bc
  inc b
  ld a, b
  dec c
  jr nz, .loop
  jp SwapTurn
 PunkRockEffect:
 	call AskThePlayerYesorNo
	ret nz
	call ThunderSpear_DiscardEffect
	jp Add40damageEffect
FirestormEffect:
	call AskThePlayerYesorNo
	ret nz
	call CreateListOfFireEnergyAttachedToArena
	call DiscardAllEnergiesFromList
	jp Add40damageEffect
; discard all attached (L) energies
ThunderSpear_DiscardEffect:
	call CreateListOfLightningEnergyAttachedToArena
; input:
;   [wDuelTempList]: list of attached energy cards to discard
; output:
;   [hTemp_ffa0]: number of discarded energies (counting double energies)
DiscardAllEnergiesFromList:
; discard all cards from wDuelTempList
	ld b, 0  ; sum of discarded energies (actual value)
	ld hl, wDuelTempList
.loop_discard
	ld a, [hli]
	cp $ff
	jr z, .done  ; no more cards to discard
	call PutCardInDiscardPile  ; preserves af, hl, bc
	call GetHowMuchEnergyCardIsWorth  ; preserves hl, bc
	add b
	ld b, a
	jr .loop_discard
.done
	ld a, b
	ldh [hTemp_ffa0], a
	ret

; input:
;   a: deck index
; output:
;   a: how much energy the given card is worth
; preserves: hl, bc, de
GetHowMuchEnergyCardIsWorth:
	call LoadCardDataToBuffer2_FromDeckIndex  ; preserves hl, bc, de
	ld a, [wLoadedCard2Type]
	bit TYPE_ENERGY_F, a
	jr z, .not_an_energy_card
	and TYPE_PKMN  ; zero bit 3 to extract the type
	cp COLORLESS
	ld a, 1
	ret nz
	ld a, 2
	ret

.not_an_energy_card
	xor a
	ret
; return carry if no Lightning energy cards
CheckArenaPokemonHasEnergy_Lightning:
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ldtx hl, NotEnoughLightningEnergyText
	ld a, [wAttachedEnergies + LIGHTNING]
	cp 1
	ret
; return carry if no Lightning energy cards
CheckArenaPokemonHasEnergy_Fire:
	ld e, PLAY_AREA_ARENA
	call GetPlayAreaCardAttachedEnergies
	ldtx hl, NotEnoughFireEnergyText
	ld a, [wAttachedEnergies + FIRE]
	cp 1
	ret
; input:
;   [hTempPlayAreaLocation_ff9d]: target location to move cards to
;   [hTempList]: list of cards to move
EnergySwitch_TransferEffect:
SelectedCards_MoveWithinPlayArea:
; get target location to assign to cards in list
	ldh a, [hTempPlayAreaLocation_ff9d]
	ld e, a
	ld d, 0
	ld hl, hTempList
; relocate all cards in [hTempList]
.loop
	ld a, [hli]
	cp $ff
	jr z, .done
	call AddCardToHand
	push hl
	call PutHandCardInPlayArea  ; location in e
	pop hl
	inc d
	jr .loop

; if not Player, show which Pokemon was chosen to attach Energy
.done
	ret
HandlePlayerSelectionPokemonInPlayArea:
	bank1call HasAlivePokemonInPlayArea
.loop_input
	bank1call OpenPlayAreaScreenForSelection
	jr c, .loop_input
	ldh a, [hTempPlayAreaLocation_ff9d]
	ret
MeteorMashEffect:
	call CheckIfyouhaveanPsychicEnergyEffect
	cp 1
	jp nc, ConfusionEffect
	ret
CollectingProwessEffect:
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetNonTurnDuelistVariable
	ld b, a
	ld a, DUELVARS_NUMBER_OF_CARDS_IN_HAND
	call GetTurnDuelistVariable
	cp b
	jp c, BillEffect
	call MagneticLines_PlayerSelectEffect
	jp MagneticLines_TransferEnergyEffect
DevourEffect:
	ld de, DURANT
	call CountPokemonIDInBothPlayAreas
	ld [hTemp_ffa0], a
	call GlowAnimationsEffect
	call Wildfire_DiscardDeckEffect
	jp WaitForWideTextBoxInput
ReturCardFromHandToDeck:
	ld a, [hli]
	call RemoveCardFromHand
	call ReturnCardToDeck
	ret
FindIceEffect2:
	farcall FindIceEffect
	ret