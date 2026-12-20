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
\* BEGIN TRANSLATION (chksum(pcal) = "78618c98" /\ chksum(tla) = "cacd8af0")
VARIABLES pc, q, gatewayClient, confirmations, preferredClient, brokerClient, 
          kind, preferredSource, client

vars == << pc, q, gatewayClient, confirmations, preferredClient, brokerClient, 
           kind, preferredSource, client >>

ProcSet == ({"Client1", "Client2"}) \cup ({"Gateway"}) \cup ({"Broker"}) \cup ({"PayProcessor"})

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Gateway *)
        /\ gatewayClient = [self \in {"Gateway"} |-> ""]
        /\ confirmations = [self \in {"Gateway"} |-> 0]
        /\ preferredClient = [self \in {"Gateway"} |-> "Client1"]
        (* Process Broker *)
        /\ brokerClient = [self \in {"Broker"} |-> ""]
        /\ kind = [self \in {"Broker"} |-> ""]
        /\ preferredSource = [self \in {"Broker"} |-> "Gateway"]
        (* Process PayProcessor *)
        /\ client = [self \in {"PayProcessor"} |-> ""]
        /\ pc = [self \in ProcSet |-> CASE self \in {"Client1", "Client2"} -> "request"
                                        [] self \in {"Gateway"} -> "gateway_loop"
                                        [] self \in {"Broker"} -> "broker_loop"
                                        [] self \in {"PayProcessor"} -> "processor_loop"]

request(self) == /\ pc[self] = "request"
                 /\ Len(q[<<self, "Gateway">>]) < K
                 /\ q' = [q EXCEPT ![<<self, "Gateway">>] = Append(q[<<self, "Gateway">>], (<<"", "PayReq">>))]
                 /\ pc' = [pc EXCEPT ![self] = "ack"]
                 /\ UNCHANGED << gatewayClient, confirmations, preferredClient, 
                                 brokerClient, kind, preferredSource, client >>

ack(self) == /\ pc[self] = "ack"
             /\ Len(q[<<"Broker", self>>]) > 0
             /\ Head(q[<<"Broker", self>>]) = (<<"", "Ack">>)
             /\ q' = [q EXCEPT ![<<"Broker", self>>] = Tail(q[<<"Broker", self>>])]
             /\ pc' = [pc EXCEPT ![self] = "client_loop"]
             /\ UNCHANGED << gatewayClient, confirmations, preferredClient, 
                             brokerClient, kind, preferredSource, client >>

client_loop(self) == /\ pc[self] = "client_loop"
                     /\ \/ /\ Len(q[<<"Broker", self>>]) > 0
                           /\ Head(q[<<"Broker", self>>]) = (<<"", "Processed">>)
                           /\ q' = [q EXCEPT ![<<"Broker", self>>] = Tail(q[<<"Broker", self>>])]
                           /\ pc' = [pc EXCEPT ![self] = "thanks"]
                        \/ /\ Len(q[<<"Broker", self>>]) > 0
                           /\ Head(q[<<"Broker", self>>]) = (<<"", "Lost">>)
                           /\ q' = [q EXCEPT ![<<"Broker", self>>] = Tail(q[<<"Broker", self>>])]
                           /\ pc' = [pc EXCEPT ![self] = "recovery_loss_detected"]
                        \/ /\ Len(q[<<"Broker", self>>]) > 0
                           /\ Head(q[<<"Broker", self>>]) = (<<"", "Ack">>)
                           /\ q' = [q EXCEPT ![<<"Broker", self>>] = Tail(q[<<"Broker", self>>])]
                           /\ pc' = [pc EXCEPT ![self] = "repeated_ack"]
                     /\ UNCHANGED << gatewayClient, confirmations, 
                                     preferredClient, brokerClient, kind, 
                                     preferredSource, client >>

thanks(self) == /\ pc[self] = "thanks"
                /\ Len(q[<<self, "Gateway">>]) < K
                /\ q' = [q EXCEPT ![<<self, "Gateway">>] = Append(q[<<self, "Gateway">>], (<<"", "Thanks">>))]
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << gatewayClient, confirmations, preferredClient, 
                                brokerClient, kind, preferredSource, client >>

