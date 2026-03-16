StealTrainerParty:
    ld a, [wBattleMode]
    cp TRAINER_BATTLE
    ret nz

    ld a, [wOTPartyCount]
    ld [wPartyCount], a

    ld hl, wOTPartySpecies
    ld de, wPartySpecies
    ld bc, PARTY_LENGTH + 1
    call CopyBytes

    ld hl, wOTPartyMons
    ld de, wPartyMons
    ld bc, PARTYMON_STRUCT_LENGTH * PARTY_LENGTH
    call CopyBytes

    ld a, [wPartyCount]
    ld b, a
    ld de, wPartyMonOTs

.fill_ot_loop:
    push bc
    push de
    ld hl, wPlayerName
    ld bc, NAME_LENGTH
    call CopyBytes
    pop de
    ld hl, NAME_LENGTH
    add hl, de
    ld d, h
    ld e, l
    pop bc
    dec b
    jr nz, .fill_ot_loop

    xor a
    ld [wCurPartyMon], a

.fill_nick_loop:
    ld a, [wCurPartyMon]
    ld c, a
    ld a, [wPartyCount]
    cp c
    jr z, .do_heal

    ld hl, wPartySpecies
    ld b, 0
    add hl, bc
    ld a, [hl]
    ld [wNamedObjectIndex], a

    call GetPokemonName

    ld hl, wPartyMonNicknames
    ld bc, MON_NAME_LENGTH
    ld a, [wCurPartyMon]
    call AddNTimes

    ld d, h
    ld e, l
    ld hl, wStringBuffer1
    ld bc, MON_NAME_LENGTH
    call CopyBytes

    ld a, [wCurPartyMon]
    inc a
    ld [wCurPartyMon], a
    jr .fill_nick_loop

.do_heal:
    farcall HealParty
    ret