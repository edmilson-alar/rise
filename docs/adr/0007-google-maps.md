# 0007. Google Maps Platform (T7)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

Address search and road travel times in Maputo need good local data.

## Decision

Google Maps Platform for geocoding, places and routes, behind the MapsService port, cached in Redis.

## Consequences

Usage costs are controlled by caching and by computing route matrices only for the top candidates.
