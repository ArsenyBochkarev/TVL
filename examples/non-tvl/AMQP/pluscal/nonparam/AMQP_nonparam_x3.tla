---------------- MODULE AMQP_nonparam_x3 ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Order == <<"Client1", "Client2", "Client3", "Client4", "Client5", "Client6", "Client7", "Client8", "Client9", "Client10", "Client11", "Client12">>
Clients == {Order[i]: i \in DOMAIN Order}
Nodes == Clients \cup {"Gateway", "Broker", "PayProcessor"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm AMQP_nonparam_x3 {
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

  fair process (Client_Client8 = "Client8") {
  request_Client8:
    Send("Client8", "Gateway", <<"", "PayReq">>);
  ack_Client8:
    Receive("Client8", "Broker", <<"", "Ack">>);
  client_loop_Client8:
    while (TRUE) {
      either {
        Receive("Client8", "Broker", <<"", "Processed">>);
      thanks_Client8:
        Send("Client8", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client8", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client8:
        Send("Client8", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client8", "Broker", <<"", "Ack">>);
      repeated_ack_Client8:
        skip;
      };
    };
  }

  fair process (Client_Client9 = "Client9") {
  request_Client9:
    Send("Client9", "Gateway", <<"", "PayReq">>);
  ack_Client9:
    Receive("Client9", "Broker", <<"", "Ack">>);
  client_loop_Client9:
    while (TRUE) {
      either {
        Receive("Client9", "Broker", <<"", "Processed">>);
      thanks_Client9:
        Send("Client9", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client9", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client9:
        Send("Client9", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client9", "Broker", <<"", "Ack">>);
      repeated_ack_Client9:
        skip;
      };
    };
  }

  fair process (Client_Client10 = "Client10") {
  request_Client10:
    Send("Client10", "Gateway", <<"", "PayReq">>);
  ack_Client10:
    Receive("Client10", "Broker", <<"", "Ack">>);
  client_loop_Client10:
    while (TRUE) {
      either {
        Receive("Client10", "Broker", <<"", "Processed">>);
      thanks_Client10:
        Send("Client10", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client10", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client10:
        Send("Client10", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client10", "Broker", <<"", "Ack">>);
      repeated_ack_Client10:
        skip;
      };
    };
  }

  fair process (Client_Client11 = "Client11") {
  request_Client11:
    Send("Client11", "Gateway", <<"", "PayReq">>);
  ack_Client11:
    Receive("Client11", "Broker", <<"", "Ack">>);
  client_loop_Client11:
    while (TRUE) {
      either {
        Receive("Client11", "Broker", <<"", "Processed">>);
      thanks_Client11:
        Send("Client11", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client11", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client11:
        Send("Client11", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client11", "Broker", <<"", "Ack">>);
      repeated_ack_Client11:
        skip;
      };
    };
  }

  fair process (Client_Client12 = "Client12") {
  request_Client12:
    Send("Client12", "Gateway", <<"", "PayReq">>);
  ack_Client12:
    Receive("Client12", "Broker", <<"", "Ack">>);
  client_loop_Client12:
    while (TRUE) {
      either {
        Receive("Client12", "Broker", <<"", "Processed">>);
      thanks_Client12:
        Send("Client12", "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive("Client12", "Broker", <<"", "Lost">>);
      recovery_loss_detected_Client12:
        Send("Client12", "Gateway", <<"", "PayReq">>);
      } or {
        Receive("Client12", "Broker", <<"", "Ack">>);
      repeated_ack_Client12:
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
