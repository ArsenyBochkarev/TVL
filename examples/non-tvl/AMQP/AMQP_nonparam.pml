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

mtype = { PayReq, Ack, Processed, Lost, Thanks,
          PayReq1, PayReq2, Lost1, Lost2,
          TryAgain1, TryAgain2, Processed1, Processed2 };
chan client1_gateway = [K] of { mtype };
chan client2_gateway = [K] of { mtype };
chan broker_client1 = [K] of { mtype };
chan broker_client2 = [K] of { mtype };
chan gateway_broker = [K] of { mtype };
chan broker_processor = [K] of { mtype };
chan processor_broker = [K] of { mtype };

active proctype Client1() {
    observer_ready;
    atomic { client1_gateway!PayReq; mark_sent(0) };
    atomic { broker_client1?Ack; mark_received(4) };
    do
    :: atomic { broker_client1?Processed; mark_received(6) } ->
        atomic { client1_gateway!Thanks; mark_sent(2) };
        break
    :: atomic { broker_client1?Lost; mark_received(8) } ->
recovery_loss_detected:
        atomic { client1_gateway!PayReq; mark_sent(0) }
    :: atomic { broker_client1?Ack; mark_received(4) } -> skip
    od
}

active proctype Client2() {
    observer_ready;
    atomic { client2_gateway!PayReq; mark_sent(1) };
    atomic { broker_client2?Ack; mark_received(5) };
    do
    :: atomic { broker_client2?Processed; mark_received(7) } ->
        atomic { client2_gateway!Thanks; mark_sent(3) };
        break
    :: atomic { broker_client2?Lost; mark_received(9) } ->
        atomic { client2_gateway!PayReq; mark_sent(1) }
    :: atomic { broker_client2?Ack; mark_received(5) } -> skip
    od
}

active proctype Gateway() {
    observer_ready;
    byte confirmations;
    if
    :: atomic { client1_gateway?PayReq; mark_received(0) } ->
        atomic { gateway_broker!PayReq1; mark_sent(10) }
    :: atomic { client2_gateway?PayReq; mark_received(1) } ->
        atomic { gateway_broker!PayReq2; mark_sent(11) }
    fi;
    do
    :: confirmations == 2 -> break
    :: confirmations < 2 ->
        if
        :: atomic { client1_gateway?Thanks; mark_received(2) }
        :: atomic { client2_gateway?Thanks; mark_received(3) }
        fi;
        confirmations++
    od;
    atomic { gateway_broker!Thanks; mark_sent(12) }
}

active proctype Broker() {
    observer_ready;
    if
    :: atomic { gateway_broker?PayReq1; mark_received(10) } ->
        atomic { broker_processor!PayReq1; mark_sent(13) };
        atomic { broker_client1!Ack; mark_sent(4) }
    :: atomic { gateway_broker?PayReq2; mark_received(11) } ->
        atomic { broker_processor!PayReq2; mark_sent(14) };
        atomic { broker_client2!Ack; mark_sent(5) }
    fi;
    do
    :: atomic { processor_broker?Lost1; mark_received(16) } ->
        atomic { broker_client1!Lost; mark_sent(8) }
    :: atomic { processor_broker?Lost2; mark_received(17) } ->
        atomic { broker_client2!Lost; mark_sent(9) }
    :: atomic { processor_broker?Processed1; mark_received(18) } ->
        atomic { broker_client1!Processed; mark_sent(6) }
    :: atomic { processor_broker?Processed2; mark_received(19) } ->
        atomic { broker_client2!Processed; mark_sent(7) }
    :: atomic { processor_broker?TryAgain1; mark_received(20) } ->
        atomic { broker_processor!PayReq1; mark_sent(13) }
    :: atomic { processor_broker?TryAgain2; mark_received(21) } ->
        atomic { broker_processor!PayReq2; mark_sent(14) }
    :: atomic { gateway_broker?Thanks; mark_received(12) } ->
        atomic { broker_processor!Thanks; mark_sent(15) }
    od
}

active proctype PayProcessor() {
    observer_ready;
    do
    :: atomic { broker_processor?PayReq1; mark_received(13) } ->
        if
        :: true ->
expired_msg_recovery:
            atomic { processor_broker!Lost1; mark_sent(16) }
        :: true ->
            atomic { processor_broker!TryAgain1; mark_sent(20) }
        :: true ->
            atomic { processor_broker!Processed1; mark_sent(18) }
        fi
    :: atomic { broker_processor?PayReq2; mark_received(14) } ->
        if
        :: true ->
            atomic { processor_broker!Lost2; mark_sent(17) }
        :: true ->
            atomic { processor_broker!TryAgain2; mark_sent(21) }
        :: true ->
            atomic { processor_broker!Processed2; mark_sent(19) }
        fi
    :: atomic { broker_processor?Thanks; mark_received(15) } -> break
    od
}

// Queue delivery holds if the selected backlog empties repeatedly or receives continue forever
ltl MsgDeliveredProperty {
    ([] <> (pending == 0)) || (([] <> receive_phase) && ([] <> !receive_phase))
}
ltl LossDetectionProperty { [] (PayProcessor@expired_msg_recovery -> <> (Client1@recovery_loss_detected)) }
