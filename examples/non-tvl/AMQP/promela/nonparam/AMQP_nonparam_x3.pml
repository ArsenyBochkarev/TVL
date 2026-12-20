// Select one directed channel and message kind, including the client ID when relevant
byte pair;
bit observer_ready, receive_phase;
int pending;

#define mark_sent(key) pending = pending + (pair == (key))

inline mark_received(key) {
    if
    :: pair == (key) -> pending--; receive_phase = !receive_phase
    :: else -> skip
    fi
}

active proctype SelectPair() {
    atomic {
        select (pair : 0 .. 121);
        observer_ready = true
    }
}

#ifndef K
#define K 20
#endif

#define N 12

mtype = { PayReq, Ack, Processed, Lost, Thanks,
          PayReq1, PayReq2, PayReq3, PayReq4, PayReq5, PayReq6, PayReq7, PayReq8, PayReq9, PayReq10, PayReq11, PayReq12,
          Lost1, Lost2, Lost3, Lost4, Lost5, Lost6, Lost7, Lost8, Lost9, Lost10, Lost11, Lost12,
          TryAgain1, TryAgain2, TryAgain3, TryAgain4, TryAgain5, TryAgain6, TryAgain7, TryAgain8, TryAgain9, TryAgain10, TryAgain11, TryAgain12,
          Processed1, Processed2, Processed3, Processed4, Processed5, Processed6, Processed7, Processed8, Processed9, Processed10, Processed11, Processed12 };
chan client_gateway[N] = [K] of { mtype };
chan broker_client[N] = [K] of { mtype };
chan gateway_broker = [K] of { mtype };
chan broker_processor = [K] of { mtype };
chan processor_broker = [K] of { mtype };

active proctype Client1() {
    observer_ready;
    atomic { client_gateway[0]!PayReq; mark_sent(0) };
    atomic { broker_client[0]?Ack; mark_received(24) };
    do
    :: atomic { broker_client[0]?Processed; mark_received(36) } ->
        atomic { client_gateway[0]!Thanks; mark_sent(12) };
        break
    :: atomic { broker_client[0]?Lost; mark_received(48) } ->
recovery_loss_detected:
        atomic { client_gateway[0]!PayReq; mark_sent(0) }
    :: atomic { broker_client[0]?Ack; mark_received(24) } -> skip
    od
}

active proctype Client2() {
    observer_ready;
    atomic { client_gateway[1]!PayReq; mark_sent(1) };
    atomic { broker_client[1]?Ack; mark_received(25) };
    do
    :: atomic { broker_client[1]?Processed; mark_received(37) } ->
        atomic { client_gateway[1]!Thanks; mark_sent(13) };
        break
    :: atomic { broker_client[1]?Lost; mark_received(49) } ->
        atomic { client_gateway[1]!PayReq; mark_sent(1) }
    :: atomic { broker_client[1]?Ack; mark_received(25) } -> skip
    od
}

active proctype Client3() {
    observer_ready;
    atomic { client_gateway[2]!PayReq; mark_sent(2) };
    atomic { broker_client[2]?Ack; mark_received(26) };
    do
    :: atomic { broker_client[2]?Processed; mark_received(38) } ->
        atomic { client_gateway[2]!Thanks; mark_sent(14) };
        break
    :: atomic { broker_client[2]?Lost; mark_received(50) } ->
        atomic { client_gateway[2]!PayReq; mark_sent(2) }
    :: atomic { broker_client[2]?Ack; mark_received(26) } -> skip
    od
}

active proctype Client4() {
    observer_ready;
    atomic { client_gateway[3]!PayReq; mark_sent(3) };
    atomic { broker_client[3]?Ack; mark_received(27) };
    do
    :: atomic { broker_client[3]?Processed; mark_received(39) } ->
        atomic { client_gateway[3]!Thanks; mark_sent(15) };
        break
    :: atomic { broker_client[3]?Lost; mark_received(51) } ->
        atomic { client_gateway[3]!PayReq; mark_sent(3) }
    :: atomic { broker_client[3]?Ack; mark_received(27) } -> skip
    od
}

active proctype Client5() {
    observer_ready;
    atomic { client_gateway[4]!PayReq; mark_sent(4) };
    atomic { broker_client[4]?Ack; mark_received(28) };
    do
    :: atomic { broker_client[4]?Processed; mark_received(40) } ->
        atomic { client_gateway[4]!Thanks; mark_sent(16) };
        break
    :: atomic { broker_client[4]?Lost; mark_received(52) } ->
        atomic { client_gateway[4]!PayReq; mark_sent(4) }
    :: atomic { broker_client[4]?Ack; mark_received(28) } -> skip
    od
}

