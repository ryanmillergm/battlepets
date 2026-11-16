import { randomUUID } from "node:crypto";
import type { PrismaClient } from "@prisma/client";
import type { FastifyInstance, FastifyRequest } from "fastify";
import { z } from "zod";
import { accountId } from "./auth.js";

type TradeStatus = "PENDING" | "ACTIVE" | "DECLINED" | "EXPIRED" | "CANCELLED" | "COMPLETED";
type Trade = {
  id: string;
  inviterId: string;
  recipientId: string;
  inviterUsername: string;
  recipientUsername: string;
  status: TradeStatus;
  expiresAt: number;
  offers: Record<string, string>;
  ready: Record<string, boolean>;
  acknowledged: Record<string, boolean>;
  completedAt?: number;
};

const usernameSchema = z.string().trim().min(3).max(20).regex(/^[A-Za-z0-9_]+$/);
const tradeIdSchema = z.string().uuid();
const petIdSchema = z.string().min(1).max(64).regex(/^[a-z0-9_]+$/);

function profileName(profile: { username: string } | undefined): string { return profile?.username ?? "Player"; }

export function registerTradingRoutes(app: FastifyInstance, db: PrismaClient): void {
  const presence = new Map<string, number>();
  const trades = new Map<string, Trade>();
  const onlineWindowMs = 15_000;

  async function auth(request: FastifyRequest): Promise<string> {
    const id = await accountId(request);
    presence.set(id, Date.now());
    return id;
  }

  function expireTrades(): void {
    const now = Date.now();
    for (const trade of trades.values()) {
      if (trade.status === "PENDING" && trade.expiresAt <= now) { trade.status = "EXPIRED"; trade.completedAt = now; }
    }
  }

  function currentTrade(id: string): Trade | undefined {
    expireTrades();
    return [...trades.values()].reverse().find((trade) =>
      (trade.inviterId === id || trade.recipientId === id) &&
      (trade.status === "PENDING" || trade.status === "ACTIVE" || ((trade.completedAt ?? 0) > Date.now() - 60_000 && !trade.acknowledged[id])),
    );
  }

  function blockingTrade(id: string): Trade | undefined {
    expireTrades();
    return [...trades.values()].find((trade) =>
      (trade.inviterId === id || trade.recipientId === id) && (trade.status === "PENDING" || trade.status === "ACTIVE"),
    );
  }

  function view(trade: Trade | undefined, viewerId: string) {
    if (!trade) return { trade: null };
    const isInviter = trade.inviterId === viewerId;
    const otherId = isInviter ? trade.recipientId : trade.inviterId;
    return { trade: {
      id: trade.id,
      status: trade.status,
      incoming: trade.status === "PENDING" && !isInviter,
      otherUsername: isInviter ? trade.recipientUsername : trade.inviterUsername,
      secondsRemaining: trade.status === "PENDING" ? Math.max(0, Math.ceil((trade.expiresAt - Date.now()) / 1000)) : 0,
      ownOffer: trade.offers[viewerId] ?? "",
      otherOffer: trade.offers[otherId] ?? "",
      ownReady: trade.ready[viewerId] ?? false,
      otherReady: trade.ready[otherId] ?? false,
    } };
  }

  app.post("/v1/trades/state", async (request) => {
    const id = await auth(request);
    return view(currentTrade(id), id);
  });

  app.post("/v1/trades/invite", async (request, reply) => {
    const inviterId = await auth(request);
    const { username } = z.object({ username: usernameSchema }).parse(request.body);
    const target = await db.playerProfile.findUnique({ where: { normalizedUsername: username.toLowerCase() }, select: { ownerAccountId: true, username: true } });
    if (!target) return reply.code(404).send({ code: "USERNAME_NOT_FOUND" });
    if (target.ownerAccountId === inviterId) return reply.code(400).send({ code: "CANNOT_TRADE_WITH_YOURSELF" });
    if ((presence.get(target.ownerAccountId) ?? 0) < Date.now() - onlineWindowMs) return reply.code(409).send({ code: "PLAYER_OFFLINE" });
    if (blockingTrade(inviterId) || blockingTrade(target.ownerAccountId)) return reply.code(409).send({ code: "PLAYER_ALREADY_TRADING" });
    const inviter = await db.account.findUnique({ where: { id: inviterId }, select: { profiles: { take: 1, select: { username: true } } } });
    const trade: Trade = {
      id: randomUUID(), inviterId, recipientId: target.ownerAccountId,
      inviterUsername: profileName(inviter?.profiles[0]), recipientUsername: target.username,
      status: "PENDING", expiresAt: Date.now() + 30_000, offers: {}, ready: {}, acknowledged: {},
    };
    trades.set(trade.id, trade);
    return reply.code(201).send(view(trade, inviterId));
  });

  app.post("/v1/trades/respond", async (request, reply) => {
    const id = await auth(request);
    const input = z.object({ tradeId: tradeIdSchema, accept: z.boolean() }).parse(request.body);
    const trade = trades.get(input.tradeId);
    expireTrades();
    if (!trade || trade.recipientId !== id || trade.status !== "PENDING") return reply.code(409).send({ code: "TRADE_NO_LONGER_AVAILABLE" });
    trade.status = input.accept ? "ACTIVE" : "DECLINED";
    if (!input.accept) trade.completedAt = Date.now();
    return view(trade, id);
  });

  app.post("/v1/trades/offer", async (request, reply) => {
    const id = await auth(request);
    const input = z.object({ tradeId: tradeIdSchema, petId: petIdSchema }).parse(request.body);
    const trade = trades.get(input.tradeId);
    if (!trade || trade.status !== "ACTIVE" || (trade.inviterId !== id && trade.recipientId !== id)) return reply.code(409).send({ code: "TRADE_NOT_ACTIVE" });
    trade.offers[id] = input.petId;
    trade.ready[id] = false;
    const otherId = trade.inviterId === id ? trade.recipientId : trade.inviterId;
    trade.ready[otherId] = false;
    return view(trade, id);
  });

  app.post("/v1/trades/ready", async (request, reply) => {
    const id = await auth(request);
    const input = z.object({ tradeId: tradeIdSchema }).parse(request.body);
    const trade = trades.get(input.tradeId);
    if (!trade || trade.status !== "ACTIVE" || (trade.inviterId !== id && trade.recipientId !== id)) return reply.code(409).send({ code: "TRADE_NOT_ACTIVE" });
    if (!trade.offers[trade.inviterId] && !trade.offers[trade.recipientId]) return reply.code(409).send({ code: "AT_LEAST_ONE_PLAYER_MUST_OFFER" });
    trade.ready[id] = true;
    if (trade.ready[trade.inviterId] && trade.ready[trade.recipientId]) {
      trade.status = "COMPLETED";
      trade.completedAt = Date.now();
    }
    return view(trade, id);
  });

  app.post("/v1/trades/cancel", async (request, reply) => {
    const id = await auth(request);
    const input = z.object({ tradeId: tradeIdSchema }).parse(request.body);
    const trade = trades.get(input.tradeId);
    if (!trade || (trade.inviterId !== id && trade.recipientId !== id)) return reply.code(404).send({ code: "TRADE_NOT_FOUND" });
    if (trade.status === "PENDING" || trade.status === "ACTIVE") { trade.status = "CANCELLED"; trade.completedAt = Date.now(); }
    return view(trade, id);
  });

  app.post("/v1/trades/ack", async (request, reply) => {
    const id = await auth(request);
    const input = z.object({ tradeId: tradeIdSchema }).parse(request.body);
    const trade = trades.get(input.tradeId);
    if (!trade || (trade.inviterId !== id && trade.recipientId !== id)) return reply.code(404).send({ code: "TRADE_NOT_FOUND" });
    if (trade.status === "PENDING" || trade.status === "ACTIVE") return reply.code(409).send({ code: "TRADE_NOT_FINISHED" });
    trade.acknowledged[id] = true;
    if (trade.acknowledged[trade.inviterId] && trade.acknowledged[trade.recipientId]) trades.delete(trade.id);
    return { trade: null };
  });
}
