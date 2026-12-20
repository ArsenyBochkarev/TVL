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
        select (pair : 0 .. 71);
        observer_ready = true
    }
}

#ifndef K
#define K 20
#endif

#define N 7

mtype = { PayReq, Ack, Processed, Lost, Thanks,
          PayReq1, PayReq2, PayReq3, PayReq4, PayReq5, PayReq6, PayReq7,
          Lost1, Lost2, Lost3, Lost4, Lost5, Lost6, Lost7,
          TryAgain1, TryAgain2, TryAgain3, TryAgain4, TryAgain5, TryAgain6, TryAgain7,
          Processed1, Processed2, Processed3, Processed4, Processed5, Processed6, Processed7 };
chan client_gateway[N] = [K] of { mtype };
chan broker_client[N] = [K] of { mtype };
chan gateway_broker = [K] of { mtype };
chan broker_processor = [K] of { mtype };
chan processor_broker = [K] of { mtype };

active proctype Client1() {
    observer_ready;
    atomic { client_gateway[0]!PayReq; mark_sent(0) };
    atomic { broker_client[0]?Ack; mark_received(14) };
    do
    :: atomic { broker_client[0]?Processed; mark_received(21) } ->
        atomic { client_gateway[0]!Thanks; mark_sent(7) };
        break
    :: atomic { broker_client[0]?Lost; mark_received(28) } ->
recovery_loss_detected:
        atomic { client_gateway[0]!PayReq; mark_sent(0) }
    :: atomic { broker_client[0]?Ack; mark_received(14) } -> skip
    od
}

active proctype Client2() {
    observer_ready;
    atomic { client_gateway[1]!PayReq; mark_sent(1) };
    atomic { broker_client[1]?Ack; mark_received(15) };
    do
    :: atomic { broker_client[1]?Processed; mark_received(22) } ->
        atomic { client_gateway[1]!Thanks; mark_sent(8) };
        break
    :: atomic { broker_client[1]?Lost; mark_received(29) } ->
        atomic { client_gateway[1]!PayReq; mark_sent(1) }
    :: atomic { broker_client[1]?Ack; mark_received(15) } -> skip
    od
}

active proctype Client3() {
    observer_ready;
    atomic { client_gateway[2]!PayReq; mark_sent(2) };
    atomic { broker_client[2]?Ack; mark_received(16) };
    do
    :: atomic { broker_client[2]?Processed; mark_received(23) } ->
        atomic { client_gateway[2]!Thanks; mark_sent(9) };
        break
    :: atomic { broker_client[2]?Lost; mark_received(30) } ->
        atomic { client_gateway[2]!PayReq; mark_sent(2) }
    :: atomic { broker_client[2]?Ack; mark_received(16) } -> skip
    od
}

active proctype Client4() {
    observer_ready;
    atomic { client_gateway[3]!PayReq; mark_sent(3) };
    atomic { broker_client[3]?Ack; mark_received(17) };
    do
    :: atomic { broker_client[3]?Processed; mark_received(24) } ->
        atomic { client_gateway[3]!Thanks; mark_sent(10) };
        break
    :: atomic { broker_client[3]?Lost; mark_received(31) } ->
        atomic { client_gateway[3]!PayReq; mark_sent(3) }
    :: atomic { broker_client[3]?Ack; mark_received(17) } -> skip
    od
}

active proctype Client5() {
    observer_ready;
    atomic { client_gateway[4]!PayReq; mark_sent(4) };
    atomic { broker_client[4]?Ack; mark_received(18) };
    do
    :: atomic { broker_client[4]?Processed; mark_received(25) } ->
        atomic { client_gateway[4]!Thanks; mark_sent(11) };
        break
    :: atomic { broker_client[4]?Lost; mark_received(32) } ->
        atomic { client_gateway[4]!PayReq; mark_sent(4) }
    :: atomic { broker_client[4]?Ack; mark_received(18) } -> skip
    od
}

active proctype Client6() {
    observer_ready;
    atomic { client_gateway[5]!PayReq; mark_sent(5) };
    atomic { broker_client[5]?Ack; mark_received(19) };
    do
    :: atomic { broker_client[5]?Processed; mark_received(26) } ->
        atomic { client_gateway[5]!Thanks; mark_sent(12) };
        break
    :: atomic { broker_client[5]?Lost; mark_received(33) } ->
        atomic { client_gateway[5]!PayReq; mark_sent(5) }
    :: atomic { broker_client[5]?Ack; mark_received(19) } -> skip
    od
}

