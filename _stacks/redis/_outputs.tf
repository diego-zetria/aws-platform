output "redis_cluster_outputs" {
    value = {
        for key, redis in module.cache_redis :
        key => {
            redis_sg                                 = redis.redis_sg
            redis_endpoint                           = redis.redis_endpoint
            id                                       = redis.id
        }
    }
    description = "Outputs from the Redis cluster module for use in cache-redis module."
}