recovery_loss_detected(self) == /\ pc[self] = "recovery_loss_detected"
                                /\ Len(q[<<self, "Gateway">>]) < K
                                /\ q' = [q EXCEPT ![<<self, "Gateway">>] = Append(q[<<self, "Gateway">>], (<<"", "PayReq">>))]
                                /\ pc' = [pc EXCEPT ![self] = "client_loop"]
                                /\ UNCHANGED << gatewayClient, confirmations, 
                                                preferredClient, brokerClient, 
                                                kind, preferredSource, client >>

repeated_ack(self) == /\ pc[self] = "repeated_ack"
                      /\ TRUE
                      /\ pc' = [pc EXCEPT ![self] = "client_loop"]
                      /\ UNCHANGED << q, gatewayClient, confirmations, 
                                      preferredClient, brokerClient, kind, 
                                      preferredSource, client >>

Client(self) == request(self) \/ ack(self) \/ client_loop(self)
                   \/ thanks(self) \/ recovery_loss_detected(self)
                   \/ repeated_ack(self)

gateway_loop(self) == /\ pc[self] = "gateway_loop"
                      /\ IF confirmations[self] < 2
                            THEN /\ \/ /\ \E c \in {"Client1", "Client2"}:
                                            /\ c = preferredClient[self] \/ q[<<preferredClient[self], self>>] = <<>>
                                            /\ Len(q[<<c, self>>]) > 0
                                            /\ Head(q[<<c, self>>]) = (<<"", "PayReq">>)
                                            /\ q' = [q EXCEPT ![<<c, self>>] = Tail(q[<<c, self>>])]
                                            /\ gatewayClient' = [gatewayClient EXCEPT ![self] = c]
                                            /\ preferredClient' = [preferredClient EXCEPT ![self] = IF preferredClient[self] = "Client1" THEN "Client2" ELSE "Client1"]
                                       /\ pc' = [pc EXCEPT ![self] = "forward_request"]
                                       /\ UNCHANGED confirmations
                                    \/ /\ \E c \in {"Client1", "Client2"}:
                                            /\ c = preferredClient[self] \/ q[<<preferredClient[self], self>>] = <<>>
                                            /\ Len(q[<<c, self>>]) > 0
                                            /\ Head(q[<<c, self>>]) = (<<"", "Thanks">>)
                                            /\ q' = [q EXCEPT ![<<c, self>>] = Tail(q[<<c, self>>])]
                                            /\ preferredClient' = [preferredClient EXCEPT ![self] = IF preferredClient[self] = "Client1" THEN "Client2" ELSE "Client1"]
                                            /\ confirmations' = [confirmations EXCEPT ![self] = confirmations[self] + 1]
                                       /\ pc' = [pc EXCEPT ![self] = "gateway_loop"]
                                       /\ UNCHANGED gatewayClient
                            ELSE /\ pc' = [pc EXCEPT ![self] = "gateway_thanks"]
                                 /\ UNCHANGED << q, gatewayClient, 
                                                 confirmations, 
                                                 preferredClient >>
                      /\ UNCHANGED << brokerClient, kind, preferredSource, 
                                      client >>

forward_request(self) == /\ pc[self] = "forward_request"
                         /\ Len(q[<<self, "Broker">>]) < K
                         /\ q' = [q EXCEPT ![<<self, "Broker">>] = Append(q[<<self, "Broker">>], (<<gatewayClient[self], "PayReq">>))]
                         /\ pc' = [pc EXCEPT ![self] = "gateway_loop"]
                         /\ UNCHANGED << gatewayClient, confirmations, 
                                         preferredClient, brokerClient, kind, 
                                         preferredSource, client >>

gateway_thanks(self) == /\ pc[self] = "gateway_thanks"
                        /\ Len(q[<<self, "Broker">>]) < K
                        /\ q' = [q EXCEPT ![<<self, "Broker">>] = Append(q[<<self, "Broker">>], (<<"", "Thanks">>))]
                        /\ pc' = [pc EXCEPT ![self] = "Done"]
                        /\ UNCHANGED << gatewayClient, confirmations, 
                                        preferredClient, brokerClient, kind, 
                                        preferredSource, client >>

Gateway(self) == gateway_loop(self) \/ forward_request(self)
                    \/ gateway_thanks(self)