active proctype Client7() {
    observer_ready;
    atomic { client_gateway[6]!PayReq; mark_sent(6) };
    atomic { broker_client[6]?Ack; mark_received(20) };
    do
    :: atomic { broker_client[6]?Processed; mark_received(27) } ->
        atomic { client_gateway[6]!Thanks; mark_sent(13) };
        break
    :: atomic { broker_client[6]?Lost; mark_received(34) } ->
        atomic { client_gateway[6]!PayReq; mark_sent(6) }
    :: atomic { broker_client[6]?Ack; mark_received(20) } -> skip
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
            atomic { gateway_broker!PayReq1; mark_sent(35) }
        :: receive_next(client_gateway[0], client_gateway[turn], turn, N, 0, Thanks, 7) ->
            confirmations++
        :: receive_next(client_gateway[1], client_gateway[turn], turn, N, 1, PayReq, 1) ->
            atomic { gateway_broker!PayReq2; mark_sent(36) }
        :: receive_next(client_gateway[1], client_gateway[turn], turn, N, 1, Thanks, 8) ->
            confirmations++
        :: receive_next(client_gateway[2], client_gateway[turn], turn, N, 2, PayReq, 2) ->
            atomic { gateway_broker!PayReq3; mark_sent(37) }
        :: receive_next(client_gateway[2], client_gateway[turn], turn, N, 2, Thanks, 9) ->
            confirmations++
        :: receive_next(client_gateway[3], client_gateway[turn], turn, N, 3, PayReq, 3) ->
            atomic { gateway_broker!PayReq4; mark_sent(38) }
        :: receive_next(client_gateway[3], client_gateway[turn], turn, N, 3, Thanks, 10) ->
            confirmations++
        :: receive_next(client_gateway[4], client_gateway[turn], turn, N, 4, PayReq, 4) ->
            atomic { gateway_broker!PayReq5; mark_sent(39) }
        :: receive_next(client_gateway[4], client_gateway[turn], turn, N, 4, Thanks, 11) ->
            confirmations++
        :: receive_next(client_gateway[5], client_gateway[turn], turn, N, 5, PayReq, 5) ->
            atomic { gateway_broker!PayReq6; mark_sent(40) }
        :: receive_next(client_gateway[5], client_gateway[turn], turn, N, 5, Thanks, 12) ->
            confirmations++
        :: receive_next(client_gateway[6], client_gateway[turn], turn, N, 6, PayReq, 6) ->
            atomic { gateway_broker!PayReq7; mark_sent(41) }
        :: receive_next(client_gateway[6], client_gateway[turn], turn, N, 6, Thanks, 13) ->
            confirmations++
        fi
    :: else -> break
    od;
    atomic { gateway_broker!Thanks; mark_sent(42) }
}

active proctype Broker() {
    bit turn;
    observer_ready;
    do
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq1, 35) ->
        atomic { broker_processor!PayReq1; mark_sent(43) };
        atomic { broker_client[0]!Ack; mark_sent(14) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq2, 36) ->
        atomic { broker_processor!PayReq2; mark_sent(44) };
        atomic { broker_client[1]!Ack; mark_sent(15) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq3, 37) ->
        atomic { broker_processor!PayReq3; mark_sent(45) };
        atomic { broker_client[2]!Ack; mark_sent(16) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq4, 38) ->
        atomic { broker_processor!PayReq4; mark_sent(46) };
        atomic { broker_client[3]!Ack; mark_sent(17) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq5, 39) ->
        atomic { broker_processor!PayReq5; mark_sent(47) };
        atomic { broker_client[4]!Ack; mark_sent(18) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq6, 40) ->
        atomic { broker_processor!PayReq6; mark_sent(48) };
        atomic { broker_client[5]!Ack; mark_sent(19) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, PayReq7, 41) ->
        atomic { broker_processor!PayReq7; mark_sent(49) };
        atomic { broker_client[6]!Ack; mark_sent(20) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost1, 51) ->
        atomic { broker_client[0]!Lost; mark_sent(28) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost2, 52) ->
        atomic { broker_client[1]!Lost; mark_sent(29) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost3, 53) ->
        atomic { broker_client[2]!Lost; mark_sent(30) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost4, 54) ->
        atomic { broker_client[3]!Lost; mark_sent(31) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost5, 55) ->
        atomic { broker_client[4]!Lost; mark_sent(32) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost6, 56) ->
        atomic { broker_client[5]!Lost; mark_sent(33) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Lost7, 57) ->
        atomic { broker_client[6]!Lost; mark_sent(34) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed1, 58) ->
        atomic { broker_client[0]!Processed; mark_sent(21) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed2, 59) ->
        atomic { broker_client[1]!Processed; mark_sent(22) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed3, 60) ->
        atomic { broker_client[2]!Processed; mark_sent(23) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed4, 61) ->
        atomic { broker_client[3]!Processed; mark_sent(24) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed5, 62) ->
        atomic { broker_client[4]!Processed; mark_sent(25) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed6, 63) ->
        atomic { broker_client[5]!Processed; mark_sent(26) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, Processed7, 64) ->
        atomic { broker_client[6]!Processed; mark_sent(27) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain1, 65) ->
        atomic { broker_processor!PayReq1; mark_sent(43) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain2, 66) ->
        atomic { broker_processor!PayReq2; mark_sent(44) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain3, 67) ->
        atomic { broker_processor!PayReq3; mark_sent(45) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain4, 68) ->
        atomic { broker_processor!PayReq4; mark_sent(46) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain5, 69) ->
        atomic { broker_processor!PayReq5; mark_sent(47) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain6, 70) ->
        atomic { broker_processor!PayReq6; mark_sent(48) }
    :: receive_next(processor_broker, gateway_broker, turn, 2, 1, TryAgain7, 71) ->
        atomic { broker_processor!PayReq7; mark_sent(49) }
    :: receive_next(gateway_broker, processor_broker, turn, 2, 0, Thanks, 42) ->
        atomic { broker_processor!Thanks; mark_sent(50) };
        break
    od
}

