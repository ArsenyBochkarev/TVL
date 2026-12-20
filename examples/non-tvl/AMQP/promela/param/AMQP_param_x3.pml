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

mtype = { PayReq, Ack, Processed, Lost, TryAgain, Thanks };
chan client_gateway[N] = [K] of { mtype };
chan broker_client[N] = [K] of { mtype };
chan gateway_broker = [K] of { mtype, byte };
chan broker_processor = [K] of { mtype, byte };
chan processor_broker = [K] of { mtype, byte };

proctype Client(byte id) {
    observer_ready;
    atomic { client_gateway[id]!PayReq; mark_sent(id) };
    atomic { broker_client[id]?Ack; mark_received(24 + id) };
    do
    :: atomic { broker_client[id]?Processed; mark_received(36 + id) } ->
        atomic { client_gateway[id]!Thanks; mark_sent(12 + id) };
        break
    :: atomic { broker_client[id]?Lost; mark_received(48 + id) } ->
recovery_loss_detected:
        atomic { client_gateway[id]!PayReq; mark_sent(id) }
    :: atomic { broker_client[id]?Ack; mark_received(24 + id) } -> skip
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

inline receive_next_tagged(inbox, other, turn, side, msg, client, key) {
    atomic {
        (turn == side || len(other) == 0) && inbox?[msg,client] ->
        inbox?msg,client;
        mark_received(key);
        turn = !turn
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
            atomic { gateway_broker!PayReq,0; mark_sent(60) }
        :: receive_next(client_gateway[0], client_gateway[turn], turn, N, 0, Thanks, 12) ->
            confirmations++
        :: receive_next(client_gateway[1], client_gateway[turn], turn, N, 1, PayReq, 1) ->
            atomic { gateway_broker!PayReq,1; mark_sent(61) }
        :: receive_next(client_gateway[1], client_gateway[turn], turn, N, 1, Thanks, 13) ->
            confirmations++
        :: receive_next(client_gateway[2], client_gateway[turn], turn, N, 2, PayReq, 2) ->
            atomic { gateway_broker!PayReq,2; mark_sent(62) }
        :: receive_next(client_gateway[2], client_gateway[turn], turn, N, 2, Thanks, 14) ->
            confirmations++
        :: receive_next(client_gateway[3], client_gateway[turn], turn, N, 3, PayReq, 3) ->
            atomic { gateway_broker!PayReq,3; mark_sent(63) }
        :: receive_next(client_gateway[3], client_gateway[turn], turn, N, 3, Thanks, 15) ->
            confirmations++
        :: receive_next(client_gateway[4], client_gateway[turn], turn, N, 4, PayReq, 4) ->
            atomic { gateway_broker!PayReq,4; mark_sent(64) }
        :: receive_next(client_gateway[4], client_gateway[turn], turn, N, 4, Thanks, 16) ->
            confirmations++
        :: receive_next(client_gateway[5], client_gateway[turn], turn, N, 5, PayReq, 5) ->
            atomic { gateway_broker!PayReq,5; mark_sent(65) }
        :: receive_next(client_gateway[5], client_gateway[turn], turn, N, 5, Thanks, 17) ->
            confirmations++
        :: receive_next(client_gateway[6], client_gateway[turn], turn, N, 6, PayReq, 6) ->
            atomic { gateway_broker!PayReq,6; mark_sent(66) }
        :: receive_next(client_gateway[6], client_gateway[turn], turn, N, 6, Thanks, 18) ->
            confirmations++
        :: receive_next(client_gateway[7], client_gateway[turn], turn, N, 7, PayReq, 7) ->
            atomic { gateway_broker!PayReq,7; mark_sent(67) }
        :: receive_next(client_gateway[7], client_gateway[turn], turn, N, 7, Thanks, 19) ->
            confirmations++
        :: receive_next(client_gateway[8], client_gateway[turn], turn, N, 8, PayReq, 8) ->
            atomic { gateway_broker!PayReq,8; mark_sent(68) }
        :: receive_next(client_gateway[8], client_gateway[turn], turn, N, 8, Thanks, 20) ->
            confirmations++
        :: receive_next(client_gateway[9], client_gateway[turn], turn, N, 9, PayReq, 9) ->
            atomic { gateway_broker!PayReq,9; mark_sent(69) }
        :: receive_next(client_gateway[9], client_gateway[turn], turn, N, 9, Thanks, 21) ->
            confirmations++
        :: receive_next(client_gateway[10], client_gateway[turn], turn, N, 10, PayReq, 10) ->
            atomic { gateway_broker!PayReq,10; mark_sent(70) }
        :: receive_next(client_gateway[10], client_gateway[turn], turn, N, 10, Thanks, 22) ->
            confirmations++
        :: receive_next(client_gateway[11], client_gateway[turn], turn, N, 11, PayReq, 11) ->
            atomic { gateway_broker!PayReq,11; mark_sent(71) }
        :: receive_next(client_gateway[11], client_gateway[turn], turn, N, 11, Thanks, 23) ->
            confirmations++
        fi
    :: else -> break
    od;
    atomic { gateway_broker!Thanks,0; mark_sent(72) }
}

active proctype Broker() {
    byte client;
    bit turn;
    observer_ready;
    do
    :: receive_next_tagged(gateway_broker, processor_broker, turn, 0, PayReq, client, 60 + client) ->
        atomic { broker_processor!PayReq,client; mark_sent(73 + client) };
        atomic { broker_client[client]!Ack; mark_sent(24 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, Lost, client, 86 + client) ->
        atomic { broker_client[client]!Lost; mark_sent(48 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, Processed, client, 98 + client) ->
        atomic { broker_client[client]!Processed; mark_sent(36 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, TryAgain, client, 110 + client) ->
        atomic { broker_processor!PayReq,client; mark_sent(73 + client) }
    :: receive_next_tagged(gateway_broker, processor_broker, turn, 0, Thanks, 0, 72) ->
        atomic { broker_processor!Thanks,0; mark_sent(85) };
        break
    od
}

active proctype PayProcessor() {
    observer_ready;
    byte client;
    do
    :: atomic { broker_processor?PayReq,client; mark_received(73 + client) } ->
        if
        :: true ->
expired_msg_recovery:
            atomic { processor_broker!Lost,client; mark_sent(86 + client) }
        :: true ->
            atomic { processor_broker!TryAgain,client; mark_sent(110 + client) }
        :: true ->
            atomic { processor_broker!Processed,client; mark_sent(98 + client) }
        fi
    :: atomic { broker_processor?Thanks,0; mark_received(85) } -> break
    od
}

pid first_client;
init {
    atomic {
        first_client = run Client(0);
        run Client(1);
        run Client(2);
        run Client(3);
        run Client(4);
        run Client(5);
        run Client(6);
        run Client(7);
        run Client(8);
        run Client(9);
        run Client(10);
        run Client(11)
    }
}

ltl MsgDeliveredProperty {
    ([] <> (pending == 0)) || (([] <> receive_phase) && ([] <> !receive_phase))
}
ltl LossDetectionProperty { [] ((PayProcessor@expired_msg_recovery && PayProcessor:client == 0) -> <> (Client[first_client]@recovery_loss_detected)) }
