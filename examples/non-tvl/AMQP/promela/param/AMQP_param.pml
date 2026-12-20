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
        select (pair : 0 .. 21);
        observer_ready = true
    }
}

#ifndef K
#define K 20
#endif

mtype = { PayReq, Ack, Processed, Lost, TryAgain, Thanks };
chan client_gateway[2] = [K] of { mtype };
chan broker_client[2] = [K] of { mtype };
chan gateway_broker = [K] of { mtype, byte };
chan broker_processor = [K] of { mtype, byte };
chan processor_broker = [K] of { mtype, byte };

proctype Client(byte id) {
    observer_ready;
    atomic { client_gateway[id]!PayReq; mark_sent(id) };
    atomic { broker_client[id]?Ack; mark_received(4 + id) };
    do
    :: atomic { broker_client[id]?Processed; mark_received(6 + id) } ->
        atomic { client_gateway[id]!Thanks; mark_sent(2 + id) };
        break
    :: atomic { broker_client[id]?Lost; mark_received(8 + id) } ->
recovery_loss_detected:
        atomic { client_gateway[id]!PayReq; mark_sent(id) }
    :: atomic { broker_client[id]?Ack; mark_received(4 + id) } -> skip
    od
}

// Alternate priority between inputs, taking the available input when the other queue is empty
inline receive_next(inbox, other, turn, side, msg, key) {
    atomic {
        (turn == side || len(other) == 0) && inbox?[msg] ->
        inbox?msg;
        mark_received(key);
        turn = !turn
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
    bit turn;
    observer_ready;
    do
    :: confirmations < 2 ->
        if
        :: receive_next(client_gateway[0], client_gateway[1], turn, 0, PayReq, 0) ->
            atomic { gateway_broker!PayReq,0; mark_sent(10) }
        :: receive_next(client_gateway[0], client_gateway[1], turn, 0, Thanks, 2) ->
            confirmations++
        :: receive_next(client_gateway[1], client_gateway[0], turn, 1, PayReq, 1) ->
            atomic { gateway_broker!PayReq,1; mark_sent(11) }
        :: receive_next(client_gateway[1], client_gateway[0], turn, 1, Thanks, 3) ->
            confirmations++
        fi
    :: else -> break
    od;
    atomic { gateway_broker!Thanks,0; mark_sent(12) }
}

active proctype Broker() {
    byte client;
    bit turn;
    observer_ready;
    do
    :: receive_next_tagged(gateway_broker, processor_broker, turn, 0, PayReq, client, 10 + client) ->
        atomic { broker_processor!PayReq,client; mark_sent(13 + client) };
        atomic { broker_client[client]!Ack; mark_sent(4 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, Lost, client, 16 + client) ->
        atomic { broker_client[client]!Lost; mark_sent(8 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, Processed, client, 18 + client) ->
        atomic { broker_client[client]!Processed; mark_sent(6 + client) }
    :: receive_next_tagged(processor_broker, gateway_broker, turn, 1, TryAgain, client, 20 + client) ->
        atomic { broker_processor!PayReq,client; mark_sent(13 + client) }
    :: receive_next_tagged(gateway_broker, processor_broker, turn, 0, Thanks, 0, 12) ->
        atomic { broker_processor!Thanks,0; mark_sent(15) };
        break
    od
}

active proctype PayProcessor() {
    observer_ready;
    byte client;
    do
    :: atomic { broker_processor?PayReq,client; mark_received(13 + client) } ->
        if
        :: true ->
expired_msg_recovery:
            atomic { processor_broker!Lost,client; mark_sent(16 + client) }
        :: true ->
            atomic { processor_broker!TryAgain,client; mark_sent(20 + client) }
        :: true ->
            atomic { processor_broker!Processed,client; mark_sent(18 + client) }
        fi
    :: atomic { broker_processor?Thanks,0; mark_received(15) } -> break
    od
}

pid first_client;
init {
    atomic {
        first_client = run Client(0);
        run Client(1)
    }
}

// queue delivery holds if the selected backlog empties repeatedly or receives continue forever
ltl MsgDeliveredProperty {
    ([] <> (pending == 0)) || (([] <> receive_phase) && ([] <> !receive_phase))
}
ltl LossDetectionProperty { [] ((PayProcessor@expired_msg_recovery && PayProcessor:client == 0) -> <> (Client[first_client]@recovery_loss_detected)) }