active proctype Client6() {
    observer_ready;
    atomic { client_gateway[5]!PayReq; mark_sent(5) };
    atomic { broker_client[5]?Ack; mark_received(29) };
    do
    :: atomic { broker_client[5]?Processed; mark_received(41) } ->
        atomic { client_gateway[5]!Thanks; mark_sent(17) };
        break
    :: atomic { broker_client[5]?Lost; mark_received(53) } ->
        atomic { client_gateway[5]!PayReq; mark_sent(5) }
    :: atomic { broker_client[5]?Ack; mark_received(29) } -> skip
    od
}

active proctype Client7() {
    observer_ready;
    atomic { client_gateway[6]!PayReq; mark_sent(6) };
    atomic { broker_client[6]?Ack; mark_received(30) };
    do
    :: atomic { broker_client[6]?Processed; mark_received(42) } ->
        atomic { client_gateway[6]!Thanks; mark_sent(18) };
        break
    :: atomic { broker_client[6]?Lost; mark_received(54) } ->
        atomic { client_gateway[6]!PayReq; mark_sent(6) }
    :: atomic { broker_client[6]?Ack; mark_received(30) } -> skip
    od
}

active proctype Client8() {
    observer_ready;
    atomic { client_gateway[7]!PayReq; mark_sent(7) };
    atomic { broker_client[7]?Ack; mark_received(31) };
    do
    :: atomic { broker_client[7]?Processed; mark_received(43) } ->
        atomic { client_gateway[7]!Thanks; mark_sent(19) };
        break
    :: atomic { broker_client[7]?Lost; mark_received(55) } ->
        atomic { client_gateway[7]!PayReq; mark_sent(7) }
    :: atomic { broker_client[7]?Ack; mark_received(31) } -> skip
    od
}

active proctype Client9() {
    observer_ready;
    atomic { client_gateway[8]!PayReq; mark_sent(8) };
    atomic { broker_client[8]?Ack; mark_received(32) };
    do
    :: atomic { broker_client[8]?Processed; mark_received(44) } ->
        atomic { client_gateway[8]!Thanks; mark_sent(20) };
        break
    :: atomic { broker_client[8]?Lost; mark_received(56) } ->
        atomic { client_gateway[8]!PayReq; mark_sent(8) }
    :: atomic { broker_client[8]?Ack; mark_received(32) } -> skip
    od
}

active proctype Client10() {
    observer_ready;
    atomic { client_gateway[9]!PayReq; mark_sent(9) };
    atomic { broker_client[9]?Ack; mark_received(33) };
    do
    :: atomic { broker_client[9]?Processed; mark_received(45) } ->
        atomic { client_gateway[9]!Thanks; mark_sent(21) };
        break
    :: atomic { broker_client[9]?Lost; mark_received(57) } ->
        atomic { client_gateway[9]!PayReq; mark_sent(9) }
    :: atomic { broker_client[9]?Ack; mark_received(33) } -> skip
    od
}

active proctype Client11() {
    observer_ready;
    atomic { client_gateway[10]!PayReq; mark_sent(10) };
    atomic { broker_client[10]?Ack; mark_received(34) };
    do
    :: atomic { broker_client[10]?Processed; mark_received(46) } ->
        atomic { client_gateway[10]!Thanks; mark_sent(22) };
        break
    :: atomic { broker_client[10]?Lost; mark_received(58) } ->
        atomic { client_gateway[10]!PayReq; mark_sent(10) }
    :: atomic { broker_client[10]?Ack; mark_received(34) } -> skip
    od
}

active proctype Client12() {
    observer_ready;
    atomic { client_gateway[11]!PayReq; mark_sent(11) };
    atomic { broker_client[11]?Ack; mark_received(35) };
    do
    :: atomic { broker_client[11]?Processed; mark_received(47) } ->
        atomic { client_gateway[11]!Thanks; mark_sent(23) };
        break
    :: atomic { broker_client[11]?Lost; mark_received(59) } ->
        atomic { client_gateway[11]!PayReq; mark_sent(11) }
    :: atomic { broker_client[11]?Ack; mark_received(35) } -> skip
    od
}

// Rotate the preferred queue; when it is empty, accept any available input.
inline receive_next(inbox, preferred, turn, count, side, msg, key) {
    atomic {
        (turn == side || len(preferred) == 0) && inbox?[msg] ->
        inbox?msg;
        mark_received(key);
        turn = (turn + 1) % count
    }
}

