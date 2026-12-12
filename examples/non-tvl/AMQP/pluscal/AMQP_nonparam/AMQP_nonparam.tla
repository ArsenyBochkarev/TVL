---------------- MODULE AMQP_nonparam ----------------
EXTENDS Naturals, Sequences, FiniteSets, TLC

CONSTANT K
Nodes == {"Client1", "Client2", "Gateway", "Broker", "PayProcessor"}
Links == {e \in Nodes \X Nodes: e[1] # e[2]}

(* --algorithm AMQP_nonparam {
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

  fair process (Gateway_Gateway = "Gateway")
  variables client_Gateway = "", confirmations_Gateway = 0, preferredClient_Gateway = "Client1";
  {
  gateway_loop_Gateway:
    while (confirmations_Gateway < 2) {
      either {
        with (c \in {"Client1", "Client2"}) {
          await c = preferredClient_Gateway \/ q[<<preferredClient_Gateway, "Gateway">>] = <<>>;
          Receive("Gateway", c, <<"", "PayReq">>);
          client_Gateway := c;
          preferredClient_Gateway := IF preferredClient_Gateway = "Client1" THEN "Client2" ELSE "Client1";
        };
      forward_request_Gateway:
        Send("Gateway", "Broker", <<client_Gateway, "PayReq">>);
      } or {
        with (c \in {"Client1", "Client2"}) {
          await c = preferredClient_Gateway \/ q[<<preferredClient_Gateway, "Gateway">>] = <<>>;
          Receive("Gateway", c, <<"", "Thanks">>);
          preferredClient_Gateway := IF preferredClient_Gateway = "Client1" THEN "Client2" ELSE "Client1";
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
        with (c \in {"Client1", "Client2"}) {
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
        with (c \in {"Client1", "Client2"}, k \in {"Lost", "Processed", "TryAgain"}) {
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
        with (c \in {"Client1", "Client2"}) {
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
\* BEGIN TRANSLATION (chksum(pcal) = "7c09dae5" /\ chksum(tla) = "8d869679")
VARIABLES pc, q, client_Gateway, confirmations_Gateway, 
          preferredClient_Gateway, client_Broker, kind_Broker, 
          preferredSource_Broker, client_PayProcessor

vars == << pc, q, client_Gateway, confirmations_Gateway, 
           preferredClient_Gateway, client_Broker, kind_Broker, 
           preferredSource_Broker, client_PayProcessor >>

ProcSet == {"Client1"} \cup {"Client2"} \cup {"Gateway"} \cup {"Broker"} \cup {"PayProcessor"}

Init == (* Global variables *)
        /\ q = [e \in Links |-> <<>>]
        (* Process Gateway_Gateway *)
        /\ client_Gateway = ""
        /\ confirmations_Gateway = 0
        /\ preferredClient_Gateway = "Client1"
        (* Process Broker_Broker *)
        /\ client_Broker = ""
        /\ kind_Broker = ""
        /\ preferredSource_Broker = "Gateway"
        (* Process PayProcessor_PayProcessor *)
        /\ client_PayProcessor = ""
        /\ pc = [self \in ProcSet |-> CASE self = "Client1" -> "request_Client1"
                                        [] self = "Client2" -> "request_Client2"
                                        [] self = "Gateway" -> "gateway_loop_Gateway"
                                        [] self = "Broker" -> "broker_loop_Broker"
                                        [] self = "PayProcessor" -> "processor_loop_PayProcessor"]

request_Client1 == /\ pc["Client1"] = "request_Client1"
                   /\ Len(q[<<"Client1", "Gateway">>]) < K
                   /\ q' = [q EXCEPT ![<<"Client1", "Gateway">>] = Append(q[<<"Client1", "Gateway">>], (<<"", "PayReq">>))]
                   /\ pc' = [pc EXCEPT !["Client1"] = "ack_Client1"]
                   /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                   preferredClient_Gateway, client_Broker, 
                                   kind_Broker, preferredSource_Broker, 
                                   client_PayProcessor >>

ack_Client1 == /\ pc["Client1"] = "ack_Client1"
               /\ Len(q[<<"Broker", "Client1">>]) > 0
               /\ Head(q[<<"Broker", "Client1">>]) = (<<"", "Ack">>)
               /\ q' = [q EXCEPT ![<<"Broker", "Client1">>] = Tail(q[<<"Broker", "Client1">>])]
               /\ pc' = [pc EXCEPT !["Client1"] = "client_loop_Client1"]
               /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                               preferredClient_Gateway, client_Broker, 
                               kind_Broker, preferredSource_Broker, 
                               client_PayProcessor >>

client_loop_Client1 == /\ pc["Client1"] = "client_loop_Client1"
                       /\ \/ /\ Len(q[<<"Broker", "Client1">>]) > 0
                             /\ Head(q[<<"Broker", "Client1">>]) = (<<"", "Processed">>)
                             /\ q' = [q EXCEPT ![<<"Broker", "Client1">>] = Tail(q[<<"Broker", "Client1">>])]
                             /\ pc' = [pc EXCEPT !["Client1"] = "thanks_Client1"]
                          \/ /\ Len(q[<<"Broker", "Client1">>]) > 0
                             /\ Head(q[<<"Broker", "Client1">>]) = (<<"", "Lost">>)
                             /\ q' = [q EXCEPT ![<<"Broker", "Client1">>] = Tail(q[<<"Broker", "Client1">>])]
                             /\ pc' = [pc EXCEPT !["Client1"] = "recovery_loss_detected_Client1"]
                          \/ /\ Len(q[<<"Broker", "Client1">>]) > 0
                             /\ Head(q[<<"Broker", "Client1">>]) = (<<"", "Ack">>)
                             /\ q' = [q EXCEPT ![<<"Broker", "Client1">>] = Tail(q[<<"Broker", "Client1">>])]
                             /\ pc' = [pc EXCEPT !["Client1"] = "repeated_ack_Client1"]
                       /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                       preferredClient_Gateway, client_Broker, 
                                       kind_Broker, preferredSource_Broker, 
                                       client_PayProcessor >>

thanks_Client1 == /\ pc["Client1"] = "thanks_Client1"
                  /\ Len(q[<<"Client1", "Gateway">>]) < K
                  /\ q' = [q EXCEPT ![<<"Client1", "Gateway">>] = Append(q[<<"Client1", "Gateway">>], (<<"", "Thanks">>))]
                  /\ pc' = [pc EXCEPT !["Client1"] = "Done"]
                  /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                  preferredClient_Gateway, client_Broker, 
                                  kind_Broker, preferredSource_Broker, 
                                  client_PayProcessor >>

recovery_loss_detected_Client1 == /\ pc["Client1"] = "recovery_loss_detected_Client1"
                                  /\ Len(q[<<"Client1", "Gateway">>]) < K
                                  /\ q' = [q EXCEPT ![<<"Client1", "Gateway">>] = Append(q[<<"Client1", "Gateway">>], (<<"", "PayReq">>))]
                                  /\ pc' = [pc EXCEPT !["Client1"] = "client_loop_Client1"]
                                  /\ UNCHANGED << client_Gateway, 
                                                  confirmations_Gateway, 
                                                  preferredClient_Gateway, 
                                                  client_Broker, kind_Broker, 
                                                  preferredSource_Broker, 
                                                  client_PayProcessor >>

repeated_ack_Client1 == /\ pc["Client1"] = "repeated_ack_Client1"
                        /\ TRUE
                        /\ pc' = [pc EXCEPT !["Client1"] = "client_loop_Client1"]
                        /\ UNCHANGED << q, client_Gateway, 
                                        confirmations_Gateway, 
                                        preferredClient_Gateway, client_Broker, 
                                        kind_Broker, preferredSource_Broker, 
                                        client_PayProcessor >>

Client_Client1 == request_Client1 \/ ack_Client1 \/ client_loop_Client1
                     \/ thanks_Client1 \/ recovery_loss_detected_Client1
                     \/ repeated_ack_Client1

request_Client2 == /\ pc["Client2"] = "request_Client2"
                   /\ Len(q[<<"Client2", "Gateway">>]) < K
                   /\ q' = [q EXCEPT ![<<"Client2", "Gateway">>] = Append(q[<<"Client2", "Gateway">>], (<<"", "PayReq">>))]
                   /\ pc' = [pc EXCEPT !["Client2"] = "ack_Client2"]
                   /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                   preferredClient_Gateway, client_Broker, 
                                   kind_Broker, preferredSource_Broker, 
                                   client_PayProcessor >>

ack_Client2 == /\ pc["Client2"] = "ack_Client2"
               /\ Len(q[<<"Broker", "Client2">>]) > 0
               /\ Head(q[<<"Broker", "Client2">>]) = (<<"", "Ack">>)
               /\ q' = [q EXCEPT ![<<"Broker", "Client2">>] = Tail(q[<<"Broker", "Client2">>])]
               /\ pc' = [pc EXCEPT !["Client2"] = "client_loop_Client2"]
               /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                               preferredClient_Gateway, client_Broker, 
                               kind_Broker, preferredSource_Broker, 
                               client_PayProcessor >>

client_loop_Client2 == /\ pc["Client2"] = "client_loop_Client2"
                       /\ \/ /\ Len(q[<<"Broker", "Client2">>]) > 0
                             /\ Head(q[<<"Broker", "Client2">>]) = (<<"", "Processed">>)
                             /\ q' = [q EXCEPT ![<<"Broker", "Client2">>] = Tail(q[<<"Broker", "Client2">>])]
                             /\ pc' = [pc EXCEPT !["Client2"] = "thanks_Client2"]
                          \/ /\ Len(q[<<"Broker", "Client2">>]) > 0
                             /\ Head(q[<<"Broker", "Client2">>]) = (<<"", "Lost">>)
                             /\ q' = [q EXCEPT ![<<"Broker", "Client2">>] = Tail(q[<<"Broker", "Client2">>])]
                             /\ pc' = [pc EXCEPT !["Client2"] = "recovery_loss_detected_Client2"]
                          \/ /\ Len(q[<<"Broker", "Client2">>]) > 0
                             /\ Head(q[<<"Broker", "Client2">>]) = (<<"", "Ack">>)
                             /\ q' = [q EXCEPT ![<<"Broker", "Client2">>] = Tail(q[<<"Broker", "Client2">>])]
                             /\ pc' = [pc EXCEPT !["Client2"] = "repeated_ack_Client2"]
                       /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                       preferredClient_Gateway, client_Broker, 
                                       kind_Broker, preferredSource_Broker, 
                                       client_PayProcessor >>

thanks_Client2 == /\ pc["Client2"] = "thanks_Client2"
                  /\ Len(q[<<"Client2", "Gateway">>]) < K
                  /\ q' = [q EXCEPT ![<<"Client2", "Gateway">>] = Append(q[<<"Client2", "Gateway">>], (<<"", "Thanks">>))]
                  /\ pc' = [pc EXCEPT !["Client2"] = "Done"]
                  /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                  preferredClient_Gateway, client_Broker, 
                                  kind_Broker, preferredSource_Broker, 
                                  client_PayProcessor >>

recovery_loss_detected_Client2 == /\ pc["Client2"] = "recovery_loss_detected_Client2"
                                  /\ Len(q[<<"Client2", "Gateway">>]) < K
                                  /\ q' = [q EXCEPT ![<<"Client2", "Gateway">>] = Append(q[<<"Client2", "Gateway">>], (<<"", "PayReq">>))]
                                  /\ pc' = [pc EXCEPT !["Client2"] = "client_loop_Client2"]
                                  /\ UNCHANGED << client_Gateway, 
                                                  confirmations_Gateway, 
                                                  preferredClient_Gateway, 
                                                  client_Broker, kind_Broker, 
                                                  preferredSource_Broker, 
                                                  client_PayProcessor >>

repeated_ack_Client2 == /\ pc["Client2"] = "repeated_ack_Client2"
                        /\ TRUE
                        /\ pc' = [pc EXCEPT !["Client2"] = "client_loop_Client2"]
                        /\ UNCHANGED << q, client_Gateway, 
                                        confirmations_Gateway, 
                                        preferredClient_Gateway, client_Broker, 
                                        kind_Broker, preferredSource_Broker, 
                                        client_PayProcessor >>

Client_Client2 == request_Client2 \/ ack_Client2 \/ client_loop_Client2
                     \/ thanks_Client2 \/ recovery_loss_detected_Client2
                     \/ repeated_ack_Client2

gateway_loop_Gateway == /\ pc["Gateway"] = "gateway_loop_Gateway"
                        /\ IF confirmations_Gateway < 2
                              THEN /\ \/ /\ \E c \in {"Client1", "Client2"}:
                                              /\ c = preferredClient_Gateway \/ q[<<preferredClient_Gateway, "Gateway">>] = <<>>
                                              /\ Len(q[<<c, "Gateway">>]) > 0
                                              /\ Head(q[<<c, "Gateway">>]) = (<<"", "PayReq">>)
                                              /\ q' = [q EXCEPT ![<<c, "Gateway">>] = Tail(q[<<c, "Gateway">>])]
                                              /\ client_Gateway' = c
                                              /\ preferredClient_Gateway' = (IF preferredClient_Gateway = "Client1" THEN "Client2" ELSE "Client1")
                                         /\ pc' = [pc EXCEPT !["Gateway"] = "forward_request_Gateway"]
                                         /\ UNCHANGED confirmations_Gateway
                                      \/ /\ \E c \in {"Client1", "Client2"}:
                                              /\ c = preferredClient_Gateway \/ q[<<preferredClient_Gateway, "Gateway">>] = <<>>
                                              /\ Len(q[<<c, "Gateway">>]) > 0
                                              /\ Head(q[<<c, "Gateway">>]) = (<<"", "Thanks">>)
                                              /\ q' = [q EXCEPT ![<<c, "Gateway">>] = Tail(q[<<c, "Gateway">>])]
                                              /\ preferredClient_Gateway' = (IF preferredClient_Gateway = "Client1" THEN "Client2" ELSE "Client1")
                                              /\ confirmations_Gateway' = confirmations_Gateway + 1
                                         /\ pc' = [pc EXCEPT !["Gateway"] = "gateway_loop_Gateway"]
                                         /\ UNCHANGED client_Gateway
                              ELSE /\ pc' = [pc EXCEPT !["Gateway"] = "gateway_thanks_Gateway"]
                                   /\ UNCHANGED << q, client_Gateway, 
                                                   confirmations_Gateway, 
                                                   preferredClient_Gateway >>
                        /\ UNCHANGED << client_Broker, kind_Broker, 
                                        preferredSource_Broker, 
                                        client_PayProcessor >>

forward_request_Gateway == /\ pc["Gateway"] = "forward_request_Gateway"
                           /\ Len(q[<<"Gateway", "Broker">>]) < K
                           /\ q' = [q EXCEPT ![<<"Gateway", "Broker">>] = Append(q[<<"Gateway", "Broker">>], (<<client_Gateway, "PayReq">>))]
                           /\ pc' = [pc EXCEPT !["Gateway"] = "gateway_loop_Gateway"]
                           /\ UNCHANGED << client_Gateway, 
                                           confirmations_Gateway, 
                                           preferredClient_Gateway, 
                                           client_Broker, kind_Broker, 
                                           preferredSource_Broker, 
                                           client_PayProcessor >>

gateway_thanks_Gateway == /\ pc["Gateway"] = "gateway_thanks_Gateway"
                          /\ Len(q[<<"Gateway", "Broker">>]) < K
                          /\ q' = [q EXCEPT ![<<"Gateway", "Broker">>] = Append(q[<<"Gateway", "Broker">>], (<<"", "Thanks">>))]
                          /\ pc' = [pc EXCEPT !["Gateway"] = "Done"]
                          /\ UNCHANGED << client_Gateway, 
                                          confirmations_Gateway, 
                                          preferredClient_Gateway, 
                                          client_Broker, kind_Broker, 
                                          preferredSource_Broker, 
                                          client_PayProcessor >>

Gateway_Gateway == gateway_loop_Gateway \/ forward_request_Gateway
                      \/ gateway_thanks_Gateway

broker_loop_Broker == /\ pc["Broker"] = "broker_loop_Broker"
                      /\ \/ /\ \E c \in {"Client1", "Client2"}:
                                 /\ preferredSource_Broker = "Gateway" \/ q[<<"PayProcessor", "Broker">>] = <<>>
                                 /\ Len(q[<<"Gateway", "Broker">>]) > 0
                                 /\ Head(q[<<"Gateway", "Broker">>]) = (<<c, "PayReq">>)
                                 /\ q' = [q EXCEPT ![<<"Gateway", "Broker">>] = Tail(q[<<"Gateway", "Broker">>])]
                                 /\ client_Broker' = c
                                 /\ preferredSource_Broker' = (IF preferredSource_Broker = "Gateway" THEN "PayProcessor" ELSE "Gateway")
                            /\ pc' = [pc EXCEPT !["Broker"] = "processor_request_Broker"]
                            /\ UNCHANGED kind_Broker
                         \/ /\ \E c \in {"Client1", "Client2"}:
                                 \E k \in {"Lost", "Processed", "TryAgain"}:
                                   /\ preferredSource_Broker = "PayProcessor" \/ q[<<"Gateway", "Broker">>] = <<>>
                                   /\ Len(q[<<"PayProcessor", "Broker">>]) > 0
                                   /\ Head(q[<<"PayProcessor", "Broker">>]) = (<<c, k>>)
                                   /\ q' = [q EXCEPT ![<<"PayProcessor", "Broker">>] = Tail(q[<<"PayProcessor", "Broker">>])]
                                   /\ client_Broker' = c
                                   /\ kind_Broker' = k
                                   /\ preferredSource_Broker' = (IF preferredSource_Broker = "Gateway" THEN "PayProcessor" ELSE "Gateway")
                            /\ pc' = [pc EXCEPT !["Broker"] = "broker_reply_Broker"]
                         \/ /\ preferredSource_Broker = "Gateway" \/ q[<<"PayProcessor", "Broker">>] = <<>>
                            /\ Len(q[<<"Gateway", "Broker">>]) > 0
                            /\ Head(q[<<"Gateway", "Broker">>]) = (<<"", "Thanks">>)
                            /\ q' = [q EXCEPT ![<<"Gateway", "Broker">>] = Tail(q[<<"Gateway", "Broker">>])]
                            /\ pc' = [pc EXCEPT !["Broker"] = "processor_thanks_Broker"]
                            /\ UNCHANGED <<client_Broker, kind_Broker, preferredSource_Broker>>
                      /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                      preferredClient_Gateway, 
                                      client_PayProcessor >>

processor_request_Broker == /\ pc["Broker"] = "processor_request_Broker"
                            /\ Len(q[<<"Broker", "PayProcessor">>]) < K
                            /\ q' = [q EXCEPT ![<<"Broker", "PayProcessor">>] = Append(q[<<"Broker", "PayProcessor">>], (<<client_Broker, "PayReq">>))]
                            /\ pc' = [pc EXCEPT !["Broker"] = "broker_ack_Broker"]
                            /\ UNCHANGED << client_Gateway, 
                                            confirmations_Gateway, 
                                            preferredClient_Gateway, 
                                            client_Broker, kind_Broker, 
                                            preferredSource_Broker, 
                                            client_PayProcessor >>

broker_ack_Broker == /\ pc["Broker"] = "broker_ack_Broker"
                     /\ Len(q[<<"Broker", client_Broker>>]) < K
                     /\ q' = [q EXCEPT ![<<"Broker", client_Broker>>] = Append(q[<<"Broker", client_Broker>>], (<<"", "Ack">>))]
                     /\ pc' = [pc EXCEPT !["Broker"] = "broker_loop_Broker"]
                     /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                     preferredClient_Gateway, client_Broker, 
                                     kind_Broker, preferredSource_Broker, 
                                     client_PayProcessor >>

broker_reply_Broker == /\ pc["Broker"] = "broker_reply_Broker"
                       /\ IF kind_Broker = "TryAgain"
                             THEN /\ Len(q[<<"Broker", "PayProcessor">>]) < K
                                  /\ q' = [q EXCEPT ![<<"Broker", "PayProcessor">>] = Append(q[<<"Broker", "PayProcessor">>], (<<client_Broker, "PayReq">>))]
                             ELSE /\ Len(q[<<"Broker", client_Broker>>]) < K
                                  /\ q' = [q EXCEPT ![<<"Broker", client_Broker>>] = Append(q[<<"Broker", client_Broker>>], (<<"", kind_Broker>>))]
                       /\ pc' = [pc EXCEPT !["Broker"] = "broker_loop_Broker"]
                       /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                       preferredClient_Gateway, client_Broker, 
                                       kind_Broker, preferredSource_Broker, 
                                       client_PayProcessor >>

processor_thanks_Broker == /\ pc["Broker"] = "processor_thanks_Broker"
                           /\ Len(q[<<"Broker", "PayProcessor">>]) < K
                           /\ q' = [q EXCEPT ![<<"Broker", "PayProcessor">>] = Append(q[<<"Broker", "PayProcessor">>], (<<"", "Thanks">>))]
                           /\ pc' = [pc EXCEPT !["Broker"] = "Done"]
                           /\ UNCHANGED << client_Gateway, 
                                           confirmations_Gateway, 
                                           preferredClient_Gateway, 
                                           client_Broker, kind_Broker, 
                                           preferredSource_Broker, 
                                           client_PayProcessor >>

Broker_Broker == broker_loop_Broker \/ processor_request_Broker
                    \/ broker_ack_Broker \/ broker_reply_Broker
                    \/ processor_thanks_Broker

processor_loop_PayProcessor == /\ pc["PayProcessor"] = "processor_loop_PayProcessor"
                               /\ \/ /\ \E c \in {"Client1", "Client2"}:
                                          /\ Len(q[<<"Broker", "PayProcessor">>]) > 0
                                          /\ Head(q[<<"Broker", "PayProcessor">>]) = (<<c, "PayReq">>)
                                          /\ q' = [q EXCEPT ![<<"Broker", "PayProcessor">>] = Tail(q[<<"Broker", "PayProcessor">>])]
                                          /\ client_PayProcessor' = c
                                     /\ pc' = [pc EXCEPT !["PayProcessor"] = "processor_choose_PayProcessor"]
                                  \/ /\ Len(q[<<"Broker", "PayProcessor">>]) > 0
                                     /\ Head(q[<<"Broker", "PayProcessor">>]) = (<<"", "Thanks">>)
                                     /\ q' = [q EXCEPT ![<<"Broker", "PayProcessor">>] = Tail(q[<<"Broker", "PayProcessor">>])]
                                     /\ pc' = [pc EXCEPT !["PayProcessor"] = "Done"]
                                     /\ UNCHANGED client_PayProcessor
                               /\ UNCHANGED << client_Gateway, 
                                               confirmations_Gateway, 
                                               preferredClient_Gateway, 
                                               client_Broker, kind_Broker, 
                                               preferredSource_Broker >>

processor_choose_PayProcessor == /\ pc["PayProcessor"] = "processor_choose_PayProcessor"
                                 /\ \/ /\ pc' = [pc EXCEPT !["PayProcessor"] = "expired_msg_recovery_PayProcessor"]
                                    \/ /\ pc' = [pc EXCEPT !["PayProcessor"] = "retry_PayProcessor"]
                                    \/ /\ pc' = [pc EXCEPT !["PayProcessor"] = "processed_PayProcessor"]
                                 /\ UNCHANGED << q, client_Gateway, 
                                                 confirmations_Gateway, 
                                                 preferredClient_Gateway, 
                                                 client_Broker, kind_Broker, 
                                                 preferredSource_Broker, 
                                                 client_PayProcessor >>

expired_msg_recovery_PayProcessor == /\ pc["PayProcessor"] = "expired_msg_recovery_PayProcessor"
                                     /\ Len(q[<<"PayProcessor", "Broker">>]) < K
                                     /\ q' = [q EXCEPT ![<<"PayProcessor", "Broker">>] = Append(q[<<"PayProcessor", "Broker">>], (<<client_PayProcessor, "Lost">>))]
                                     /\ pc' = [pc EXCEPT !["PayProcessor"] = "processor_loop_PayProcessor"]
                                     /\ UNCHANGED << client_Gateway, 
                                                     confirmations_Gateway, 
                                                     preferredClient_Gateway, 
                                                     client_Broker, 
                                                     kind_Broker, 
                                                     preferredSource_Broker, 
                                                     client_PayProcessor >>

retry_PayProcessor == /\ pc["PayProcessor"] = "retry_PayProcessor"
                      /\ Len(q[<<"PayProcessor", "Broker">>]) < K
                      /\ q' = [q EXCEPT ![<<"PayProcessor", "Broker">>] = Append(q[<<"PayProcessor", "Broker">>], (<<client_PayProcessor, "TryAgain">>))]
                      /\ pc' = [pc EXCEPT !["PayProcessor"] = "processor_loop_PayProcessor"]
                      /\ UNCHANGED << client_Gateway, confirmations_Gateway, 
                                      preferredClient_Gateway, client_Broker, 
                                      kind_Broker, preferredSource_Broker, 
                                      client_PayProcessor >>

processed_PayProcessor == /\ pc["PayProcessor"] = "processed_PayProcessor"
                          /\ Len(q[<<"PayProcessor", "Broker">>]) < K
                          /\ q' = [q EXCEPT ![<<"PayProcessor", "Broker">>] = Append(q[<<"PayProcessor", "Broker">>], (<<client_PayProcessor, "Processed">>))]
                          /\ pc' = [pc EXCEPT !["PayProcessor"] = "processor_loop_PayProcessor"]
                          /\ UNCHANGED << client_Gateway, 
                                          confirmations_Gateway, 
                                          preferredClient_Gateway, 
                                          client_Broker, kind_Broker, 
                                          preferredSource_Broker, 
                                          client_PayProcessor >>

PayProcessor_PayProcessor == processor_loop_PayProcessor
                                \/ processor_choose_PayProcessor
                                \/ expired_msg_recovery_PayProcessor
                                \/ retry_PayProcessor
                                \/ processed_PayProcessor

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == Client_Client1 \/ Client_Client2 \/ Gateway_Gateway
           \/ Broker_Broker \/ PayProcessor_PayProcessor
           \/ Terminating

Spec == /\ Init /\ [][Next]_vars
        /\ WF_vars(Client_Client1)
        /\ WF_vars(Client_Client2)
        /\ WF_vars(Gateway_Gateway)
        /\ WF_vars(Broker_Broker)
        /\ WF_vars(PayProcessor_PayProcessor)

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

MsgDeliveredProperty ==
  \A e \in Links : ([]<>(q[e] = <<>>)) \/ ([]<>(<<Len(q'[e]) < Len(q[e])>>_q))

LossDetectionProperty ==
  (pc["PayProcessor"] = "expired_msg_recovery_PayProcessor" /\ client_PayProcessor = "Client1")
    ~> (pc["Client1"] = "recovery_loss_detected_Client1")

=============================================================================
