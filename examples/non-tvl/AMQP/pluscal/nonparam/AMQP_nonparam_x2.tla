---------------- MODULE AMQP_nonparam_x2 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Order == <<"Client1", "Client2", "Client3", "Client4", "Client5", "Client6", "Client7">>
Clients == {Order[i]: i \in DOMAIN Order}
Nodes == Clients \cup {"Gateway", "Broker", "PayProcessor"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm AMQP_nonparam_x2 {
  variables q = [e \in Links |-> <<>>];

  macro Send(who, dst, msg) {
    await Len(q[<<who, dst>>]) < K;
    q[<<who, dst>>] := Append(q[<<who, dst>>], msg);
  }

  macro Receive(who, src, msg) {
    await Len(q[<<src, who>>]) > 0;
    await Head(q[<<src, who>>]) = msg;
    q[<<src, who>>] := Tail(q[<<src, who>>]);
  }

  fair process (Client_Client1 = "Client1") {
  request_Client1:
    Send("Client1", "Gateway", <<"", "PayReq">>);
  ack_Client1:
    Receive("Client1", "Broker", <<"", "Ack">>);
  client_loop_Client1:
    while (TRUE) {
      either {
        Receive("Client1", "Broker", <<"", "Processed">>);
      thanks_Client1:
        Send("Client1", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client1", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client1:
        Send("Client1", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client1", "Broker", <<"", "Ack">>);
      repeated_ack_Client1:
        skip;
      };
    };
  }

  fair process (Client_Client2 = "Client2") {
  request_Client2:
    Send("Client2", "Gateway", <<"", "PayReq">>);
  ack_Client2:
    Receive("Client2", "Broker", <<"", "Ack">>);
  client_loop_Client2:
    while (TRUE) {
      either {
        Receive("Client2", "Broker", <<"", "Processed">>);
      thanks_Client2:
        Send("Client2", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client2", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client2:
        Send("Client2", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client2", "Broker", <<"", "Ack">>);
      repeated_ack_Client2:
        skip;
      };
    };
  }

  fair process (Client_Client3 = "Client3") {
  request_Client3:
    Send("Client3", "Gateway", <<"", "PayReq">>);
  ack_Client3:
    Receive("Client3", "Broker", <<"", "Ack">>);
  client_loop_Client3:
    while (TRUE) {
      either {
        Receive("Client3", "Broker", <<"", "Processed">>);
      thanks_Client3:
        Send("Client3", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client3", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client3:
        Send("Client3", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client3", "Broker", <<"", "Ack">>);
      repeated_ack_Client3:
        skip;
      };
    };
  }

  fair process (Client_Client4 = "Client4") {
  request_Client4:
    Send("Client4", "Gateway", <<"", "PayReq">>);
  ack_Client4:
    Receive("Client4", "Broker", <<"", "Ack">>);
  client_loop_Client4:
    while (TRUE) {
      either {
        Receive("Client4", "Broker", <<"", "Processed">>);
      thanks_Client4:
        Send("Client4", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client4", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client4:
        Send("Client4", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client4", "Broker", <<"", "Ack">>);
      repeated_ack_Client4:
        skip;
      };
    };
  }

  fair process (Client_Client5 = "Client5") {
  request_Client5:
    Send("Client5", "Gateway", <<"", "PayReq">>);
  ack_Client5:
    Receive("Client5", "Broker", <<"", "Ack">>);
  client_loop_Client5:
    while (TRUE) {
      either {
        Receive("Client5", "Broker", <<"", "Processed">>);
      thanks_Client5:
        Send("Client5", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client5", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client5:
        Send("Client5", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client5", "Broker", <<"", "Ack">>);
      repeated_ack_Client5:
        skip;
      };
    };
  }

  fair process (Client_Client6 = "Client6") {
  request_Client6:
    Send("Client6", "Gateway", <<"", "PayReq">>);
  ack_Client6:
    Receive("Client6", "Broker", <<"", "Ack">>);
  client_loop_Client6:
    while (TRUE) {
      either {
        Receive("Client6", "Broker", <<"", "Processed">>);
      thanks_Client6:
        Send("Client6", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client6", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client6:
        Send("Client6", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client6", "Broker", <<"", "Ack">>);
      repeated_ack_Client6:
        skip;
      };
    };
  }

  fair process (Client_Client7 = "Client7") {
  request_Client7:
    Send("Client7", "Gateway", <<"", "PayReq">>);
  ack_Client7:
    Receive("Client7", "Broker", <<"", "Ack">>);
  client_loop_Client7:
    while (TRUE) {
      either {
        Receive("Client7", "Broker", <<"", "Processed">>);
      thanks_Client7:
        Send("Client7", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client7", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client7:
        Send("Client7", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client7", "Broker", <<"", "Ack">>);
      repeated_ack_Client7:
        skip;
      };
    };
  }

  fair process (Gateway_Gateway = "Gateway")
  variables client_Gateway = "", confirmations_Gateway = 0, preferredClient_Gateway = 1;
  {
  gateway_loop_Gateway:
    while (confirmations_Gateway < Len(Order)) {
      either {
        with (c \in Clients) {
          await c = Order[preferredClient_Gateway] \/ q[<<Order[preferredClient_Gateway], "Gateway">>] = <<>>;
          Receive("Gateway", c, <<"", "PayReq">>);
          client_Gateway := c;
          preferredClient_Gateway := (preferredClient_Gateway % Len(Order)) + 1;
        };
      forward_request_Gateway:
        Send("Gateway", "Broker", <<client_Gateway, "PayReq">>);
      } or {
        with (c \in Clients) {
          await c = Order[preferredClient_Gateway] \/ q[<<Order[preferredClient_Gateway], "Gateway">>] = <<>>;
          Receive("Gateway", c, <<"", "Thanks">>);
          preferredClient_Gateway := (preferredClient_Gateway % Len(Order)) + 1;
          confirmations_Gateway := confirmations_Gateway + 1;
        };
      };
    };
  gateway_thanks_Gateway:
    Send("Gateway", "Broker", <<"", "Thanks">>);
  }

  fair process (Broker_Broker = "Broker")
  variables client_Broker = "", kind_Broker = "", preferredSource_Broker = "Gateway";
  {
  broker_loop_Broker:
    while (TRUE) {
      either {
        with (c \in Clients) {
          await preferredSource_Broker = "Gateway" \/ q[<<"PayProcessor", "Broker">>] = <<>>;
          Receive("Broker", "Gateway", <<c, "PayReq">>);
          client_Broker := c;
          preferredSource_Broker := IF preferredSource_Broker = "Gateway" THEN "PayProcessor" ELSE "Gateway";
        };
      processor_request_Broker:
        Send("Broker", "PayProcessor", <<client_Broker, "PayReq">>);
      broker_ack_Broker:
        Send("Broker", client_Broker, <<"", "Ack">>);
      } or {
        with (c \in Clients, k \in {"Lost", "Processed", "TryAgain"}) {
          await preferredSource_Broker = "PayProcessor" \/ q[<<"Gateway", "Broker">>] = <<>>;
          Receive("Broker", "PayProcessor", <<c, k>>);
          client_Broker := c;
          kind_Broker := k;
          preferredSource_Broker := IF preferredSource_Broker = "Gateway" THEN "PayProcessor" ELSE "Gateway";
        };
      broker_reply_Broker:
        if (kind_Broker = "TryAgain") {
          Send("Broker", "PayProcessor", <<client_Broker, "PayReq">>);
        } else {
          Send("Broker", client_Broker, <<"", kind_Broker>>);
        };
      } or {
        await preferredSource_Broker = "Gateway" \/ q[<<"PayProcessor", "Broker">>] = <<>>;
        Receive("Broker", "Gateway", <<"", "Thanks">>);
      processor_thanks_Broker:
        Send("Broker", "PayProcessor", <<"", "Thanks">>);
        goto Done;
      };
    };
  }

  fair process (PayProcessor_PayProcessor = "PayProcessor")
  variables client_PayProcessor = "";
  {
  processor_loop_PayProcessor:
    while (TRUE) {
      either {
        with (c \in Clients) {
          Receive("PayProcessor", "Broker", <<c, "PayReq">>);
          client_PayProcessor := c;
        };
      processor_choose_PayProcessor:
        either {
        expired_msg_recovery_PayProcessor:
          Send("PayProcessor", "Broker", <<client_PayProcessor, "Lost">>);
        } or {
        retry_PayProcessor:
          Send("PayProcessor", "Broker", <<client_PayProcessor, "TryAgain">>);
        } or {
        processed_PayProcessor:
          Send("PayProcessor", "Broker", <<client_PayProcessor, "Processed">>);
        };
      } or {
        Receive("PayProcessor", "Broker", <<"", "Thanks">>);
        goto Done;
      };
    };
  }

} *)


MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))

LossDetectionProperty ==
  (pc["PayProcessor"] = "expired_msg_recovery_PayProcessor" /\ client_PayProcessor = "Client1")
    ~> (pc["Client1"] = "recovery_loss_detected_Client1")

=============================================================================