broker_loop(self) == /\ pc[self] = "broker_loop"
                     /\ \/ /\ \E c \in {"Client1", "Client2"}:
                                /\ preferredSource[self] = "Gateway" \/ q[<<"PayProcessor", self>>] = <<>>
                                /\ Len(q[<<"Gateway", self>>]) > 0
                                /\ Head(q[<<"Gateway", self>>]) = (<<c, "PayReq">>)
                                /\ q' = [q EXCEPT ![<<"Gateway", self>>] = Tail(q[<<"Gateway", self>>])]
                                /\ brokerClient' = [brokerClient EXCEPT ![self] = c]
                                /\ preferredSource' = [preferredSource EXCEPT ![self] = IF preferredSource[self] = "Gateway" THEN "PayProcessor" ELSE "Gateway"]
                           /\ pc' = [pc EXCEPT ![self] = "processor_request"]
                           /\ kind' = kind
                        \/ /\ \E c \in {"Client1", "Client2"}:
                                \E k \in {"Lost", "Processed", "TryAgain"}:
                                  /\ preferredSource[self] = "PayProcessor" \/ q[<<"Gateway", self>>] = <<>>
                                  /\ Len(q[<<"PayProcessor", self>>]) > 0
                                  /\ Head(q[<<"PayProcessor", self>>]) = (<<c, k>>)
                                  /\ q' = [q EXCEPT ![<<"PayProcessor", self>>] = Tail(q[<<"PayProcessor", self>>])]
                                  /\ brokerClient' = [brokerClient EXCEPT ![self] = c]
                                  /\ kind' = [kind EXCEPT ![self] = k]
                                  /\ preferredSource' = [preferredSource EXCEPT ![self] = IF preferredSource[self] = "Gateway" THEN "PayProcessor" ELSE "Gateway"]
                           /\ pc' = [pc EXCEPT ![self] = "broker_reply"]
                        \/ /\ preferredSource[self] = "Gateway" \/ q[<<"PayProcessor", self>>] = <<>>
                           /\ Len(q[<<"Gateway", self>>]) > 0
                           /\ Head(q[<<"Gateway", self>>]) = (<<"", "Thanks">>)
                           /\ q' = [q EXCEPT ![<<"Gateway", self>>] = Tail(q[<<"Gateway", self>>])]
                           /\ pc' = [pc EXCEPT ![self] = "processor_thanks"]
                           /\ UNCHANGED <<brokerClient, kind, preferredSource>>
                     /\ UNCHANGED << gatewayClient, confirmations, 
                                     preferredClient, client >>

processor_request(self) == /\ pc[self] = "processor_request"
                           /\ Len(q[<<self, "PayProcessor">>]) < K
                           /\ q' = [q EXCEPT ![<<self, "PayProcessor">>] = Append(q[<<self, "PayProcessor">>], (<<brokerClient[self], "PayReq">>))]
                           /\ pc' = [pc EXCEPT ![self] = "broker_ack"]
                           /\ UNCHANGED << gatewayClient, confirmations, 
                                           preferredClient, brokerClient, kind, 
                                           preferredSource, client >>

broker_ack(self) == /\ pc[self] = "broker_ack"
                    /\ Len(q[<<self, brokerClient[self]>>]) < K
                    /\ q' = [q EXCEPT ![<<self, brokerClient[self]>>] = Append(q[<<self, brokerClient[self]>>], (<<"", "Ack">>))]
                    /\ pc' = [pc EXCEPT ![self] = "broker_loop"]
                    /\ UNCHANGED << gatewayClient, confirmations, 
                                    preferredClient, brokerClient, kind, 
                                    preferredSource, client >>

broker_reply(self) == /\ pc[self] = "broker_reply"
                      /\ IF kind[self] = "TryAgain"
                            THEN /\ Len(q[<<self, "PayProcessor">>]) < K
                                 /\ q' = [q EXCEPT ![<<self, "PayProcessor">>] = Append(q[<<self, "PayProcessor">>], (<<brokerClient[self], "PayReq">>))]
                            ELSE /\ Len(q[<<self, brokerClient[self]>>]) < K
                                 /\ q' = [q EXCEPT ![<<self, brokerClient[self]>>] = Append(q[<<self, brokerClient[self]>>], (<<"", kind[self]>>))]
                      /\ pc' = [pc EXCEPT ![self] = "broker_loop"]
                      /\ UNCHANGED << gatewayClient, confirmations, 
                                      preferredClient, brokerClient, kind, 
                                      preferredSource, client >>

processor_thanks(self) == /\ pc[self] = "processor_thanks"
                          /\ Len(q[<<self, "PayProcessor">>]) < K
                          /\ q' = [q EXCEPT ![<<self, "PayProcessor">>] = Append(q[<<self, "PayProcessor">>], (<<"", "Thanks">>))]
                          /\ pc' = [pc EXCEPT ![self] = "Done"]
                          /\ UNCHANGED << gatewayClient, confirmations, 
                                          preferredClient, brokerClient, kind, 
                                          preferredSource, client >>

