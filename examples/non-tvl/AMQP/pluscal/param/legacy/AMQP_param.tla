---------------- MODULE AMQP_param ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == {"Client1", "Client2", "Gateway", "Broker", "PayProcessor"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm AMQP_param {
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

  fair process (Client \in {"Client1", "Client2"}) {
  request:
    Send(self, "Gateway", <<"", "PayReq">>);
  ack:
    Receive(self, "Broker", <<"", "Ack">>);
  client_loop:
    while (TRUE) {
      either {
        Receive(self, "Broker", <<"", "Processed">>);
      thanks:
        Send(self, "Gateway", <<"", "Thanks">>);
        goto Done;
      } or {
        Receive(self, "Broker", <<"", "Lost">>);
      recovery_loss_detected:
        Send(self, "Gateway", <<"", "PayReq">>);
      } or {
        Receive(self, "Broker", <<"", "Ack">>);
      repeated_ack:
        skip;
      };
    };
  }

  fair process (Gateway \in {"Gateway"})
  variables gatewayClient = "", confirmations = 0, preferredClient = "Client1";
  {
  gateway_loop:
    while (confirmations < 2) {
      either {
        with (c \in {"Client1", "Client2"}) {
          await c = preferredClient \/ q[<<preferredClient, self>>] = <<>>;
          Receive(self, c, <<"", "PayReq">>);
          gatewayClient := c;
          preferredClient := IF preferredClient = "Client1" THEN "Client2" ELSE "Client1";
        };
      forward_request:
        Send(self, "Broker", <<gatewayClient, "PayReq">>);
      } or {
        with (c \in {"Client1", "Client2"}) {
          await c = preferredClient \/ q[<<preferredClient, self>>] = <<>>;
          Receive(self, c, <<"", "Thanks">>);
          preferredClient := IF preferredClient = "Client1" THEN "Client2" ELSE "Client1";
          confirmations := confirmations + 1;
        };
      };
    };
  gateway_thanks:
    Send(self, "Broker", <<"", "Thanks">>);
  }

  fair process (Broker \in {"Broker"})
  variables brokerClient = "", kind = "", preferredSource = "Gateway";
  {
  broker_loop:
    while (TRUE) {
      either {
        with (c \in {"Client1", "Client2"}) {
          await preferredSource = "Gateway" \/ q[<<"PayProcessor", self>>] = <<>>;
          Receive(self, "Gateway", <<c, "PayReq">>);
          brokerClient := c;
          preferredSource := IF preferredSource = "Gateway" THEN "PayProcessor" ELSE "Gateway";
        };
      processor_request:
        Send(self, "PayProcessor", <<brokerClient, "PayReq">>);
      broker_ack:
        Send(self, brokerClient, <<"", "Ack">>);
      } or {
        with (c \in {"Client1", "Client2"}, k \in {"Lost", "Processed", "TryAgain"}) {
          await preferredSource = "PayProcessor" \/ q[<<"Gateway", self>>] = <<>>;
          Receive(self, "PayProcessor", <<c, k>>);
          brokerClient := c;
          kind := k;
          preferredSource := IF preferredSource = "Gateway" THEN "PayProcessor" ELSE "Gateway";
        };
      broker_reply:
        if (kind = "TryAgain") {
          Send(self, "PayProcessor", <<brokerClient, "PayReq">>);
        } else {
          Send(self, brokerClient, <<"", kind>>);
        };
      } or {
        await preferredSource = "Gateway" \/ q[<<"PayProcessor", self>>] = <<>>;
        Receive(self, "Gateway", <<"", "Thanks">>);
      processor_thanks:
        Send(self, "PayProcessor", <<"", "Thanks">>);
        goto Done;
      };
    };
  }

  fair process (PayProcessor \in {"PayProcessor"})
  variables client = "";
  {
  processor_loop:
    while (TRUE) {
      either {
        with (c \in {"Client1", "Client2"}) {
          Receive(self, "Broker", <<c, "PayReq">>);
          client := c;
        };
      processor_choose:
        either {
        expired_msg_recovery:
          Send(self, "Broker", <<client, "Lost">>);
        } or {
        retry:
          Send(self, "Broker", <<client, "TryAgain">>);
        } or {
        processed:
          Send(self, "Broker", <<client, "Processed">>);
        };
      } or {
        Receive(self, "Broker", <<"", "Thanks">>);
        goto Done;
      };
    };
  }
} *)

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))

LossDetectionProperty ==
  (pc["PayProcessor"] = "expired_msg_recovery" /\ client["PayProcessor"] = "Client1")
    ~> (pc["Client1"] = "recovery_loss_detected")

=============================================================================