active proctype Gateway() {
    byte confirmations;
    byte turn;
    observer_ready;
    do
    :: confirmations < N ->
        if
        :: receive_next(client_gateway[0], client_gateway[turn], turn, N, 0, PayReq, 0) ->
            atomic { gateway_broker!PayReq1; mark_sent(60) }
        :: receive_next(client_gateway[0], client_gateway[turn], turn, N, 0, Thanks, 12) ->
            confirmations++
        :: receive_next(client_gateway[1], client_gateway[turn], turn, N, 1, PayReq, 1) ->
            atomic { gateway_broker!PayReq2; mark_sent(61) }
        :: receive_next(client_gateway[1], client_gateway[turn], turn, N, 1, Thanks, 13) ->
            confirmations++
        :: receive_next(client_gateway[2], client_gateway[turn], turn, N, 2, PayReq, 2) ->
            atomic { gateway_broker!PayReq3; mark_sent(62) }
        :: receive_next(client_gateway[2], client_gateway[turn], turn, N, 2, Thanks, 14) ->
            confirmations++
        :: receive_next(client_gateway[3], client_gateway[turn], turn, N, 3, PayReq, 3) ->
            atomic { gateway_broker!PayReq4; mark_sent(63) }
        :: receive_next(client_gateway[3], client_gateway[turn], turn, N, 3, Thanks, 15) ->
            confirmations++
        :: receive_next(client_gateway[4], client_gateway[turn], turn, N, 4, PayReq, 4) ->
            atomic { gateway_broker!PayReq5; mark_sent(64) }
        :: receive_next(client_gateway[4], client_gateway[turn], turn, N, 4, Thanks, 16) ->
            confirmations++
        :: receive_next(client_gateway[5], client_gateway[turn], turn, N, 5, PayReq, 5) ->
            atomic { gateway_broker!PayReq6; mark_sent(65) }
        :: receive_next(client_gateway[5], client_gateway[turn], turn, N, 5, Thanks, 17) ->
            confirmations++
        :: receive_next(client_gateway[6], client_gateway[turn], turn, N, 6, PayReq, 6) ->
            atomic { gateway_broker!PayReq7; mark_sent(66) }
        :: receive_next(client_gateway[6], client_gateway[turn], turn, N, 6, Thanks, 18) ->
            confirmations++
        :: receive_next(client_gateway[7], client_gateway[turn], turn, N, 7, PayReq, 7) ->
            atomic { gateway_broker!PayReq8; mark_sent(67) }
        :: receive_next(client_gateway[7], client_gateway[turn], turn, N, 7, Thanks, 19) ->
            confirmations++
        :: receive_next(client_gateway[8], client_gateway[turn], turn, N, 8, PayReq, 8) ->
            atomic { gateway_broker!PayReq9; mark_sent(68) }
        :: receive_next(client_gateway[8], client_gateway[turn], turn, N, 8, Thanks, 20) ->
            confirmations++
        :: receive_next(client_gateway[9], client_gateway[turn], turn, N, 9, PayReq, 9) ->
            atomic { gateway_broker!PayReq10; mark_sent(69) }
        :: receive_next(client_gateway[9], client_gateway[turn], turn, N, 9, Thanks, 21) ->
            confirmations++
        :: receive_next(client_gateway[10], client_gateway[turn], turn, N, 10, PayReq, 10) ->
            atomic { gateway_broker!PayReq11; mark_sent(70) }
        :: receive_next(client_gateway[10], client_gateway[turn], turn, N, 10, Thanks, 22) ->
            confirmations++
        :: receive_next(client_gateway[11], client_gateway[turn], turn, N, 11, PayReq, 11) ->
            atomic { gateway_broker!PayReq12; mark_sent(71) }
        :: receive_next(client_gateway[11], client_gateway[turn], turn, N, 11, Thanks, 23) ->
            confirmations++
        fi
    :: else -> break
    od;
    atomic { gateway_broker!Thanks; mark_sent(72) }
}

