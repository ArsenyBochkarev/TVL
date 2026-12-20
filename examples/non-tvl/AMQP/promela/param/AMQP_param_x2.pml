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

mtype = { PayReq, Ack, Processed, Lost, TryAgain, Thanks };
chan client_gateway[N] = [K] of { mtype };
chan broker_client[N] = [K] of { mtype };
chan gateway_broker = [K] of { mtype, byte };
chan broker_processor = [K] of { mtype, byte };
chan processor_broker = [K] of { mtype, byte };

proctype Client(byte id) {
    observer_ready;
    atomic { client_gateway[id]!PayReq; mark_sent(id) };
    atomic { broker_client[id]?Ack; mark_received(14 + id) };
    do
    :: atomic { broker_client[id]?Processed; mark_received(21 + id) } ->
        atomic { client_gateway[id]!Thanks; mark_sent(7 + id) };
        break
    :: atomic { broker_client[id]?Lost; mark_received(28 + id) } ->
recovery_loss_detected:
        atomic { client_gateway[id]!PayReq; mark_sent(id) }
    :: atomic { broker_client[id]?Ack; mark_received(14 + id) } -> skip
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
            atomic { gateway_broker!PayReq,0; mark_sent(35) }
        :: receive_next(client_gateway[0], client_gateway[turn], turn, N, 0, Thanks, 7) ->
            confirmations++
        :: receive_next(client_gateway[1], client_gateway[turn], turn, N, 1, PayReq, 1) ->
            atomic { gateway_broker!PayReq,1; mark_sent(36) }
        :: receive_next(client_gateway[1], client_gateway[turn], turn, N, 1, Thanks, 8) ->
            confirmations++
        :: receive_next(client_gateway[2], client_gateway[turn], turn, N, 2, PayReq, 2) ->
            atomic { gateway_broker!PayReq,2; mark_sent(37) }
        :: receive_next(client_gateway[2], client_gateway[turn], turn, N, 2, Thanks, 9) ->
            confirmations++
        :: receive_next(client_gateway[3], client_gateway[turn], turn, N, 3, PayReq, 3) ->
            atomic { gateway_broker!PayReq,3; mark_sent(38) }
        :: receive_next(client_gateway[3], client_gateway[turn], turn, N, 3, Thanks, 10) ->
            confirmations++
        :: receive_next(client_gateway[4], client_gateway[turn], turn, N, 4, PayReq, 4) ->
            atomic { gateway_broker!PayReq,4; mark_sent(39) }
        :: receive_next(client_gateway[4], client_gateway[turn], turn, N, 4, Thanks, 11) ->
            confirmations++
        :: receive_next(client_gateway[5], client_gateway[turn], turn, N, 5, PayReq, 5) ->
            atomic { gateway_broker!PayReq,5; mark_sent(40) }
        :: receive_next(client_gateway[5], client_gateway[turn], turn, N, 5, Thanks, 12) ->
            confirmations++
        :: receive_next(client_gateway[6], client_gateway[turn], turn, N, 6, PayReq, 6) ->
            atomic { gateway_broker!PayReq,6; mark_sent(41) }
        :: receive_next(client_gateway[6], client_gateway[turn], turn, N, 6, Thanks, 13) ->
            confirmations++
        fi
    :: else -> break
    od;
    atomic { gateway_broker!Thanks,0; mark_sent(42) }
}

active proctype Broker() {
    byte client;
    bit turn;
    observer_ready;
    do
    :: receive_next_tagged(gateway_broker, processor_broker, turn, 0, PayReq, client, 35 + client) ->
        atomic { broker_processor!PayReq,client; mark_sent(43 + client) };
        atomic { broker_client[client]!Ack; mark_sent(14 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, Lost, client, 51 + client) ->
        atomic { broker_client[client]!Lost; mark_sent(28 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, Processed, client, 58 + client) ->
        atomic { broker_client[client]!Processed; mark_sent(21 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, TryAgain, client, 65 + client) ->
        atomic { broker_processor!PayReq,client; mark_sent(43 + client) }
    :: receive_next_tagged(gateway_broker, processor_broker, turn, 0, Thanks, 0, 42) ->
        atomic { broker_processor!Thanks,0; mark_sent(50) };
        break
    od
}

active proctype PayProcessor() {
    observer_ready;
    byte client;
    do
    :: atomic { broker_processor?PayReq,client; mark_received(43 + client) } ->
        if
        :: true ->
expired_msg_recovery:
            atomic { processor_broker!Lost,client; mark_sent(51 + client) }
        :: true ->
            atomic { processor_broker!TryAgain,client; mark_sent(65 + client) }
        :: true ->
            atomic { processor_broker!Processed,client; mark_sent(58 + client) }
        fi
    :: atomic { broker_processor?Thanks,0; mark_received(50) } -> break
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
        run Client(6)
    }
}

ltl MsgDeliveredProperty {
    ([] <> (pending == 0)) || (([] <> receive_phase) && ([] <> !receive_phase))
}
ltl LossDetectionProperty { [] ((PayProcessor@expired_msg_recovery && PayProcessor:client == 0) -> <> (Client[first_client]@recovery_loss_detected)) }