Broker(self) == broker_loop(self) \/ processor_request(self)
                   \/ broker_ack(self) \/ broker_reply(self)
                   \/ processor_thanks(self)

processor_loop(self) == /\ pc[self] = "processor_loop"
                        /\ \/ /\ \E c \in {"Client1", "Client2"}:
                                   /\ Len(q[<<"Broker", self>>]) > 0
                                   /\ Head(q[<<"Broker", self>>]) = (<<c, "PayReq">>)
                                   /\ q' = [q EXCEPT ![<<"Broker", self>>] = Tail(q[<<"Broker", self>>])]
                                   /\ client' = [client EXCEPT ![self] = c]
                              /\ pc' = [pc EXCEPT ![self] = "processor_choose"]
                           \/ /\ Len(q[<<"Broker", self>>]) > 0
                              /\ Head(q[<<"Broker", self>>]) = (<<"", "Thanks">>)
                              /\ q' = [q EXCEPT ![<<"Broker", self>>] = Tail(q[<<"Broker", self>>])]
                              /\ pc' = [pc EXCEPT ![self] = "Done"]
                              /\ UNCHANGED client
                        /\ UNCHANGED << gatewayClient, confirmations, 
                                        preferredClient, brokerClient, kind, 
                                        preferredSource >>

processor_choose(self) == /\ pc[self] = "processor_choose"
                          /\ \/ /\ pc' = [pc EXCEPT ![self] = "expired_msg_recovery"]
                             \/ /\ pc' = [pc EXCEPT ![self] = "retry"]
                             \/ /\ pc' = [pc EXCEPT ![self] = "processed"]
                          /\ UNCHANGED << q, gatewayClient, confirmations, 
                                          preferredClient, brokerClient, kind, 
                                          preferredSource, client >>

expired_msg_recovery(self) == /\ pc[self] = "expired_msg_recovery"
                              /\ Len(q[<<self, "Broker">>]) < K
                              /\ q' = [q EXCEPT ![<<self, "Broker">>] = Append(q[<<self, "Broker">>], (<<client[self], "Lost">>))]
                              /\ pc' = [pc EXCEPT ![self] = "processor_loop"]
                              /\ UNCHANGED << gatewayClient, confirmations, 
                                              preferredClient, brokerClient, 
                                              kind, preferredSource, client >>

retry(self) == /\ pc[self] = "retry"
               /\ Len(q[<<self, "Broker">>]) < K
               /\ q' = [q EXCEPT ![<<self, "Broker">>] = Append(q[<<self, "Broker">>], (<<client[self], "TryAgain">>))]
               /\ pc' = [pc EXCEPT ![self] = "processor_loop"]
               /\ UNCHANGED << gatewayClient, confirmations, preferredClient, 
                               brokerClient, kind, preferredSource, client >>

processed(self) == /\ pc[self] = "processed"
                   /\ Len(q[<<self, "Broker">>]) < K
                   /\ q' = [q EXCEPT ![<<self, "Broker">>] = Append(q[<<self, "Broker">>], (<<client[self], "Processed">>))]
                   /\ pc' = [pc EXCEPT ![self] = "processor_loop"]
                   /\ UNCHANGED << gatewayClient, confirmations, 
                                   preferredClient, brokerClient, kind, 
                                   preferredSource, client >>

PayProcessor(self) == processor_loop(self) \/ processor_choose(self)
                         \/ expired_msg_recovery(self) \/ retry(self)
                         \/ processed(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in {"Client1", "Client2"}: Client(self))
           \/ (\E self \in {"Gateway"}: Gateway(self))
           \/ (\E self \in {"Broker"}: Broker(self))
           \/ (\E self \in {"PayProcessor"}: PayProcessor(self))
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ \A self \in {"Client1", "Client2"} : WF_vars(Client(self))
        /\ \A self \in {"Gateway"} : WF_vars(Gateway(self))
        /\ \A self \in {"Broker"} : WF_vars(Broker(self))
        /\ \A self \in {"PayProcessor"} : WF_vars(PayProcessor(self))

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))

LossDetectionProperty ==
  (pc["PayProcessor"] = "expired_msg_recovery" /\ client["PayProcessor"] = "Client1")
    ~> (pc["Client1"] = "recovery_loss_detected")

=============================================================================