active proctype Broker() {
    bit turn;
    observer_ready;
    do
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq1, 60) ->
        atomic { broker_processor!PayReq1; mark_sent(73) };
        atomic { broker_client[0]!Ack; mark_sent(24) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq2, 61) ->
        atomic { broker_processor!PayReq2; mark_sent(74) };
        atomic { broker_client[1]!Ack; mark_sent(25) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq3, 62) ->
        atomic { broker_processor!PayReq3; mark_sent(75) };
        atomic { broker_client[2]!Ack; mark_sent(26) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq4, 63) ->
        atomic { broker_processor!PayReq4; mark_sent(76) };
        atomic { broker_client[3]!Ack; mark_sent(27) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq5, 64) ->
        atomic { broker_processor!PayReq5; mark_sent(77) };
        atomic { broker_client[4]!Ack; mark_sent(28) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq6, 65) ->
        atomic { broker_processor!PayReq6; mark_sent(78) };
        atomic { broker_client[5]!Ack; mark_sent(29) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq7, 66) ->
        atomic { broker_processor!PayReq7; mark_sent(79) };
        atomic { broker_client[6]!Ack; mark_sent(30) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq8, 67) ->
        atomic { broker_processor!PayReq8; mark_sent(80) };
        atomic { broker_client[7]!Ack; mark_sent(31) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq9, 68) ->
        atomic { broker_processor!PayReq9; mark_sent(81) };
        atomic { broker_client[8]!Ack; mark_sent(32) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq10, 69) ->
        atomic { broker_processor!PayReq10; mark_sent(82) };
        atomic { broker_client[9]!Ack; mark_sent(33) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq11, 70) ->
        atomic { broker_processor!PayReq11; mark_sent(83) };
        atomic { broker_client[10]!Ack; mark_sent(34) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq12, 71) ->
        atomic { broker_processor!PayReq12; mark_sent(84) };
        atomic { broker_client[11]!Ack; mark_sent(35) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost1, 86) ->
        atomic { broker_client[0]!Lost; mark_sent(48) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost2, 87) ->
        atomic { broker_client[1]!Lost; mark_sent(49) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost3, 88) ->
        atomic { broker_client[2]!Lost; mark_sent(50) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost4, 89) ->
        atomic { broker_client[3]!Lost; mark_sent(51) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost5, 90) ->
        atomic { broker_client[4]!Lost; mark_sent(52) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost6, 91) ->
        atomic { broker_client[5]!Lost; mark_sent(53) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost7, 92) ->
        atomic { broker_client[6]!Lost; mark_sent(54) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost8, 93) ->
        atomic { broker_client[7]!Lost; mark_sent(55) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost9, 94) ->
        atomic { broker_client[8]!Lost; mark_sent(56) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost10, 95) ->
        atomic { broker_client[9]!Lost; mark_sent(57) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost11, 96) ->
        atomic { broker_client[10]!Lost; mark_sent(58) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost12, 97) ->
        atomic { broker_client[11]!Lost; mark_sent(59) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed1, 98) ->
        atomic { broker_client[0]!Processed; mark_sent(36) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed2, 99) ->
        atomic { broker_client[1]!Processed; mark_sent(37) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed3, 100) ->
        atomic { broker_client[2]!Processed; mark_sent(38) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed4, 101) ->
        atomic { broker_client[3]!Processed; mark_sent(39) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed5, 102) ->
        atomic { broker_client[4]!Processed; mark_sent(40) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed6, 103) ->
        atomic { broker_client[5]!Processed; mark_sent(41) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed7, 104) ->
        atomic { broker_client[6]!Processed; mark_sent(42) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed8, 105) ->
        atomic { broker_client[7]!Processed; mark_sent(43) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed9, 106) ->
        atomic { broker_client[8]!Processed; mark_sent(44) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed10, 107) ->
        atomic { broker_client[9]!Processed; mark_sent(45) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed11, 108) ->
        atomic { broker_client[10]!Processed; mark_sent(46) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed12, 109) ->
        atomic { broker_client[11]!Processed; mark_sent(47) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain1, 110) ->
        atomic { broker_processor!PayReq1; mark_sent(73) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain2, 111) ->
        atomic { broker_processor!PayReq2; mark_sent(74) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain3, 112) ->
        atomic { broker_processor!PayReq3; mark_sent(75) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain4, 113) ->
        atomic { broker_processor!PayReq4; mark_sent(76) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain5, 114) ->
        atomic { broker_processor!PayReq5; mark_sent(77) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain6, 115) ->
        atomic { broker_processor!PayReq6; mark_sent(78) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain7, 116) ->
        atomic { broker_processor!PayReq7; mark_sent(79) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain8, 117) ->
        atomic { broker_processor!PayReq8; mark_sent(80) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain9, 118) ->
        atomic { broker_processor!PayReq9; mark_sent(81) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain10, 119) ->
        atomic { broker_processor!PayReq10; mark_sent(82) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain11, 120) ->
        atomic { broker_processor!PayReq11; mark_sent(83) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain12, 121) ->
        atomic { broker_processor!PayReq12; mark_sent(84) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, Thanks, 72) ->
        atomic { broker_processor!Thanks; mark_sent(85) };
        break
    od
}