active proctype PayProcessor() {
    observer_ready;
    do
    :: atomic { broker_processor?PayReq1; mark_received(43) } ->
        if
        :: true ->
expired_msg_recovery:
            atomic { processor_broker!Lost1; mark_sent(51) }
        :: true ->
            atomic { processor_broker!TryAgain1; mark_sent(65) }
        :: true ->
            atomic { processor_broker!Processed1; mark_sent(58) }
        fi
    :: atomic { broker_processor?PayReq2; mark_received(44) } ->
        if
        :: true ->
            atomic { processor_broker!Lost2; mark_sent(52) }
        :: true ->
            atomic { processor_broker!TryAgain2; mark_sent(66) }
        :: true ->
            atomic { processor_broker!Processed2; mark_sent(59) }
        fi
    :: atomic { broker_processor?PayReq3; mark_received(45) } ->
        if
        :: true ->
            atomic { processor_broker!Lost3; mark_sent(53) }
        :: true ->
            atomic { processor_broker!TryAgain3; mark_sent(67) }
        :: true ->
            atomic { processor_broker!Processed3; mark_sent(60) }
        fi
    :: atomic { broker_processor?PayReq4; mark_received(46) } ->
        if
        :: true ->
            atomic { processor_broker!Lost4; mark_sent(54) }
        :: true ->
            atomic { processor_broker!TryAgain4; mark_sent(68) }
        :: true ->
            atomic { processor_broker!Processed4; mark_sent(61) }
        fi
    :: atomic { broker_processor?PayReq5; mark_received(47) } ->
        if
        :: true ->
            atomic { processor_broker!Lost5; mark_sent(55) }
        :: true ->
            atomic { processor_broker!TryAgain5; mark_sent(69) }
        :: true ->
            atomic { processor_broker!Processed5; mark_sent(62) }
        fi
    :: atomic { broker_processor?PayReq6; mark_received(48) } ->
        if
        :: true ->
            atomic { processor_broker!Lost6; mark_sent(56) }
        :: true ->
            atomic { processor_broker!TryAgain6; mark_sent(70) }
        :: true ->
            atomic { processor_broker!Processed6; mark_sent(63) }
        fi
    :: atomic { broker_processor?PayReq7; mark_received(49) } ->
        if
        :: true ->
            atomic { processor_broker!Lost7; mark_sent(57) }
        :: true ->
            atomic { processor_broker!TryAgain7; mark_sent(71) }
        :: true ->
            atomic { processor_broker!Processed7; mark_sent(64) }
        fi
    :: atomic { broker_processor?Thanks; mark_received(50) } -> break
    od
}

ltl MsgDeliveredProperty {
    ([] <> (pending == 0)) || (([] <> receive_phase) && ([] <> !receive_phase))
}
ltl LossDetectionProperty { [] (PayProcessor@expired_msg_recovery -> <> (Client1@recovery_loss_detected)) }