active proctype PayProcessor() {
    observer_ready;
    do
    :: atomic { broker_processor?PayReq1; mark_received(73) } ->
        if
        :: true ->
expired_msg_recovery:
            atomic { processor_broker!Lost1; mark_sent(86) }
        :: true ->
            atomic { processor_broker!TryAgain1; mark_sent(110) }
        :: true ->
            atomic { processor_broker!Processed1; mark_sent(98) }
        fi
    :: atomic { broker_processor?PayReq2; mark_received(74) } ->
        if
        :: true ->
            atomic { processor_broker!Lost2; mark_sent(87) }
        :: true ->
            atomic { processor_broker!TryAgain2; mark_sent(111) }
        :: true ->
            atomic { processor_broker!Processed2; mark_sent(99) }
        fi
    :: atomic { broker_processor?PayReq3; mark_received(75) } ->
        if
        :: true ->
            atomic { processor_broker!Lost3; mark_sent(88) }
        :: true ->
            atomic { processor_broker!TryAgain3; mark_sent(112) }
        :: true ->
            atomic { processor_broker!Processed3; mark_sent(100) }
        fi
    :: atomic { broker_processor?PayReq4; mark_received(76) } ->
        if
        :: true ->
            atomic { processor_broker!Lost4; mark_sent(89) }
        :: true ->
            atomic { processor_broker!TryAgain4; mark_sent(113) }
        :: true ->
            atomic { processor_broker!Processed4; mark_sent(101) }
        fi
    :: atomic { broker_processor?PayReq5; mark_received(77) } ->
        if
        :: true ->
            atomic { processor_broker!Lost5; mark_sent(90) }
        :: true ->
            atomic { processor_broker!TryAgain5; mark_sent(114) }
        :: true ->
            atomic { processor_broker!Processed5; mark_sent(102) }
        fi
    :: atomic { broker_processor?PayReq6; mark_received(78) } ->
        if
        :: true ->
            atomic { processor_broker!Lost6; mark_sent(91) }
        :: true ->
            atomic { processor_broker!TryAgain6; mark_sent(115) }
        :: true ->
            atomic { processor_broker!Processed6; mark_sent(103) }
        fi
    :: atomic { broker_processor?PayReq7; mark_received(79) } ->
        if
        :: true ->
            atomic { processor_broker!Lost7; mark_sent(92) }
        :: true ->
            atomic { processor_broker!TryAgain7; mark_sent(116) }
        :: true ->
            atomic { processor_broker!Processed7; mark_sent(104) }
        fi
    :: atomic { broker_processor?PayReq8; mark_received(80) } ->
        if
        :: true ->
            atomic { processor_broker!Lost8; mark_sent(93) }
        :: true ->
            atomic { processor_broker!TryAgain8; mark_sent(117) }
        :: true ->
            atomic { processor_broker!Processed8; mark_sent(105) }
        fi
    :: atomic { broker_processor?PayReq9; mark_received(81) } ->
        if
        :: true ->
            atomic { processor_broker!Lost9; mark_sent(94) }
        :: true ->
            atomic { processor_broker!TryAgain9; mark_sent(118) }
        :: true ->
            atomic { processor_broker!Processed9; mark_sent(106) }
        fi
    :: atomic { broker_processor?PayReq10; mark_received(82) } ->
        if
        :: true ->
            atomic { processor_broker!Lost10; mark_sent(95) }
        :: true ->
            atomic { processor_broker!TryAgain10; mark_sent(119) }
        :: true ->
            atomic { processor_broker!Processed10; mark_sent(107) }
        fi
    :: atomic { broker_processor?PayReq11; mark_received(83) } ->
        if
        :: true ->
            atomic { processor_broker!Lost11; mark_sent(96) }
        :: true ->
            atomic { processor_broker!TryAgain11; mark_sent(120) }
        :: true ->
            atomic { processor_broker!Processed11; mark_sent(108) }
        fi
    :: atomic { broker_processor?PayReq12; mark_received(84) } ->
        if
        :: true ->
            atomic { processor_broker!Lost12; mark_sent(97) }
        :: true ->
            atomic { processor_broker!TryAgain12; mark_sent(121) }
        :: true ->
            atomic { processor_broker!Processed12; mark_sent(109) }
        fi
    :: atomic { broker_processor?Thanks; mark_received(85) } -> break
    od
}

ltl MsgDeliveredProperty {
    ([] <> (pending == 0)) || (([] <> receive_phase) && ([] <> !receive_phase))
}
ltl LossDetectionProperty { [] (PayProcessor@expired_msg_recovery -> <> (Client1@recovery_loss_detected)) }
